import 'dart:convert';

import 'package:appdoptame/common/domain/bolivian_department.dart';
import 'package:appdoptame/features/shelters/data/supabase_shelter_registration_repository.dart';
import 'package:appdoptame/features/shelters/domain/shelter_registration.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'support/fake_pet_creation.dart';

const _account = 'representative';
const _shelter = 'shelter-id';
const _key = '$_shelter/photo-id.jpg';
const _storage = '/storage/v1/object';
const _bucket = 'shelter-photos';
const _rows = '/rest/v1/shelter_photos';

void main() {
  test(
    'loads the phone only from the bound representative and shelter',
    () async {
      final repository = await _repository((request) async {
        expect(request.method, 'GET');
        expect(request.url.path, '/rest/v1/shelters');
        expect(request.url.queryParameters, {
          'select': 'phone',
          'id': 'eq.$_shelter',
          'representative_id': 'eq.$_account',
        });
        return _json([
          {'phone': '+59171234567'},
        ]);
      });

      expect(await repository.loadPhone(_account, _shelter), '+59171234567');
      await expectLater(
        repository.loadPhone('other-account', _shelter),
        throwsA(isA<AuthException>()),
      );
    },
  );

  test(
    'saves nullable details with the representative session and bound ID',
    () async {
      final repository = await _repository((request) async {
        expect(request.url.path, '/rest/v1/rpc/save_shelter_registration');
        expect(request.headers['accept'], 'application/vnd.pgrst.object+json');
        expect(jsonDecode(request.body), {
          'p_shelter_id': _shelter,
          'p_name': 'Huellitas',
          'p_phone': '+59171234567',
          'p_contact_email': null,
          'p_address': 'Av. Central',
          'p_city': 'La Paz',
          'p_department': 'la_paz',
          'p_postal_code': null,
        });
        return _json({
          'id': _shelter,
          'representative_id': _account,
          'status': 'pending',
          'name': 'Huellitas',
          'phone': '+59171234567',
          'contact_email': null,
          'address': 'Av. Central',
          'city': 'La Paz',
          'department': 'la_paz',
          'postal_code': null,
          'rejection_reason': null,
        });
      });
      const details = ShelterRegistrationDetails(
        name: 'Huellitas',
        phone: '+59171234567',
        address: 'Av. Central',
        city: 'La Paz',
        department: BolivianDepartment.laPaz,
      );
      final saved = await repository.save(_account, _shelter, details);
      expect(saved.id, _shelter);
      expect(saved.details, details);
      await expectLater(
        repository.save('other-account', _shelter, details),
        throwsA(isA<AuthException>()),
      );
    },
  );

  test('retries metadata without reuploading the object and reloads a conflicting position', () async {
    final positions = <int>[];
    final rows = <Map<String, Object>>[];
    var uploads = 0;
    final repository = await _repository((request) async {
      switch (request.url.path) {
        case '$_storage/$_bucket/$_key':
          if (request.method == 'HEAD') {
            return http.Response('', uploads == 0 ? 404 : 200);
          }
          expect(request.headers['x-upsert'], 'false');
          expect(
            latin1.decode(request.bodyBytes),
            contains('content-type: image/jpeg'),
          );
          uploads++;
          return _json({'Key': '$_bucket/$_key'});
        case _rows:
          if (request.method == 'GET') return _json(rows);
          final body = jsonDecode(request.body) as Map<String, dynamic>;
          expect(body['object_key'], _key);
          expect(body['shelter_id'], _shelter);
          expect(body['bucket'], _bucket);
          expect(body['provider'], 'supabase');
          final position = body['sort_order'] as int;
          positions.add(position);
          if (positions.length == 1) {
            return _json({
              'code': 'XX000',
              'message': 'temporary failure',
            }, 500);
          }
          if (positions.length == 2) {
            rows.add({'object_key': '$_shelter/cover.jpg', 'sort_order': 0});
            return _json({
              'code': '23505',
              'message': 'position occupied',
            }, 409);
          }
          rows.add({'object_key': _key, 'sort_order': position});
          return http.Response('', 201);
        case '$_storage/sign/$_bucket/$_key':
        case '$_storage/sign/$_bucket/$_shelter/cover.jpg':
          expect(jsonDecode(request.body), {'expiresIn': 900});
          return _json({'signedURL': '/object/sign/$_bucket/$_key?token=test'});
        default:
          fail('Unexpected request ${request.method} ${request.url}');
      }
    });
    final photo = testPhoto('photo-id');
    await expectLater(
      repository.attachPhoto(_account, _shelter, photo),
      throwsA(isA<PostgrestException>()),
    );
    final saved = await repository.attachPhoto(_account, _shelter, photo);
    expect(uploads, 1);
    expect(positions, [0, 0, 1]);
    expect(saved.map((photo) => photo.position), [0, 1]);
    expect(saved.last.previewUrl!.queryParameters['token'], 'test');
    await repository.attachPhoto(_account, _shelter, photo);
    expect(uploads, 1);
    expect(positions, [0, 0, 1]);
  });

  test('keeps deleting metadata before retrying Storage cleanup', () async {
    final paths = <String>[];
    var storageRemovals = 0;
    final repository = await _repository((request) async {
      expect(request.method, 'DELETE');
      paths.add(request.url.path);
      if (request.url.path == _rows) {
        expect(request.url.queryParameters, {
          'shelter_id': 'eq.$_shelter',
          'object_key': 'eq.$_key',
        });
        return http.Response('', 204);
      }
      expect(request.url.path, '$_storage/$_bucket');
      expect(jsonDecode(request.body), {
        'prefixes': [_key],
      });
      storageRemovals++;
      if (storageRemovals == 1) {
        return _json({
          'message': 'temporary failure',
          'statusCode': '500',
        }, 500);
      }
      return _json([
        {'name': _key},
      ]);
    });
    await expectLater(
      repository.removePhoto(_account, _shelter, _key),
      throwsA(isA<StorageException>()),
    );
    await repository.removePhoto(_account, _shelter, _key);
    expect(paths, [_rows, '$_storage/$_bucket', _rows, '$_storage/$_bucket']);
  });
}

Future<SupabaseShelterRegistrationRepository> _repository(
  Future<http.Response> Function(http.Request) handle,
) async {
  final client = SupabaseClient(
    'https://project.example.test',
    'publishable-key',
    authOptions: const AuthClientOptions(autoRefreshToken: false),
    httpClient: MockClient((request) async {
      expect(request.headers['authorization'], 'Bearer representative-token');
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
  await client.auth.recoverSession(
    jsonEncode({
      'access_token': 'representative-token',
      'token_type': 'bearer',
      'user': {'id': _account},
    }),
  );
  return SupabaseShelterRegistrationRepository(client);
}

http.Response _json(Object body, [int status = 200]) => http.Response(
  jsonEncode(body),
  status,
  headers: {'content-type': 'application/json'},
);
