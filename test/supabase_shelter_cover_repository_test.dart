import 'dart:convert';

import 'package:appdoptame/features/shelters/data/supabase_shelter_cover_repository.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

void main() {
  test(
    'loads the approved shelter cover through the signed-in function',
    () async {
      const shelterId = '27b65f9d-c6ba-405c-8835-27702b9caa94';
      const url = 'https://storage.example.test/cover.jpg?token=example';
      const expiresAt = '2099-01-01T00:00:00Z';
      var photos = <Object?>[
        {'url': url, 'expires_at': expiresAt},
        {
          'url': 'https://storage.example.test/second.jpg',
          'expires_at': expiresAt,
        },
      ];
      final client = SupabaseClient(
        'https://shelters.example.test',
        'test-key',
        accessToken: () async => 'representative-token',
        httpClient: MockClient((request) async {
          expect(
            request.headers['authorization'],
            'Bearer representative-token',
          );
          final Object data;
          if (request.url.path == '/rest/v1/shelters') {
            expect(
              request.url.queryParameters['representative_id'],
              'eq.rep-a',
            );
            expect(request.url.queryParameters['can_operate'], 'eq.true');
            data = {'id': shelterId, 'name': 'QA Shelter'};
          } else {
            expect(request.url.path, '/functions/v1/list-shelters');
            expect(request.method, 'POST');
            expect(jsonDecode(request.body), {
              'scope': 'own',
              'shelter_id': shelterId,
              'page': 0,
              'page_size': 1,
            });
            data = {
              'page': 0,
              'page_size': 1,
              'has_more': false,
              'shelters': [
                {'id': shelterId, 'photos': photos},
              ],
            };
          }
          return http.Response(
            jsonEncode(data),
            200,
            headers: {'content-type': 'application/json'},
            request: request,
          );
        }),
      );
      addTearDown(client.dispose);
      final repository = SupabaseShelterCoverRepository(client);

      final cover = await repository.load('rep-a');
      expect(cover?.url, Uri.parse(url));
      expect(cover?.expiresAt, DateTime.parse(expiresAt));

      photos = [
        {'url': null, 'expires_at': null},
      ];
      expect(await repository.load('rep-a'), isNull);

      photos = [];
      expect(await repository.load('rep-a'), isNull);
    },
  );
}
