import 'dart:convert';

import 'package:appdoptame/features/pets/data/supabase_pet_catalog_repository.dart';
import 'package:appdoptame/features/pets/domain/pet_attributes.dart';
import 'package:appdoptame/features/pets/domain/pet_catalog_filters.dart';
import 'package:appdoptame/features/pets/domain/pet_catalog_repository.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

const _petId = '91f35a5a-4082-4cdb-8024-4e9aa7de31de';
const _accountId = 'cc320ef2-eaaf-49cd-8498-f109c08802e2';
const _noAdoption = {
  'request_id': null,
  'request_status': null,
  'profile_completed': false,
  'identity_submitted': false,
  'identity_verified': false,
  'identity_status': null,
  'identity_rejection_reason': null,
};
const _shelterId = 'e3b42443-95b1-4784-999f-d49068ada839';
const _pet = {
  'id': _petId,
  'shelter_id': _shelterId,
  'name': ' Moka ',
  'age_group': 'young',
  'sex': 'female',
  'housing': 'both',
  'temperament': ['calm', 'unknown'],
  'good_with_people': true,
  'vaccinations_up_to_date': false,
  'published_at': '2026-12-13T11:35:00Z',
};

void main() {
  test(
    'loads four recent pets in creation order and batch signs covers',
    () async {
      const unsignedId = 'unsigned-pet';
      const missingId = 'missing-cover';
      const invalidId = 'invalid-cover';
      Map<String, Object?> photo(String path) => {
        'provider': 'supabase',
        'bucket': 'pet-photos',
        'object_key': path,
      };

      final requests = <String>[];
      final repository = await _signedInRepository((request) {
        requests.add(request.url.path);
        final query = request.url.queryParameters;
        switch (request.url.path) {
          case '/rest/v1/available_pets':
            expect(
              query['order'],
              'created_at.desc.nullslast,id.asc.nullslast',
            );
            expect(query['offset'], '0');
            expect(query['limit'], '4');
            expect(
              query['select'],
              contains('pet_photos!pet_photos_pet_id_fkey('),
            );
            expect(query['select'], isNot(contains('!inner')));
            expect(
              query['pet_photos.order'],
              'sort_order.asc.nullslast,id.asc.nullslast',
            );
            expect(query['pet_photos.limit'], '1');
            return _json([
              {
                ..._pet,
                'created_at': '2026-12-12T00:00:00Z',
                'pet_photos': [photo('$_petId/cover.png')],
              },
              {
                ..._pet,
                'id': unsignedId,
                'created_at': '2026-12-12T00:00:00Z',
                'published_at': '2026-12-14T00:00:00Z',
                'pet_photos': [photo('$unsignedId/cover.png')],
              },
              {
                ..._pet,
                'id': missingId,
                'created_at': '2026-12-11T00:00:00Z',
                'pet_photos': [],
              },
              {
                ..._pet,
                'id': invalidId,
                'created_at': '2026-12-10T00:00:00Z',
                'pet_photos': [photo('another-pet/cover.png')],
              },
            ]);
          case '/storage/v1/object/sign/pet-photos':
            expect(jsonDecode(request.body), {
              'expiresIn': 900,
              'paths': ['$_petId/cover.png', '$unsignedId/cover.png'],
            });
            return _json([
              {'path': '$unsignedId/cover.png', 'error': 'Not found'},
              {
                'path': '$_petId/cover.png',
                'signedURL': '/object/sign/pet-photos/cover.png?token=example',
              },
            ]);
          default:
            fail('Unexpected request to ${request.url.path}');
        }
      });

      final pets = await repository.loadRecentPets(accountId: _accountId);
      expect(pets.map((pet) => pet.id), [
        _petId,
        unsignedId,
        missingId,
        invalidId,
      ]);
      expect(pets.first.name, 'Moka');
      expect(pets.first.age, PetAge.young);
      expect(pets.first.cover?.url.queryParameters['token'], 'example');
      expect(pets.skip(1).map((pet) => pet.cover), everyElement(isNull));
      await expectLater(
        repository.loadRecentPets(accountId: 'other-account'),
        throwsA(PetCatalogFailure.session),
      );
      expect(requests, [
        '/rest/v1/available_pets',
        '/storage/v1/object/sign/pet-photos',
      ]);
    },
  );

  test('pages saved rows and batches availability and cover signing', () async {
    const hiddenId = 'hidden-pet';
    const reservedId = 'reserved-pet';
    const savedAt = '2026-12-14T12:30:00+00:00';
    Map<String, Object?> saved(String id, Object? pet) => {
      'pet_id': id,
      'created_at': savedAt,
      'pet': pet,
    };
    Map<String, Object?> visible(String id) => {
      ..._pet,
      'id': id,
      'pet_photos': [
        {
          'provider': 'supabase',
          'bucket': 'pet-photos',
          'object_key': '$id/cover.png',
        },
      ],
    };

    final requests = <String>[];
    final repository = await _signedInRepository((request) {
      requests.add(request.url.path);
      final query = request.url.queryParameters;
      switch (request.url.path) {
        case '/rest/v1/favorites':
          expect(query['profile_id'], 'eq.$_accountId');
          expect(
            query['order'],
            'created_at.desc.nullslast,pet_id.asc.nullslast',
          );
          expect(query['select'], contains('pet:pets!favorites_pet_id_fkey('));
          expect(query['select'], isNot(contains('!inner')));
          expect(
            query['pet.pet_photos.order'],
            'sort_order.asc.nullslast,id.asc.nullslast',
          );
          expect(query['pet.pet_photos.limit'], '1');
          expect(query['limit'], '21');
          if (query['offset'] == '20') return _json([saved('extra', null)]);
          expect(query['offset'], '0');
          return _json([
            saved(_petId, visible(_petId)),
            saved(hiddenId, null),
            saved(reservedId, visible(reservedId)),
            for (var i = 3; i < 20; i++) saved('hidden-$i', null),
            saved('extra', visible('extra')),
          ]);
        case '/rest/v1/available_pets':
          expect(query['id'], 'in.("$_petId","$reservedId")');
          return _json([
            {'id': _petId},
          ]);
        case '/storage/v1/object/sign/pet-photos':
          expect(jsonDecode(request.body), {
            'expiresIn': 900,
            'paths': ['$_petId/cover.png', '$reservedId/cover.png'],
          });
          return _json([
            {'path': '$reservedId/cover.png', 'error': 'Not found'},
            {
              'path': '$_petId/cover.png',
              'signedURL': '/object/sign/pet-photos/cover.png?token=example',
            },
          ]);
        default:
          fail('Unexpected request to ${request.url.path}');
      }
    });

    final first = await repository.loadFavoritePets(
      accountId: _accountId,
      page: 0,
    );
    expect(first.hasMore, isTrue);
    expect(first.entries, hasLength(20));
    final available = first.entries[0];
    expect(available.petId, _petId);
    expect(available.savedAt, DateTime.parse(savedAt));
    expect(available.pet?.isFavorite, isTrue);
    expect(available.pet?.name, 'Moka');
    expect(available.pet?.age, PetAge.young);
    expect(available.isAvailable, isTrue);
    expect(available.pet?.cover?.url.queryParameters['token'], 'example');
    expect(first.entries[1].petId, hiddenId);
    expect(first.entries[1].pet, isNull);
    expect(first.entries[1].isAvailable, isFalse);
    expect(first.entries[2].pet?.name, 'Moka');
    expect(first.entries[2].pet?.cover, isNull);
    expect(first.entries[2].isAvailable, isFalse);

    final second = await repository.loadFavoritePets(
      accountId: _accountId,
      page: 1,
    );
    expect(second.hasMore, isFalse);
    expect(second.entries.single.petId, 'extra');
    expect(requests, [
      '/rest/v1/favorites',
      '/rest/v1/available_pets',
      '/storage/v1/object/sign/pet-photos',
      '/rest/v1/favorites',
    ]);
    await expectLater(
      repository.loadFavoritePets(accountId: 'other-account', page: 0),
      throwsA(PetCatalogFailure.session),
    );
    expect(requests, hasLength(4));
  });

  test(
    'sets favorites with duplicate-safe saves and account-scoped deletes',
    () async {
      final requests = <http.Request>[];
      final repository = await _signedInRepository((request) {
        requests.add(request);
        return http.Response('', request.method == 'POST' ? 201 : 204);
      });

      for (final isFavorite in [true, true, false, false]) {
        await repository.setFavorite(
          accountId: _accountId,
          petId: _petId,
          isFavorite: isFavorite,
        );
      }
      expect(requests.map((request) => request.method), [
        'POST',
        'POST',
        'DELETE',
        'DELETE',
      ]);
      for (final request in requests) {
        expect(request.url.path, '/rest/v1/favorites');
        expect(request.headers['authorization'], 'Bearer adopter-token');
      }
      for (final save in requests.take(2)) {
        expect(save.url.queryParameters['on_conflict'], 'profile_id,pet_id');
        expect(
          save.headers['prefer'],
          contains('resolution=ignore-duplicates'),
        );
        expect(jsonDecode(save.body), {
          'profile_id': _accountId,
          'pet_id': _petId,
        });
      }
      for (final remove in requests.skip(2)) {
        expect(remove.url.queryParameters, {
          'profile_id': 'eq.$_accountId',
          'pet_id': 'eq.$_petId',
        });
      }
    },
  );

  test('rejects a favorite write for a different account', () async {
    final repository = await _signedInRepository(
      (request) => fail('Unexpected request to ${request.url.path}'),
    );
    await expectLater(
      repository.setFavorite(
        accountId: 'other-account',
        petId: _petId,
        isFavorite: false,
      ),
      throwsA(PetCatalogFailure.session),
    );
  });

  for (final (status, code, failure) in [
    (401, 'PGRST301', PetCatalogFailure.session),
    (403, '42501', PetCatalogFailure.retryable),
  ]) {
    test('maps favorite write error $code', () async {
      final repository = await _signedInRepository(
        (_) => _json({'code': code, 'message': 'write failed'}, status: status),
      );
      await expectLater(
        repository.setFavorite(
          accountId: _accountId,
          petId: _petId,
          isFavorite: true,
        ),
        throwsA(failure),
      );
    });
  }

  test('sends only active catalog filters and decodes typed rows', () async {
    final requests = <Object?>[];
    final repository = _repository((request) async {
      expect(request.url.path, '/functions/v1/list-pets');
      expect(request.method, 'POST');
      final body = jsonDecode(request.body) as Map<String, dynamic>;
      requests.add(body);
      return _json({
        'page': body['page'],
        'page_size': 20,
        'has_more': false,
        'pets': [
          {
            ..._pet,
            'is_favorite': true,
            'photos': [
              {
                'url': 'https://catalog.example.test/moka.png?token=example',
                'expires_at': '2099-01-01T00:00:00Z',
              },
            ],
          },
          {
            ..._pet,
            'id': 'missing-photo',
            'is_favorite': false,
            'photos': [
              {'url': null, 'expires_at': null},
            ],
          },
          {..._pet, 'id': 'missing-favorite'},
        ],
      });
    });

    await repository.loadPage(page: 0, filters: const PetFilterSelection());
    final page = await repository.loadPage(
      page: 1,
      filters: const PetFilterSelection(
        ages: {PetAge.senior, PetAge.puppy},
        sex: PetSex.female,
        housing: PetHousing.apartment,
        energy: PetEnergy.medium,
        goodWithOtherPets: true,
        health: {
          PetHealth.sterilized,
          PetHealth.vaccinated,
          PetHealth.dewormed,
        },
      ),
    );

    expect(requests, [
      {'scope': 'catalog', 'page': 0, 'page_size': 20},
      {
        'scope': 'catalog',
        'page': 1,
        'page_size': 20,
        'age_group': ['puppy', 'senior'],
        'sex': 'female',
        'housing': 'apartment',
        'energy': 'medium',
        'good_with_other_pets': true,
        'sterilized': true,
        'vaccinations_up_to_date': true,
        'dewormed': true,
      },
    ]);
    final dog = page.pets.first;
    expect(dog.id, _petId);
    expect(dog.shelterId, _shelterId);
    expect(dog.name, 'Moka');
    expect(dog.age, PetAge.young);
    expect(dog.sex, PetSex.female);
    expect(dog.housing, PetHousing.both);
    expect(dog.temperament, [PetTemperament.calm]);
    expect(dog.goodWithPeople, isTrue);
    expect(dog.vaccinationsUpToDate, isFalse);
    expect(page.pets.map((pet) => pet.isFavorite), [true, false, false]);
    expect(dog.publishedAt, DateTime.utc(2026, 12, 13, 11, 35));
    expect(dog.cover?.expiresAt, DateTime.utc(2099));
    expect(page.pets[1].cover, isNull);
    expect(page.hasMore, isFalse);
  });

  for (final (status, failure) in [
    (400, PetCatalogFailure.invalidRequest),
    (401, PetCatalogFailure.session),
    (502, PetCatalogFailure.retryable),
  ]) {
    test('maps Edge Function HTTP $status to the expected failure', () async {
      final repository = _repository((_) async => _json({}, status: status));
      await expectLater(
        repository.loadPage(page: 0, filters: const PetFilterSelection()),
        throwsA(failure),
      );
    });
  }

  test(
    'treats a malformed response and network failure as retryable',
    () async {
      var calls = 0;
      final repository = _repository((request) async {
        if (calls++ == 0) return _json({'pets': []});
        throw http.ClientException('Network failed', request.url);
      });
      for (var attempt = 0; attempt < 2; attempt++) {
        await expectLater(
          repository.loadPage(page: 0, filters: const PetFilterSelection()),
          throwsA(PetCatalogFailure.retryable),
        );
      }
    },
  );

  test(
    'resolves the approved shelter and signs gallery in photo order',
    () async {
      final calls = <String>[];
      final repository = _repository((request) async {
        final path = request.url.path;
        calls.add(path);
        switch (path) {
          case '/rest/v1/rpc/adoption_request_readiness':
            expect(jsonDecode(request.body), {'p_pet_id': _petId});
            return _json(_noAdoption);
          case '/rest/v1/available_pets':
            expect(request.url.queryParameters['id'], 'eq.$_petId');
            expect(
              request.url.queryParameters['select'],
              '*,viewer_favorites:favorites!favorites_pet_id_fkey(pet_id)',
            );
            return _json([
              {
                ..._pet,
                'viewer_favorites': [
                  {'pet_id': _petId},
                ],
              },
            ]);
          case '/rest/v1/rpc/list_approved_shelters':
            expect(request.url.queryParameters['id'], 'eq.$_shelterId');
            return _json({
              'name': 'Approved shelter',
              'identity_verified': true,
            });
          case '/rest/v1/pet_photos':
            expect(request.url.queryParameters['pet_id'], 'eq.$_petId');
            expect(request.url.queryParameters['bucket'], 'eq.pet-photos');
            expect(request.url.queryParameters['provider'], 'eq.supabase');
            expect(
              request.url.queryParameters['order'],
              'sort_order.asc.nullslast,id.asc.nullslast',
            );
            return _json([
              {'object_key': '$_petId/first.png'},
              {'object_key': '$_petId/missing.png'},
              {'object_key': '$_petId/last.png'},
              {'object_key': 'another-pet/never-sign.png'},
            ]);
          case '/storage/v1/object/sign/pet-photos':
            expect(jsonDecode(request.body), {
              'expiresIn': 900,
              'paths': [
                '$_petId/first.png',
                '$_petId/missing.png',
                '$_petId/last.png',
              ],
            });
            return _json([
              {
                'path': '$_petId/last.png',
                'signedURL': '/object/sign/pet-photos/last.png?token=second',
              },
              {'path': '$_petId/missing.png', 'error': 'Not found'},
              {
                'path': '$_petId/first.png',
                'signedURL': '/object/sign/pet-photos/first.png?token=first',
              },
            ]);
          default:
            fail('Unexpected request to $path');
        }
      });

      final profile = await repository.findPet(_petId);
      expect(profile?.pet.name, 'Moka');
      expect(profile?.pet.isFavorite, isTrue);
      expect(profile?.shelterName, 'Approved shelter');
      expect(profile?.shelterIdentityVerified, isTrue);
      expect(profile?.gallery.map((photo) => photo.url.pathSegments.last), [
        'first.png',
        'last.png',
      ]);
      expect(calls, [
        '/rest/v1/rpc/adoption_request_readiness',
        '/rest/v1/available_pets',
        '/rest/v1/rpc/list_approved_shelters',
        '/rest/v1/pet_photos',
        '/storage/v1/object/sign/pet-photos',
      ]);
    },
  );

  test('maps a detail with no visible favorite row to false', () async {
    final repository = _repository(
      (request) async => switch (request.url.path) {
        '/rest/v1/rpc/adoption_request_readiness' => _json(_noAdoption),
        '/rest/v1/available_pets' => _json([
          {..._pet, 'viewer_favorites': []},
        ]),
        '/rest/v1/rpc/list_approved_shelters' => _json({'name': 'Shelter'}),
        '/rest/v1/pet_photos' => _json([]),
        _ => fail('Unexpected request to ${request.url.path}'),
      },
    );
    expect((await repository.findPet(_petId))?.pet.isFavorite, isFalse);
  });

  test(
    'returns reserved pet details to the adopter with an active request',
    () async {
      final repository = _repository(
        (request) async => switch (request.url.path) {
          '/rest/v1/rpc/adoption_request_readiness' => _json({
            ..._noAdoption,
            'request_id': 'request-1',
            'request_status': 'in_progress',
            'identity_status': 'approved',
            'identity_submitted': true,
            'identity_verified': true,
          }),
          '/rest/v1/available_pets' => _json([]),
          '/rest/v1/pets' => _json([
            {..._pet, 'viewer_favorites': []},
          ]),
          '/rest/v1/rpc/list_approved_shelters' => _json({'name': 'Shelter'}),
          '/rest/v1/pet_photos' => _json([]),
          _ => fail('Unexpected request to ${request.url.path}'),
        },
      );
      final profile = await repository.findPet(_petId);
      expect(profile?.pet.id, _petId);
      expect(profile?.hasActiveAdoptionRequest, isTrue);
      expect(profile?.adoption?.requestId, 'request-1');
    },
  );

  test(
    'stops lookup when the pet is unavailable or the ID is invalid',
    () async {
      var calls = 0;
      final repository = _repository((request) async {
        if (request.url.path == '/rest/v1/rpc/adoption_request_readiness') {
          return _json(_noAdoption);
        }
        calls++;
        expect(request.url.path, '/rest/v1/available_pets');
        return _json([]);
      });
      expect(await repository.findPet('bad-id'), isNull);
      expect(await repository.findPet(_petId), isNull);
      expect(calls, 1);
    },
  );
}

Future<SupabasePetCatalogRepository> _signedInRepository(
  http.Response Function(http.Request) handler,
) async {
  final client = SupabaseClient(
    'https://catalog.example.test',
    'test-key',
    httpClient: MockClient((request) async {
      final response = request.url.path == '/auth/v1/token'
          ? _json({
              'access_token': 'adopter-token',
              'refresh_token': 'adopter-refresh-token',
              'token_type': 'bearer',
              'user': {'id': _accountId, 'created_at': '2026-12-01T00:00:00Z'},
            })
          : handler(request);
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
  return SupabasePetCatalogRepository(client);
}

SupabasePetCatalogRepository _repository(MockClientHandler handler) {
  final client = SupabaseClient(
    'https://catalog.example.test',
    'test-key',
    accessToken: () async => 'adopter-token',
    httpClient: MockClient((request) async {
      expect(request.headers['authorization'], 'Bearer adopter-token');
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
  return SupabasePetCatalogRepository(client);
}

http.Response _json(Object data, {int status = 200}) => http.Response(
  jsonEncode(data),
  status,
  headers: {'content-type': 'application/json'},
);
