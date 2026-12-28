import 'dart:convert';

import 'package:appdoptame/features/shelters/data/supabase_shelter_registration_readiness_repository.dart';
import 'package:appdoptame/features/shelters/domain/load_shelter_registration_readiness.dart';
import 'package:appdoptame/features/shelters/domain/shelter_registration_readiness.dart';
import 'package:appdoptame/features/shelters/domain/shelter_identity_verification.dart';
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
        'registration_complete': false,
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
          registrationComplete: false,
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
        'registration_complete': ready,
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
          registrationComplete: ready,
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

  test(
    'loads approved shelter status without reading identity records',
    () async {
      final load = _load({
        ..._pendingResponse,
        'shelter_status': 'approved',
        'identity_verified': false,
        'identity_status': 'pending',
        'registration_complete': false,
      }, managedOnly: true);

      final readiness = await load(managedOnly: true);
      expect(readiness.shelterStatus, ShelterRegistrationStatus.approved);
      expect(readiness.identityStatus, ShelterIdentityStatus.pending);
      expect(readiness.identityVerified, isFalse);
    },
  );

  test(
    'a complete registration is ready for review before identity verification',
    () async {
      final readiness = await _load({
        ..._pendingResponse,
        'identity_verified': false,
        'identity_status': null,
      })();
      expect(readiness.identityVerified, isFalse);
      expect(readiness.registrationComplete, isTrue);
    },
  );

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
  'registration_complete': true,
};

LoadShelterRegistrationReadiness _load(
  Object response, {
  String? shelterId,
  bool managedOnly = false,
}) {
  final client = SupabaseClient(
    'https://project.example.test',
    'publishable-key',
    accessToken: () async => 'representative-token',
    httpClient: MockClient((request) async {
      expect(request.headers['authorization'], 'Bearer representative-token');
      expect(request.method, 'POST');
      expect(
        request.url.path,
        managedOnly
            ? '/rest/v1/rpc/managed_shelter_registration_readiness'
            : '/rest/v1/rpc/shelter_registration_readiness',
      );
      if (!managedOnly) {
        expect(jsonDecode(request.body), {'p_shelter_id': ?shelterId});
      }
      return http.Response(
        jsonEncode(response),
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
