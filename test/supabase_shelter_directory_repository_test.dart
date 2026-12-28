import 'dart:convert';

import 'package:appdoptame/features/shelters/data/supabase_shelter_directory_repository.dart';
import 'package:appdoptame/features/shelters/domain/load_shelter_directory.dart';
import 'package:appdoptame/features/shelters/domain/shelter_directory_entry.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

void main() {
  test('loads and maps the first 12 shelters ordered by name and ID', () async {
    final repository = _repository((request) async {
      expect(request.method, 'POST');
      expect(request.url.path, '/functions/v1/list-shelters');
      expect(request.headers['authorization'], 'Bearer adopter-token');
      expect(jsonDecode(request.body), {
        'scope': 'catalog',
        'page': 0,
        'page_size': 12,
      });
      return _response([
        {
          'id': 'a',
          'name': 'Refugio',
          'city': 'La Paz',
          'photos': [
            {
              'url': 'https://storage.example.test/cover.jpg',
              'expires_at': '2099-01-01T00:00:00Z',
            },
          ],
        },
        {'id': 'b', 'name': 'Refugio', 'city': 'El Alto'},
      ]);
    });

    final shelters = await LoadShelterDirectory(repository)();
    expect(shelters.map((shelter) => shelter.id), ['a', 'b']);
    expect(
      shelters.first.cover?.url,
      Uri.parse('https://storage.example.test/cover.jpg'),
    );
    expect(shelters.first.cover?.expiresAt, DateTime.utc(2099));
    expect(
      shelters.last,
      const ShelterDirectoryEntry(id: 'b', name: 'Refugio', city: 'El Alto'),
    );
  });

  test('reports a malformed directory row as a format error', () async {
    final repository = _repository(
      (_) async => _response([
        {'id': 'a', 'name': 'Refugio', 'city': null},
      ]),
    );

    await expectLater(
      LoadShelterDirectory(repository)(),
      throwsFormatException,
    );
  });
}

SupabaseShelterDirectoryRepository _repository(MockClientHandler handler) {
  final client = SupabaseClient(
    'https://project.example.test',
    'publishable-key',
    accessToken: () async => 'adopter-token',
    httpClient: MockClient((request) async {
      final response = await handler(request);
      return http.Response.bytes(
        response.bodyBytes,
        response.statusCode,
        headers: response.headers,
        request: request,
      );
    }),
  );
  addTearDown(client.dispose);
  return SupabaseShelterDirectoryRepository(client);
}

http.Response _response(List<Map<String, Object?>> rows) => http.Response(
  jsonEncode({'shelters': rows, 'page': 0, 'page_size': 12, 'has_more': false}),
  200,
  headers: {'content-type': 'application/json'},
);
