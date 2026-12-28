import 'dart:convert';

import 'package:appdoptame/features/pets/domain/pet_attributes.dart';
import 'package:appdoptame/features/shelters/data/supabase_pet_profile_repository.dart';
import 'package:appdoptame/features/shelters/domain/pet_profile_changes.dart';
import 'package:appdoptame/features/shelters/domain/pet_submission.dart';
import 'package:appdoptame/features/shelters/domain/shelter_inventory.dart';
import 'package:appdoptame/features/shelters/domain/update_pet_profile.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

const _petId = 'bimba';
const _accountId = 'representative';
const _original = ShelterInventoryPet(
  id: _petId,
  name: 'Bimba',
  sex: PetSex.female,
  ageGroup: ShelterPetAgeGroup.adult,
  size: PetSize.medium,
  description: 'Le encantan los paseos.',
  goodWithPeople: true,
  status: ShelterPetListingStatus.listed,
);
const _details = PetDetails(
  name: 'Bimba',
  sex: PetSex.female,
  ageGroup: ShelterPetAgeGroup.adult,
  size: PetSize.medium,
  description: 'Le encantan los paseos.',
  goodWithPeople: true,
);

void main() {
  test(
    'patches only edited columns and preserves explicit null and false',
    () async {
      final update = await _useCase((request) {
        expect(request.method, 'PATCH');
        expect(request.url.path, '/rest/v1/pets');
        expect(request.url.queryParameters, {
          'id': 'eq.$_petId',
          'select': 'id',
        });
        expect(request.headers['authorization'], 'Bearer representative-token');
        expect(jsonDecode(request.body), {
          'description': null,
          'housing': 'apartment',
          'good_with_people': false,
        });
        return _json({'id': _petId});
      });

      expect(
        await update(
          _accountId,
          _petId,
          PetProfileChanges.between(
            _original,
            _details.copyWith(
              description: null,
              housing: PetHousing.apartment,
              goodWithPeople: false,
            ),
          ),
        ),
        isTrue,
      );
    },
  );

  test('an unchanged form and a stale session never issue a PATCH', () async {
    final update = await _useCase((_) => fail('Unexpected PATCH'));
    expect(
      await update(
        _accountId,
        _petId,
        PetProfileChanges.between(_original, _details),
      ),
      isTrue,
    );
    expect(await update('previous-account', _petId, _nameChange()), isFalse);
  });

  test('a zero-row update reports unavailable', () async {
    final update = await _useCase(
      (_) => _json({
        'code': 'PGRST116',
        'message': 'Cannot coerce the result to a single JSON object',
        'details': 'The result contains 0 rows',
      }, status: 406),
    );
    expect(await update(_accountId, _petId, _nameChange()), isFalse);
  });

  test('does not retry an uncertain response', () async {
    var requests = 0;
    final update = await _useCase((_) {
      requests++;
      return _json({'message': 'Bad gateway'}, status: 502);
    });
    await expectLater(
      update(_accountId, _petId, _nameChange()),
      throwsA(isA<PetProfileUpdateUnconfirmed>()),
    );
    expect(requests, 1);
  });
}

PetProfileChanges _nameChange() => PetProfileChanges.between(
  _original,
  _details.copyWith(name: 'Bimba actualizada'),
);

Future<UpdatePetProfile> _useCase(
  http.Response Function(http.Request) patch,
) async {
  final client = SupabaseClient(
    'https://supabase.example.test',
    'test-publishable-key',
    httpClient: MockClient((request) async {
      final response = request.url.path == '/auth/v1/token'
          ? _json({
              'access_token': 'representative-token',
              'refresh_token': 'representative-refresh-token',
              'token_type': 'bearer',
              'user': {'id': _accountId, 'created_at': '2026-12-01T00:00:00Z'},
            })
          : patch(request);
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
  return UpdatePetProfile(SupabasePetProfileRepository(client));
}

http.Response _json(Object value, {int status = 200}) => http.Response(
  jsonEncode(value),
  status,
  headers: {'content-type': 'application/json'},
);
