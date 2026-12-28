import 'dart:convert';

import 'package:appdoptame/features/auth/data/supabase_auth_repository.dart';
import 'package:appdoptame/features/auth/domain/auth_use_cases.dart';
import 'package:appdoptame/features/pets/data/personal_profile_row.dart';
import 'package:appdoptame/features/pets/data/supabase_personal_profile_repository.dart';
import 'package:appdoptame/features/pets/domain/bolivian_department.dart';
import 'package:appdoptame/features/pets/domain/personal_profile_use_cases.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'support/fake_personal_profile.dart';

const _accountId = 'cc320ef2-eaaf-49cd-8498-f109c08802e2';
const _fields =
    'id,first_name,first_surname,second_surname,'
    'phone,birth_date,address,city,department';
const _values = {
  'first_name': 'Ana',
  'first_surname': 'Pérez',
  'second_surname': null,
  'phone': '+59171234567',
  'birth_date': '1996-02-29',
  'address': 'Av. Central 12',
  'city': 'La Paz',
  'department': 'la_paz',
};

void main() {
  test('round-trips all department values and omits the saved postal code', () {
    const wireValues = {
      BolivianDepartment.beni: 'beni',
      BolivianDepartment.chuquisaca: 'chuquisaca',
      BolivianDepartment.cochabamba: 'cochabamba',
      BolivianDepartment.laPaz: 'la_paz',
      BolivianDepartment.oruro: 'oruro',
      BolivianDepartment.pando: 'pando',
      BolivianDepartment.potosi: 'potosi',
      BolivianDepartment.santaCruz: 'santa_cruz',
      BolivianDepartment.tarija: 'tarija',
      null: null,
    };
    expect(
      wireValues.keys.whereType<BolivianDepartment>().toSet(),
      BolivianDepartment.values.toSet(),
    );
    for (final MapEntry(:key, :value) in wireValues.entries) {
      final row = PersonalProfileRow.fromResponse({
        'id': _accountId,
        ..._values,
        'department': value,
        'postal_code': '00123',
      }, _accountId);
      expect(row.toEntity().department, key);
      final update = PersonalProfileRow.fromEntity(row.toEntity()).toUpdate();
      expect(update['department'], value);
      expect(update.containsKey('postal_code'), isFalse);
    }
  });

  test(
    'loads a missing profile again after duplicate-safe initialization',
    () async {
      final methods = <String>[];
      final client = await _signedInClient((request) {
        expect(request.url.path, '/rest/v1/profiles');
        expect(request.headers['authorization'], 'Bearer profile-token');
        methods.add(request.method);
        if (request.method == 'POST') {
          expect(request.url.queryParameters['on_conflict'], 'id');
          expect(
            request.headers['prefer'],
            contains('resolution=ignore-duplicates'),
          );
          expect(jsonDecode(request.body), {'id': _accountId});
          return null;
        }
        expect(request.url.queryParameters, {
          'select': _fields,
          'id': 'eq.$_accountId',
        });
        return [
          if (methods.length == 3) {'id': _accountId, ..._values},
        ];
      });
      final repository = SupabasePersonalProfileRepository(client);
      final load = LoadPersonalProfile(
        repository,
        EnsureProfile(SupabaseAuthRepository(client)),
      );

      expect(
        await load(_accountId),
        completedPersonalProfile.copyWith(secondSurname: null),
      );
      expect(methods, ['GET', 'POST', 'GET']);
      await expectLater(
        load('another-account'),
        throwsA(PersonalProfileFailure.unavailable),
      );
      expect(methods, hasLength(3));
    },
  );

  test(
    'shelter contact updates omit stored personal location fields',
    () async {
      final client = await _signedInClient((request) {
        expect(request.method, 'PATCH');
        expect(request.url.path, '/rest/v1/profiles');
        expect(request.url.queryParameters['id'], 'eq.$_accountId');
        final body = jsonDecode(request.body) as Map<String, dynamic>;
        expect(body, {
          'first_name': 'Lucía',
          'first_surname': 'Pérez',
          'second_surname': null,
          'phone': '+59171234567',
          'birth_date': '1996-02-29',
        });
        return [
          {'id': _accountId, ..._values, ...body},
        ];
      });
      final save = SavePersonalProfile(
        SupabasePersonalProfileRepository(client),
      );
      final draft = completedPersonalProfile.copyWith(
        firstName: 'Lucía',
        secondSurname: null,
        address: null,
        city: null,
        department: null,
      );

      final saved = await save(_accountId, draft, includeLocation: false);
      expect(saved.address, completedPersonalProfile.address);
      expect(saved.city, completedPersonalProfile.city);
      expect(saved.department, completedPersonalProfile.department);
    },
  );

  test('updates only the profile fields and requires a returned row', () async {
    var returnRow = true;
    var requests = 0;
    final client = await _signedInClient((request) {
      requests++;
      expect(request.method, 'PATCH');
      expect(request.url.path, '/rest/v1/profiles');
      expect(request.url.queryParameters, {
        'select': _fields,
        'id': 'eq.$_accountId',
      });
      expect(request.headers['prefer'], contains('return=representation'));
      expect(jsonDecode(request.body), _values);
      return [
        if (returnRow) {'id': _accountId, ..._values},
      ];
    });
    final save = SavePersonalProfile(SupabasePersonalProfileRepository(client));
    final profile = completedPersonalProfile.copyWith(secondSurname: null);

    expect(await save(_accountId, profile), profile);
    returnRow = false;
    await expectLater(
      save(_accountId, profile),
      throwsA(PersonalProfileFailure.unavailable),
    );
    await expectLater(
      save('another-account', profile),
      throwsA(PersonalProfileFailure.unavailable),
    );
    expect(requests, 2);
  });
}

Future<SupabaseClient> _signedInClient(
  Object? Function(http.Request) handle,
) async {
  final client = SupabaseClient(
    'https://profiles.example.test',
    'test-key',
    httpClient: MockClient((request) async {
      if (request.url.path == '/auth/v1/token') {
        return http.Response(
          jsonEncode({
            'access_token': 'profile-token',
            'refresh_token': 'profile-refresh-token',
            'token_type': 'bearer',
            'user': {'id': _accountId, 'created_at': '2026-01-01T00:00:00Z'},
          }),
          200,
          headers: {'content-type': 'application/json'},
          request: request,
        );
      }
      final result = handle(request);
      return http.Response(
        result == null ? '' : jsonEncode(result),
        result == null ? 201 : 200,
        headers: {'content-type': 'application/json'},
        request: request,
      );
    }),
  );
  addTearDown(client.dispose);
  await client.auth.signInWithPassword(
    email: 'qa@example.test',
    password: 'test',
  );
  return client;
}
