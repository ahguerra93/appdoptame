import 'dart:convert';

import 'package:appdoptame/features/pets/domain/pet_attributes.dart';
import 'package:appdoptame/features/shelters/data/supabase_shelter_inventory_repository.dart';
import 'package:appdoptame/features/shelters/domain/shelter_inventory.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

const _shelterId = '27b65f9d-c6ba-405c-8835-27702b9caa94';
const _coverUrl = 'https://storage.example.test/cover.png?token=example';

void main() {
  test('loads all pages for one shelter in server order', () async {
    final requestedPages = <int>[];
    var shelterLookups = 0;
    final repository = _repository((request) async {
      if (request.url.path == '/rest/v1/shelters') {
        shelterLookups++;
        expect(request.method, 'GET');
        expect(request.url.queryParameters, {
          'select': 'id,name,identity_verified',
          'representative_id': 'eq.rep-a',
          'can_operate': 'eq.true',
          'limit': '1',
          'order': 'created_at.asc.nullslast,id.asc.nullslast',
        });
        return _shelter();
      }

      expect(request.url.path, '/functions/v1/list-pets');
      expect(request.method, 'POST');
      expect(request.headers['authorization'], 'Bearer representative-token');
      final body = jsonDecode(request.body) as Map<String, dynamic>;
      final page = requestedPages.length;
      expect(body, {
        'scope': 'shelter',
        'shelter_id': _shelterId,
        'listing_status': ['listed', 'draft'],
        'page': page,
        'page_size': 50,
      });
      requestedPages.add(page);

      if (page == 0) {
        return _page(
          page,
          hasMore: true,
          pets: [
            _pet('02', name: 'Bimba'),
            for (var i = 1; i < 50; i++) _pet('pet-$i', name: 'Luna'),
          ],
        );
      }

      return _page(
        page,
        pets: [
          _pet(
            '01',
            name: 'Bimba',
            status: 'draft',
            photos: [
              {'url': _coverUrl, 'expires_at': '2099-01-01T00:00:00Z'},
            ],
          ),
          _pet('coco', name: 'Coco'),
        ],
      );
    });

    final result = (await repository.load('rep-a'))!;
    expect(shelterLookups, 1);
    expect(requestedPages, [0, 1]);
    expect(result.shelterName, 'QA Shelter');
    expect(result.pets, hasLength(52));
    expect(result.pets.map((pet) => pet.id), [
      '02',
      for (var i = 1; i < 50; i++) 'pet-$i',
      '01',
      'coco',
    ]);
    final draft = result.pets[50];
    expect(draft.ageGroup, ShelterPetAgeGroup.adult);
    expect(draft.status, ShelterPetListingStatus.draft);
    expect(result.pets.first.status, ShelterPetListingStatus.listed);
    expect(
      draft.coverPhoto,
      ShelterPetCoverPhoto(
        url: Uri.parse(_coverUrl),
        expiresAt: DateTime.utc(2099),
      ),
    );
  });

  test('maps profile attributes returned by shelter inventory', () async {
    final repository = _repository((request) async {
      if (request.url.path == '/rest/v1/shelters') return _shelter();
      return _page(
        0,
        pets: [
          {
            ..._pet('detail'),
            'description': ' Le encantan los paseos. ',
            'sex': 'female',
            'size': 'medium',
            'housing': 'both',
            'energy': 'low',
            'temperament': ['calm', 'unknown'],
            'good_with_people': true,
            'good_with_children': null,
            'good_with_other_pets': false,
            'sterilized': true,
            'vaccinations_up_to_date': false,
            'dewormed': true,
          },
        ],
      );
    });

    final result = (await repository.load('rep-a'))!;
    final pet = result.pets.single;
    expect(pet.description, 'Le encantan los paseos.');
    expect(pet.sex, PetSex.female);
    expect(pet.size, PetSize.medium);
    expect(pet.housing, PetHousing.both);
    expect(pet.energy, PetEnergy.low);
    expect(pet.temperament, [PetTemperament.calm]);
    expect(pet.goodWithPeople, isTrue);
    expect(pet.goodWithChildren, isNull);
    expect(pet.goodWithOtherPets, isFalse);
    expect(pet.sterilized, isTrue);
    expect(pet.vaccinationsUpToDate, isFalse);
    expect(pet.dewormed, isTrue);
  });

  test(
    'discards earlier pages when the function denies shelter access',
    () async {
      final requestedPages = <int>[];
      final repository = _repository((request) async {
        if (request.url.path == '/rest/v1/shelters') return _shelter();
        final body = jsonDecode(request.body) as Map<String, dynamic>;
        final page = body['page'] as int;
        requestedPages.add(page);
        if (page == 0) {
          return _page(
            page,
            hasMore: true,
            pets: List.generate(50, (i) => _pet('pet-$i')),
          );
        }
        return _jsonResponse({'error': 'shelter_access_denied'}, status: 403);
      });

      expect(await repository.load('rep-a'), isNull);
      expect(requestedPages, [0, 1]);
    },
  );

  test(
    'distinguishes an empty approved shelter from no approved shelter',
    () async {
      var invocations = 0;
      final repository = _repository((request) async {
        if (request.url.path == '/rest/v1/shelters') {
          return switch (request.url.queryParameters['representative_id']) {
            'eq.rep-a' => _shelter(),
            'eq.adopter' => _jsonResponse([]),
            _ => throw StateError('Unexpected representative filter'),
          };
        }
        invocations++;
        return _page(0);
      });

      final empty = (await repository.load('rep-a'))!;
      expect(empty.shelterName, 'QA Shelter');
      expect(empty.pets, isEmpty);
      expect(await repository.load('adopter'), isNull);
      expect(invocations, 1);
    },
  );

  test('keeps pets with missing, unsigned or invalid covers', () async {
    final repository = _repository((request) async {
      if (request.url.path == '/rest/v1/shelters') return _shelter();
      return _page(
        0,
        pets: [
          _pet('missing'),
          _pet('empty', photos: []),
          _pet(
            'unsigned',
            photos: [
              {'url': null, 'expires_at': null},
            ],
          ),
          _pet(
            'invalid-url',
            photos: [
              {'url': '/cover.png', 'expires_at': '2099-01-01T00:00:00Z'},
            ],
          ),
          _pet(
            'invalid-expiry',
            photos: [
              {'url': _coverUrl, 'expires_at': 'invalid'},
            ],
          ),
        ],
      );
    });

    final result = (await repository.load('rep-a'))!;
    expect(result.pets, hasLength(5));
    expect(result.pets.map((pet) => pet.coverPhoto), everyElement(isNull));
  });

  test('rejects a page number that differs from the request', () async {
    final repository = _repository((request) async {
      if (request.url.path == '/rest/v1/shelters') return _shelter();
      return _page(1);
    });
    await expectLater(repository.load('rep-a'), throwsFormatException);
  });

  test('rejects an unsupported listing status', () async {
    final repository = _repository((request) async {
      if (request.url.path == '/rest/v1/shelters') return _shelter();
      return _page(0, pets: [_pet('pet', status: 'adopted')]);
    });
    await expectLater(repository.load('rep-a'), throwsFormatException);
  });

  test('propagates other function failures for retry', () async {
    for (final (status, error) in [
      (401, 'unauthorized'),
      (403, 'different_error'),
      (502, 'photo_urls_unavailable'),
    ]) {
      final repository = _repository((request) async {
        if (request.url.path == '/rest/v1/shelters') return _shelter();
        return _jsonResponse({'error': error}, status: status);
      });

      await expectLater(
        repository.load('rep-a'),
        throwsA(
          isA<FunctionException>().having(
            (exception) => exception.status,
            'status',
            status,
          ),
        ),
      );
    }
  });
}

SupabaseShelterInventoryRepository _repository(MockClientHandler handler) {
  final client = SupabaseClient(
    'https://shelter-inventory.example.test',
    'test-key',
    accessToken: () async => 'representative-token',
    httpClient: MockClient((request) async {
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
  return SupabaseShelterInventoryRepository(client);
}

Map<String, Object> _pet(
  String id, {
  String name = 'QA Pet',
  String status = 'listed',
  List<Map<String, Object?>>? photos,
}) => {
  'id': id,
  'name': name,
  'age_group': 'adult',
  'listing_status': status,
  'photos': ?photos,
};

http.Response _shelter() => _jsonResponse([
  {'id': _shelterId, 'name': 'QA Shelter'},
]);

http.Response _page(
  int page, {
  bool hasMore = false,
  List<Object> pets = const [],
}) => _jsonResponse({
  'pets': pets,
  'page': page,
  'page_size': 50,
  'has_more': hasMore,
});

http.Response _jsonResponse(Object data, {int status = 200}) => http.Response(
  jsonEncode(data),
  status,
  headers: {'content-type': 'application/json'},
);
