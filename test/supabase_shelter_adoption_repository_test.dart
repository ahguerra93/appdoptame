import 'dart:convert';

import 'package:appdoptame/features/shelters/data/supabase_shelter_adoption_repository.dart';
import 'package:appdoptame/features/shelters/domain/shelter_adoption.dart';
import 'package:appdoptame/features/shelters/domain/shelter_adoption_repository.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

const _requestId = 'aaafff00-0000-4000-8000-000000000001';
const _shelterPath = '/rest/v1/shelters';

void main() {
  test('loads filtered pages and request detail with covers', () async {
    final bodies = <Map>[];
    final repository = await _repository((request) async {
      if (request.url.path == _shelterPath) return _shelter();
      expect(request.url.path, '/functions/v1/list-adoption-requests');
      final body = jsonDecode(request.body) as Map;
      bodies.add(body);
      expect(body['scope'], 'shelter');
      expect(body['shelter_id'], 'shelter-a');
      expect(body['page_size'], 50);
      return _json({
        'requests': [_row(id: body['request_id'] ?? 'request-${body['page']}')],
        'has_more': body['request_id'] == null && body['page'] == 0,
      });
    });
    final entries = (await repository.load(
      'rep-a',
      ShelterAdoptionFilter.active,
    ))!;
    expect(entries.map((e) => e.id), ['request-0', 'request-1']);
    expect(entries.first.petName, 'Luna');
    expect(
      entries.first.coverPhotoUrl,
      Uri.parse('https://example.test/photo'),
    );
    expect(entries.first.coverPhotoExpiresAt, DateTime.utc(2026, 12, 27, 12));
    expect(bodies.first['statuses'], [
      'awaiting_verification',
      'pending',
      'in_progress',
    ]);
    final detail =
        await repository.find('rep-a', _requestId) as ShelterAdoptionFound;
    expect(detail.adoption.id, _requestId);
    expect(detail.adoption.applicantName, 'Ana Pérez');
    expect(bodies.last['request_id'], _requestId);
    expect(bodies.last.containsKey('statuses'), isFalse);
    expect(
      await repository.find('rep-a', 'invalid'),
      isA<ShelterAdoptionNotFound>(),
    );
    await expectLater(
      repository.load('rep-b', ShelterAdoptionFilter.active),
      throwsA(isA<AuthException>()),
    );
  });

  test('filters trials and distinguishes inaccessible shelter', () async {
    var calls = 0;
    final repository = await _repository((request) async {
      if (request.url.path == _shelterPath) {
        return calls++ == 0 ? _shelter() : _json([]);
      }
      final body = jsonDecode(request.body) as Map;
      expect(body['statuses'], ['in_progress']);
      return _json({'requests': [], 'has_more': false});
    });
    expect(
      await repository.load('rep-a', ShelterAdoptionFilter.inProgress),
      isEmpty,
    );
    expect(
      await repository.find('rep-a', _requestId),
      isA<ShelterAdoptionAccessUnavailable>(),
    );
  });

  test(
    'posts decisions with the request ID and distinguishes conflicts',
    () async {
      final paths = <String>[];
      final repository = await _repository((request) async {
        expect(request.method, 'POST');
        expect(jsonDecode(request.body), {
          'p_request_id': _requestId,
          if (request.url.path.endsWith('reject_adoption')) ...{
            'p_reason': 'Motivo',
            'p_identity_related': true,
          },
        });
        paths.add(request.url.path);
        return switch (request.url.path) {
          '/rest/v1/rpc/accept_adoption' => _json({'status': 'in_progress'}),
          '/rest/v1/rpc/reject_adoption' => _json({
            'code': '22023',
            'message': 'Stale status',
          }, status: 400),
          _ => _json({
            'code': '08006',
            'message': 'Connection failure',
          }, status: 503),
        };
      });

      await repository.decide(_requestId, ShelterAdoptionDecision.approve);
      await expectLater(
        repository.decide(
          _requestId,
          ShelterAdoptionDecision.reject,
          reason: ' Motivo ',
          identityRelated: true,
        ),
        throwsA(isA<ShelterAdoptionConflict>()),
      );
      await expectLater(
        repository.decide(_requestId, ShelterAdoptionDecision.complete),
        throwsA(isA<PostgrestException>()),
      );
      expect(paths, [
        '/rest/v1/rpc/accept_adoption',
        '/rest/v1/rpc/reject_adoption',
        '/rest/v1/rpc/complete_adoption',
      ]);
    },
  );
}

Future<SupabaseShelterAdoptionRepository> _repository(
  MockClientHandler handler,
) async {
  final client = SupabaseClient(
    'https://adoptions.example.test',
    'test-key',
    httpClient: MockClient((request) async {
      if (request.url.path == '/auth/v1/token') {
        return _json({
          'access_token': 'representative-token',
          'refresh_token': 'refresh',
          'token_type': 'bearer',
          'user': {'id': 'rep-a', 'created_at': '2026-01-01T00:00:00Z'},
        });
      }
      expect(request.headers['authorization'], 'Bearer representative-token');
      final response = await handler(request);
      return http.Response.bytes(
        response.bodyBytes,
        response.statusCode,
        headers: response.headers,
        request: request,
      );
    }),
    authOptions: const AuthClientOptions(autoRefreshToken: false),
  );
  addTearDown(client.dispose);
  await client.auth.signInWithPassword(
    email: 'rep@example.test',
    password: 'test',
  );
  return SupabaseShelterAdoptionRepository(client);
}

Map<String, Object?> _row({
  String id = _requestId,
  String status = 'pending',
}) => {
  'request_id': id,
  'pet_id': 'pet-a',
  'status': status,
  'created_at': '2026-12-13T12:00:00Z',
  'review_due_at': status == 'in_progress' ? '2026-12-27T12:00:00Z' : null,
  'applicant_first_name': ' Ana ',
  'applicant_first_surname': 'Pérez',
  'applicant_second_surname': null,
  'applicant_phone': '+591 70000000',
  'applicant_city': 'La Paz',
  'pet': {
    'id': 'pet-a',
    'name': 'Luna',
    'cover_photo': {
      'url': 'https://example.test/photo',
      'expires_at': '2026-12-27T12:00:00Z',
    },
  },
};

http.Response _shelter() => _json([
  {'id': 'shelter-a', 'name': 'Refugio de prueba'},
]);

http.Response _json(Object body, {int status = 200}) => http.Response(
  jsonEncode(body),
  status,
  headers: {'content-type': 'application/json; charset=utf-8'},
);
