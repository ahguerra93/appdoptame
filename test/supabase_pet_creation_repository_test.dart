import 'dart:convert';

import 'package:appdoptame/features/pets/domain/pet_attributes.dart';
import 'package:appdoptame/features/shelters/data/supabase_pet_creation_repository.dart';
import 'package:appdoptame/features/shelters/domain/pet_creation_repository.dart';
import 'package:appdoptame/features/shelters/domain/pet_submission.dart';
import 'package:appdoptame/features/shelters/domain/shelter_inventory.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'support/fake_pet_creation.dart';

const _details = PetDetails(
  name: 'Milo',
  ageGroup: ShelterPetAgeGroup.young,
  sex: PetSex.male,
  size: PetSize.medium,
);

void main() {
  test(
    'uses the draft, private Storage, photo, and publication contracts',
    () async {
      final paths = <String>[];
      const photoRow = {
        'provider': 'supabase',
        'bucket': 'pet-photos',
        'object_key': 'pet-id/photo-id.jpg',
      };
      final client = _client((request) async {
        final path = request.url.path;
        paths.add('${request.method} $path');
        expect(request.headers['authorization'], 'Bearer representative-token');
        switch (path) {
          case '/rest/v1/pets':
            expect(request.url.queryParameters, {'select': 'id'});
            expect(jsonDecode(request.body), {
              'shelter_id': 'shelter-id',
              'name': 'Milo',
              'description': null,
              'age_group': 'young',
              'sex': 'male',
              'size': 'medium',
            });
            return _json({'id': 'pet-id'}, status: 201);
          case '/storage/v1/object/pet-photos/pet-id/photo-id.jpg':
            if (request.method == 'HEAD') return http.Response('', 200);
            expect(request.headers['x-upsert'], 'false');
            expect(
              latin1.decode(request.bodyBytes),
              contains('content-type: image/jpeg'),
            );
            return _json({'Key': 'pet-photos/pet-id/photo-id.jpg'});
          case '/rest/v1/pet_photos':
            if (request.method == 'GET') {
              expect(request.url.queryParameters['pet_id'], 'eq.pet-id');
              expect(request.url.queryParameters['sort_order'], 'eq.0');
              return _json([photoRow]);
            }
            expect(jsonDecode(request.body), {
              ...photoRow,
              'pet_id': 'pet-id',
              'sort_order': 0,
            });
            return http.Response('', 201);
          case '/rest/v1/rpc/set_pet_publication':
            expect(jsonDecode(request.body), {
              'p_pet_id': 'pet-id',
              'p_publish': true,
            });
            return _json({'id': 'pet-id', 'listing_status': 'listed'});
          default:
            fail('Unexpected request: $path');
        }
      });
      final pets = SupabasePetCreationRepository(client);
      final storage = SupabasePetPhotoStorage(client);

      final petId = await pets.createDraft('shelter-id', _details);
      final reference = storage.referenceFor(petId, 'photo-id');
      await storage.upload(reference, testPhoto('photo-id'));
      await pets.registerPhoto(petId, 0, reference);
      expect(await storage.exists(reference), isTrue);
      expect(await pets.findPhoto(petId, 0), reference);
      await pets.publish(petId);

      expect(paths, [
        'POST /rest/v1/pets',
        'POST /storage/v1/object/pet-photos/pet-id/photo-id.jpg',
        'POST /rest/v1/pet_photos',
        'HEAD /storage/v1/object/pet-photos/pet-id/photo-id.jpg',
        'GET /rest/v1/pet_photos',
        'POST /rest/v1/rpc/set_pet_publication',
      ]);
    },
  );

  test('serializes all optional details, including false answers', () async {
    final client = _client((request) async {
      expect(request.url.path, '/rest/v1/pets');
      expect(jsonDecode(request.body), {
        'shelter_id': 'shelter-id',
        'name': 'Milo',
        'description': null,
        'age_group': 'young',
        'sex': 'male',
        'size': 'medium',
        'housing': 'both',
        'energy': 'medium',
        'sterilized': false,
        'vaccinations_up_to_date': true,
        'dewormed': false,
        'good_with_other_pets': true,
        'good_with_people': false,
      });
      return _json({'id': 'pet-id'}, status: 201);
    });
    final pets = SupabasePetCreationRepository(client);

    expect(
      await pets.createDraft(
        'shelter-id',
        _details.copyWith(
          housing: PetHousing.both,
          energy: PetEnergy.medium,
          sterilized: false,
          vaccinationsUpToDate: true,
          dewormed: false,
          goodWithOtherPets: true,
          goodWithPeople: false,
        ),
      ),
      'pet-id',
    );
  });

  test(
    'a lost draft response has an unknown outcome and sends one request',
    () async {
      var requests = 0;
      final client = _client((request) async {
        requests++;
        return _json({'message': 'Bad gateway'}, status: 502);
      });
      final pets = SupabasePetCreationRepository(client);
      await expectLater(
        pets.createDraft('shelter-id', _details),
        throwsA(isA<DraftOutcomeUnknown>()),
      );
      expect(requests, 1);
    },
  );

  test(
    'an invalid success response leaves the draft outcome unknown',
    () async {
      final client = _client((request) async => _json([], status: 201));
      final pets = SupabasePetCreationRepository(client);
      await expectLater(
        pets.createDraft('shelter-id', _details),
        throwsA(isA<DraftOutcomeUnknown>()),
      );
    },
  );

  test('a definitive RLS draft rejection can be retried by the form', () async {
    final client = _client((request) async {
      return _json({'code': '42501', 'message': 'Access denied'}, status: 403);
    });
    final pets = SupabasePetCreationRepository(client);
    await expectLater(
      pets.createDraft('shelter-id', _details),
      throwsA(isA<PostgrestException>()),
    );
  });
}

SupabaseClient _client(MockClientHandler handler) {
  final client = SupabaseClient(
    'https://supabase.example.test',
    'test-publishable-key',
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
  );
  addTearDown(client.dispose);
  return client;
}

http.Response _json(Object value, {int status = 200}) => http.Response(
  jsonEncode(value),
  status,
  headers: {'content-type': 'application/json'},
);
