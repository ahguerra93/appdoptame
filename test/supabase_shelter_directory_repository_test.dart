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
      expect(request.url.path, '/rest/v1/rpc/list_approved_shelters');
      expect(request.headers['authorization'], 'Bearer adopter-token');
      expect(request.url.queryParameters, {
        'order': 'name.asc.nullslast,id.asc.nullslast',
        'offset': '0',
        'limit': '12',
      });
      return _response([
        {'id': 'a', 'name': 'Refugio', 'city': 'La Paz'},
        {'id': 'b', 'name': 'Refugio', 'city': 'El Alto'},
      ]);
    });

    expect(await LoadShelterDirectory(repository)(), [
      const ShelterDirectoryEntry(id: 'a', name: 'Refugio', city: 'La Paz'),
      const ShelterDirectoryEntry(id: 'b', name: 'Refugio', city: 'El Alto'),
    ]);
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
  jsonEncode(rows),
  200,
  headers: {'content-type': 'application/json'},
);
