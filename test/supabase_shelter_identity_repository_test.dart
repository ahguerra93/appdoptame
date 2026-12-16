import 'dart:convert';

import 'package:appdoptame/features/shelters/data/supabase_shelter_identity_repository.dart';
import 'package:appdoptame/features/shelters/domain/shelter_identity_verification.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'support/fake_pet_creation.dart';

const _account = 'representative';
const _shelter = 'shelter-id';
const _attempt = 'attempt-id';
const _bucket = 'identity-documents';
const _rows = '/rest/v1/identity_documents';
const _storage = '/storage/v1/object/$_bucket/';
const _start = '/rest/v1/rpc/start_shelter_identity';
const _submit = '/rest/v1/rpc/submit_identity_verification';
const _withId = ShelterIdentityDocument.photoWithId;
const _official = ShelterIdentityDocument.officialId;

void main() {
  test('starts, resumes, and submits with both private files registered', () async {
    final objects = <String>{};
    final rows = <String, Map<String, dynamic>>{};
    final uploads = <String>[];
    var failRegistration = true;
    final client = await _client((request) async {
      expect(request.headers['authorization'], 'Bearer representative-token');
      final path = request.url.path;
      if (path == _start) {
        expect(request.method, 'POST');
        expect(jsonDecode(request.body), {'p_shelter_id': _shelter});
        return _json(_attemptRow('draft'));
      }
      if (path == _submit) {
        expect(request.method, 'POST');
        expect(jsonDecode(request.body), {'p_verification_id': _attempt});
        expect(rows.keys, unorderedEquals(['photo_with_id', 'official_id']));
        expect(
          objects,
          containsAll(rows.values.map((row) => row['object_key'])),
        );
        return _json(_attemptRow('pending'));
      }
      if (path == _rows) {
        if (request.method == 'GET') {
          expect(
            request.url.queryParameters['verification_id'],
            'eq.$_attempt',
          );
          final filter = request.url.queryParameters['document_type'];
          return _json(
            filter == null
                ? rows.values.toList()
                : [
                    for (final row in rows.values)
                      if (filter == 'eq.${row['document_type']}') row,
                  ],
          );
        }
        expect(request.method, 'POST');
        final row = jsonDecode(request.body) as Map<String, dynamic>;
        final type = row['document_type'] as String;
        expect(row, {
          'verification_id': _attempt,
          'document_type': type,
          'provider': 'supabase',
          'bucket': _bucket,
          'object_key':
              '$_account/$_attempt/${type == 'photo_with_id' ? 'with-id' : 'official'}.jpg',
        });
        expect(objects, contains(row['object_key']));
        if (type == 'official_id' && failRegistration) {
          failRegistration = false;
          return _json({'code': 'XX000', 'message': 'temporary failure'}, 500);
        }
        rows[type] = row;
        return http.Response('', 201);
      }
      expect(path, startsWith(_storage));
      final key = path.substring(_storage.length);
      if (request.method == 'HEAD') {
        return http.Response('', objects.contains(key) ? 200 : 404);
      }
      expect(request.method, 'POST');
      expect(request.headers['x-upsert'], 'false');
      expect(
        latin1.decode(request.bodyBytes),
        contains('content-type: image/jpeg'),
      );
      expect(objects.add(key), isTrue);
      uploads.add(key);
      return _json({'Key': '$_bucket/$key'});
    });
    final repository = SupabaseShelterIdentityRepository(client);

    final draft = await repository.start(_account, _shelter);
    expect(draft.status, ShelterIdentityStatus.draft);
    expect(draft.documents, isEmpty);
    await repository.attach(_account, draft.id, _withId, testPhoto('with-id'));
    await expectLater(
      repository.attach(_account, draft.id, _official, testPhoto('official')),
      throwsA(isA<PostgrestException>()),
    );

    final resumed = await repository.start(_account, _shelter);
    expect(resumed.id, draft.id);
    expect(resumed.documents, {_withId});
    await repository.attach(
      _account,
      resumed.id,
      _official,
      testPhoto('official'),
    );
    expect(uploads, [
      '$_account/$_attempt/with-id.jpg',
      '$_account/$_attempt/official.jpg',
    ]);
    expect(
      await repository.submit(_account, _shelter, resumed.id),
      ShelterIdentityStatus.pending,
    );
  });

  test(
    'an existing pending attempt skips document and storage reads',
    () async {
      final client = await _client((request) async {
        expect(request.url.path, _start);
        return _json(_attemptRow('pending'));
      });
      final repository = SupabaseShelterIdentityRepository(client);
      final attempt = await repository.start(_account, _shelter);
      expect(attempt.status, ShelterIdentityStatus.pending);
    },
  );

  test('stops before upload when the signed-in account changes', () async {
    late final SupabaseClient client;
    client = await _client((request) async {
      if (request.url.path == _rows) return _json([]);
      expect(request.method, 'HEAD');
      expect(request.url.path, '$_storage$_account/$_attempt/with-id.jpg');
      await _signIn(client, 'other');
      return http.Response('', 404);
    });
    final repository = SupabaseShelterIdentityRepository(client);
    await expectLater(
      repository.attach(_account, _attempt, _withId, testPhoto('with-id')),
      throwsA(isA<AuthException>()),
    );
  });

  test('rejects a response scoped to a different shelter', () async {
    final client = await _client((request) async {
      expect(request.url.path, _start);
      return _json({..._attemptRow('draft'), 'shelter_id': 'another-shelter'});
    });
    final repository = SupabaseShelterIdentityRepository(client);
    await expectLater(
      repository.start(_account, _shelter),
      throwsFormatException,
    );
  });
}

Map<String, Object> _attemptRow(String status) => {
  'id': _attempt,
  'shelter_id': _shelter,
  'profile_id': _account,
  'status': status,
};

Future<SupabaseClient> _client(
  Future<http.Response> Function(http.Request) handle,
) async {
  final client = SupabaseClient(
    'https://project.example.test',
    'publishable-key',
    authOptions: const AuthClientOptions(autoRefreshToken: false),
    httpClient: MockClient((request) async {
      final response = await handle(request);
      return http.Response.bytes(
        response.bodyBytes,
        response.statusCode,
        headers: response.headers,
        request: request,
      );
    }),
  );
  addTearDown(client.dispose);
  await _signIn(client, _account);
  return client;
}

Future<void> _signIn(SupabaseClient client, String account) async {
  await client.auth.recoverSession(
    jsonEncode({
      'access_token': '$account-token',
      'token_type': 'bearer',
      'user': {'id': account},
    }),
  );
}

http.Response _json(Object body, [int status = 200]) => http.Response(
  jsonEncode(body),
  status,
  headers: {'content-type': 'application/json'},
);
