import 'dart:convert';

import 'package:appdoptame/common/domain/adoption_status.dart';
import 'package:appdoptame/features/shelters/data/supabase_shelter_adoption_repository.dart';
import 'package:appdoptame/features/shelters/domain/shelter_adoption.dart';
import 'package:appdoptame/features/shelters/domain/shelter_adoption_repository.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

const _requestId = 'aaafff00-0000-4000-8000-000000000001';
const _shelterPath = '/rest/v1/shelters';
const _requestsPath = '/rest/v1/rpc/shelter_adoption_requests';
const _petsPath = '/rest/v1/pets';

void main() {
  test(
    'filters before paging and looks up each distinct dog once per page',
    () async {
      final paths = <String>[];
      final repository = _repository((request) async {
        final path = request.url.path;
        final query = request.url.queryParameters;
        paths.add(path);
        if (path == _shelterPath) {
          expect(query, {
            'select': 'id,name',
            'representative_id': 'eq.rep-a',
            'status': 'eq.approved',
            'order': 'created_at.asc.nullslast,id.asc.nullslast',
            'limit': '1',
          });
          return _shelter();
        }
        if (path == _requestsPath) {
          expect(request.method, 'POST');
          expect(jsonDecode(request.body), {'shelter': 'shelter-a'});
          expect(query['status'], 'in.("pending","in_progress")');
          expect(
            query['order'],
            'created_at.desc.nullslast,request_id.desc.nullslast',
          );
          expect(query['limit'], '50');
          if (query['offset'] == '0') {
            return _json([
              for (var i = 0; i < 50; i++)
                _row(
                  id: 'request-$i',
                  status: i == 0 ? 'in_progress' : 'pending',
                ),
            ]);
          }
          expect(query['offset'], '50');
          return _json([_row(id: 'last')]);
        }
        expect(path, _petsPath);
        expect(query, {
          'select': 'id,name',
          'shelter_id': 'eq.shelter-a',
          'id': 'in.("pet-a")',
        });
        return _pets();
      });

      final adoptions = (await repository.load(
        'rep-a',
        ShelterAdoptionFilter.active,
      ))!;
      expect(paths, [
        _shelterPath,
        _requestsPath,
        _petsPath,
        _requestsPath,
        _petsPath,
      ]);
      expect(adoptions, hasLength(51));
      expect(adoptions.first.id, 'request-0');
      expect(adoptions.last.id, 'last');
      expect(adoptions.first.status, AdoptionStatus.inProgress);
      expect(adoptions.first.petName, 'Luna');
      expect(adoptions.first.applicantName, 'Ana Pérez');
      expect(adoptions.first.reviewDueAt, DateTime.utc(2026, 12, 27, 12));
    },
  );

  test(
    'applies the in-progress filter and skips the dog query when empty',
    () async {
      final repository = _repository((request) async {
        if (request.url.path == _shelterPath) return _shelter();
        expect(request.url.path, _requestsPath);
        expect(request.url.queryParameters['status'], 'eq.in_progress');
        return _json([]);
      });
      expect(
        await repository.load('rep-a', ShelterAdoptionFilter.inProgress),
        isEmpty,
      );
    },
  );

  test(
    'distinguishes an account without an approved shelter from an empty queue',
    () async {
      final repository = _repository((request) async {
        expect(request.url.path, _shelterPath);
        return _json([]);
      });
      expect(
        await repository.load('rep-b', ShelterAdoptionFilter.active),
        isNull,
      );
      expect(
        await repository.find('rep-b', _requestId),
        isA<ShelterAdoptionAccessUnavailable>(),
      );
    },
  );

  test(
    'loads a detail by request ID and keeps the current status and contact',
    () async {
      final repository = _repository((request) async {
        switch (request.url.path) {
          case _shelterPath:
            return _shelter();
          case _requestsPath:
            expect(request.url.queryParameters, {
              'request_id': 'eq.$_requestId',
            });
            return _json([_row(status: 'completed')]);
          default:
            expect(request.url.path, _petsPath);
            return _pets();
        }
      });

      final result = await repository.find('rep-a', _requestId);
      final adoption = (result as ShelterAdoptionFound).adoption;
      expect(adoption.id, _requestId);
      expect(adoption.status, AdoptionStatus.completed);
      expect(adoption.applicantPhone, '+591 70000000');
      expect(adoption.applicantCity, 'La Paz');
      expect(adoption.petName, 'Luna');
      expect(adoption.toString(), isNot(contains(adoption.applicantPhone!)));
    },
  );

  test('returns not found for invalid and missing detail links', () async {
    var rpcCalls = 0;
    final repository = _repository((request) async {
      if (request.url.path == _shelterPath) return _shelter();
      expect(request.url.path, _requestsPath);
      rpcCalls++;
      return _json([]);
    });

    expect(
      await repository.find('rep-a', 'unknown'),
      isA<ShelterAdoptionNotFound>(),
    );
    expect(rpcCalls, 0);
    expect(
      await repository.find('rep-a', _requestId),
      isA<ShelterAdoptionNotFound>(),
    );
    expect(rpcCalls, 1);
  });

  test(
    'posts decisions with the request ID and distinguishes conflicts',
    () async {
      final paths = <String>[];
      final repository = _repository((request) async {
        expect(request.method, 'POST');
        expect(jsonDecode(request.body), {'p_request_id': _requestId});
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
        repository.decide(_requestId, ShelterAdoptionDecision.reject),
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

SupabaseShelterAdoptionRepository _repository(MockClientHandler handler) {
  final client = SupabaseClient(
    'https://adoptions.example.test',
    'test-key',
    accessToken: () async => 'representative-token',
    httpClient: MockClient((request) async {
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
};

http.Response _shelter() => _json([
  {'id': 'shelter-a', 'name': 'Refugio de prueba'},
]);

http.Response _pets() => _json([
  {'id': 'pet-a', 'name': 'Luna'},
]);

http.Response _json(Object body, {int status = 200}) => http.Response(
  jsonEncode(body),
  status,
  headers: {'content-type': 'application/json; charset=utf-8'},
);
