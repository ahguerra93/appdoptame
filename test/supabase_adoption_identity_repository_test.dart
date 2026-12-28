import 'dart:convert';

import 'package:appdoptame/features/pets/data/supabase_adoption_identity_repository.dart';
import 'package:appdoptame/features/pets/domain/adoption_identity_verification.dart';
import 'package:appdoptame/features/pets/domain/adoption_request_readiness.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'support/fake_pet_creation.dart';

const _scope = (
  accountId: 'applicant',
  petId: 'pet-id',
  requestId: 'request-id',
);
const _attempt = 'attempt-id';
const _bucket = 'identity-documents';
const _rows = '/rest/v1/identity_documents';
const _storage = '/storage/v1/object/$_bucket/';
const _start = '/rest/v1/rpc/start_adoption_identity';
const _submit = '/rest/v1/rpc/submit_identity_verification';
const _selfie = AdoptionIdentityDocument.photoWithId;
const _id = AdoptionIdentityDocument.officialId;

void main() {
  test(
    'recovers an orphaned file and replaces metadata missing its file',
    () async {
      final selfie = _metadata('photo_with_id');
      final official = _metadata('official_id');
      final files = <String>{selfie['object_key']!};
      final rows = <String, Map<String, String>>{'official_id': official};
      final client = await _client((request) {
        expect(request.headers['authorization'], 'Bearer applicant-token');
        final path = request.url.path;
        if (path == _start) {
          expect(jsonDecode(request.body), {'p_request_id': _scope.requestId});
          return _json(_attemptRow('draft'));
        }
        if (path == _submit) {
          expect(jsonDecode(request.body), {'p_verification_id': _attempt});
          expect(rows.keys, unorderedEquals(['photo_with_id', 'official_id']));
          expect(
            files,
            containsAll(rows.values.map((row) => row['object_key'])),
          );
          return _json(_attemptRow('pending'));
        }
        if (path == _rows) {
          if (request.method == 'POST') {
            final row = Map<String, String>.from(
              jsonDecode(request.body) as Map,
            );
            final type = row['document_type']!;
            expect(row, _metadata(type));
            expect(files, contains(row['object_key']));
            expect(rows, isNot(contains(type)));
            rows[type] = row;
            return http.Response('', 201);
          }
          final query = request.url.queryParameters;
          expect(query['verification_id'], 'eq.$_attempt');
          final type = query['document_type']!.substring(3);
          if (request.method == 'DELETE') {
            expect(type, 'official_id');
            expect(query['object_key'], 'eq.${official['object_key']}');
            rows.remove(type);
            return http.Response('', 204);
          }
          expect(request.method, 'GET');
          return _json([?rows[type]]);
        }
        expect(path, startsWith(_storage));
        final key = path.substring(_storage.length);
        if (request.method == 'HEAD') {
          return http.Response('', files.contains(key) ? 200 : 404);
        }
        expect(request.method, 'POST');
        expect(key, official['object_key']);
        expect(request.headers['x-upsert'], 'false');
        expect(
          latin1.decode(request.bodyBytes),
          contains('content-type: image/jpeg'),
        );
        expect(files.add(key), isTrue);
        return _json({'Key': '$_bucket/$key'});
      });
      final repository = SupabaseAdoptionIdentityRepository(client);

      final attempt = await repository.start(_scope);
      expect(attempt.saved, {_selfie});
      expect(rows.keys, ['photo_with_id']);

      await repository.attach(
        _scope,
        _attempt,
        _id,
        testPhoto('synthetic').jpeg,
      );
      await repository.attach(
        _scope,
        _attempt,
        _id,
        testPhoto('synthetic').jpeg,
      );
      expect((await repository.start(_scope)).saved, {_selfie, _id});
      expect(
        (await repository.submit(_scope, _attempt)).status,
        AdoptionIdentityStatus.pending,
      );
    },
  );

  test('rejects mismatched account, request, and submission attempt', () async {
    var starts = 0;
    final client = await _client((request) {
      if (request.url.path == _start) {
        return _json({
          ..._attemptRow('draft'),
          if (++starts == 1)
            'profile_id': 'another-applicant'
          else
            'adoption_request_id': 'another-request',
        });
      }
      expect(request.url.path, _submit);
      return _json({..._attemptRow('pending'), 'id': 'another-attempt'});
    });
    final repository = SupabaseAdoptionIdentityRepository(client);

    await expectLater(
      repository.start((
        accountId: 'other',
        petId: 'pet-id',
        requestId: 'request-id',
      )),
      throwsA(isA<AuthException>()),
    );
    expect(starts, 0);
    await expectLater(repository.start(_scope), throwsFormatException);
    await expectLater(repository.start(_scope), throwsFormatException);
    await expectLater(
      repository.submit(_scope, _attempt),
      throwsFormatException,
    );
  });
}

Map<String, Object?> _attemptRow(String status) => {
  'id': _attempt,
  'profile_id': _scope.accountId,
  'adoption_request_id': _scope.requestId,
  'status': status,
};

Map<String, String> _metadata(String type) => {
  'verification_id': _attempt,
  'document_type': type,
  'provider': 'supabase',
  'bucket': _bucket,
  'object_key': '${_scope.accountId}/$_attempt/$type.jpg',
};

http.Response _json(Object object) => http.Response(
  jsonEncode(object),
  200,
  headers: {'content-type': 'application/json'},
);

Future<SupabaseClient> _client(
  http.Response Function(http.Request) handle,
) async {
  final client = SupabaseClient(
    'https://identity.example.test',
    'test-key',
    httpClient: MockClient((request) async {
      if (request.url.path == '/auth/v1/token') {
        return _json({
          'access_token': 'applicant-token',
          'refresh_token': 'applicant-refresh-token',
          'token_type': 'bearer',
          'user': {
            'id': _scope.accountId,
            'created_at': '2026-01-01T00:00:00Z',
          },
        });
      }
      final response = handle(request);
      return http.Response.bytes(
        response.bodyBytes,
        response.statusCode,
        headers: response.headers,
        request: request,
      );
    }),
  );
  addTearDown(client.dispose);
  await client.auth.signInWithPassword(
    email: 'qa@example.test',
    password: 'test',
  );
  return client;
}
