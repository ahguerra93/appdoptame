import 'dart:convert';

import 'package:appdoptame/features/shelters/data/supabase_shelter_registration_readiness_repository.dart';
import 'package:appdoptame/features/shelters/domain/load_shelter_registration_readiness.dart';
import 'package:appdoptame/features/shelters/domain/shelter_registration_readiness.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

void main() {
  test(
    'loads readiness for an account with a profile and no shelter',
    () async {
      final load = _load({
        'shelter_id': null,
        'shelter_status': null,
        'profile_completed': true,
        'shelter_data_completed': false,
        'shelter_photos_completed': false,
        'identity_verified': false,
        'ready_for_review': false,
      });

      expect(
        await load(),
        const ShelterRegistrationReadiness(
          shelterId: null,
          shelterStatus: null,
          profileCompleted: true,
          shelterDataCompleted: false,
          shelterPhotosCompleted: false,
          identityVerified: false,
          readyForReview: false,
        ),
      );
    },
  );

  for (final (wireStatus, status, ready) in [
    ('pending', ShelterRegistrationStatus.pending, true),
    ('approved', ShelterRegistrationStatus.approved, false),
    ('rejected', ShelterRegistrationStatus.rejected, false),
  ]) {
    test('decodes a $wireStatus shelter registration', () async {
      final load = _load({
        ..._pendingResponse,
        'shelter_status': wireStatus,
        'ready_for_review': ready,
      });

      expect(
        await load(),
        ShelterRegistrationReadiness(
          shelterId: 'shelter-id',
          shelterStatus: status,
          profileCompleted: true,
          shelterDataCompleted: true,
          shelterPhotosCompleted: true,
          identityVerified: true,
          readyForReview: ready,
        ),
      );
    });
  }

  test('refreshes readiness for the bound shelter', () async {
    final load = _load(_pendingResponse, shelterId: 'shelter-id');
    expect(
      (await load(shelterId: 'shelter-id')).shelterPhotosCompleted,
      isTrue,
    );
  });

  for (final submitted in [false, true]) {
    test(
      'checks pending identity for the resolved shelter ($submitted)',
      () async {
        final load = _load({
          ..._pendingResponse,
          'identity_verified': false,
          'ready_for_review': false,
        }, submitted: submitted);
        final readiness = await load();
        expect(readiness.identityUnderReview, submitted);
        expect(readiness.identityVerified, isFalse);
        expect(readiness.readyForReview, isFalse);
      },
    );
  }

  test('reports malformed readiness responses as format errors', () async {
    for (final invalid in [
      [_pendingResponse],
      {..._pendingResponse}..remove('shelter_id'),
      {..._pendingResponse, 'shelter_status': 'unknown'},
      {..._pendingResponse, 'identity_verified': 'true'},
    ]) {
      await expectLater(_load(invalid)(), throwsFormatException);
    }
  });
}

const _pendingResponse = {
  'shelter_id': 'shelter-id',
  'shelter_status': 'pending',
  'profile_completed': true,
  'shelter_data_completed': true,
  'shelter_photos_completed': true,
  'identity_verified': true,
  'ready_for_review': true,
};

LoadShelterRegistrationReadiness _load(
  Object response, {
  String? shelterId,
  bool? submitted,
}) {
  final client = SupabaseClient(
    'https://project.example.test',
    'publishable-key',
    accessToken: () async => 'representative-token',
    httpClient: MockClient((request) async {
      expect(request.headers['authorization'], 'Bearer representative-token');
      final Object body;
      if (request.url.path == '/rest/v1/identity_verifications') {
        expect(submitted, isNotNull);
        expect(request.method, 'GET');
        expect(request.url.queryParameters, {
          'select': 'id',
          'shelter_id': 'eq.shelter-id',
          'status': 'eq.pending',
          'limit': '1',
        });
        body = [
          if (submitted == true) {'id': 'attempt-id'},
        ];
      } else {
        expect(request.method, 'POST');
        expect(request.url.path, '/rest/v1/rpc/shelter_registration_readiness');
        expect(jsonDecode(request.body), {'p_shelter_id': ?shelterId});
        body = response;
      }
      return http.Response(
        jsonEncode(body),
        200,
        headers: {'content-type': 'application/json'},
        request: request,
      );
    }),
  );
  addTearDown(client.dispose);
  return LoadShelterRegistrationReadiness(
    SupabaseShelterRegistrationReadinessRepository(client),
  );
}
