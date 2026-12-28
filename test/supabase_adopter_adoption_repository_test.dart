import 'dart:convert';

import 'package:appdoptame/common/domain/adoption_status.dart';
import 'package:appdoptame/features/pets/data/adopter_adoption_row.dart';
import 'package:appdoptame/features/pets/data/supabase_adopter_adoption_repository.dart';
import 'package:appdoptame/features/pets/domain/adoption_request_readiness.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

const _accountId = 'cc320ef2-eaaf-49cd-8498-f109c08802e2';
const _dogId = '91f35a5a-4082-4cdb-8024-4e9aa7de31de';

void main() {
  test(
    'ensures a scoped request per pet and rejects a missing request',
    () async {
      final lookedUpPets = <String>[];
      final requests = {_dogId: 'first-request', 'other-pet': 'second-request'};
      final client = await _signedInClient((request) {
        expect(request.method, 'POST');
        expect(request.url.path, '/rest/v1/rpc/ensure_adoption_request');
        expect(request.headers['authorization'], 'Bearer adopter-token');
        final params = jsonDecode(request.body) as Map;
        expect(params.keys, ['p_pet_id']);
        final petId = params['p_pet_id'] as String;
        lookedUpPets.add(petId);
        return {
          'request_id': requests[petId],
          'request_status': switch (petId) {
            _dogId => 'awaiting_verification',
            'other-pet' => 'completed',
            _ => null,
          },
          'profile_completed': false,
          'identity_submitted': false,
          'identity_verified': false,
          'identity_status': null,
          'identity_rejection_reason': null,
        };
      });
      final repository = SupabaseAdopterAdoptionRepository(client);

      final first = await repository.ensure(
        accountId: _accountId,
        petId: _dogId,
      );
      expect(first.requestId, 'first-request');
      expect(first.requestStatus, AdoptionStatus.awaitingVerification);
      expect(first.profileCompleted, isFalse);
      final second = await repository.ensure(
        accountId: _accountId,
        petId: 'other-pet',
      );
      expect(second.requestId, 'second-request');
      expect(second.requestStatus, AdoptionStatus.completed);
      expect(
        await repository.ensure(accountId: _accountId, petId: _dogId),
        first,
      );
      await expectLater(
        repository.ensure(accountId: _accountId, petId: 'missing'),
        throwsFormatException,
      );
      await expectLater(
        repository.ensure(accountId: 'another-account', petId: _dogId),
        throwsA(isA<AuthException>()),
      );
      expect(lookedUpPets, [_dogId, 'other-pet', _dogId, 'missing']);
    },
  );

  test(
    'reads adoption readiness by pet or exact request for the applicant',
    () async {
      final params = <Object?>[];
      final client = await _signedInClient((request) {
        expect(request.method, 'POST');
        expect(request.url.path, '/rest/v1/rpc/adoption_request_readiness');
        expect(request.headers['authorization'], 'Bearer adopter-token');
        params.add(jsonDecode(request.body));
        final hasRequest = params.length > 1;
        return {
          'profile_completed': hasRequest,
          'identity_submitted': hasRequest,
          'identity_verified': false,
          'request_id': hasRequest ? 'request-id' : null,
          'request_status': hasRequest ? 'awaiting_verification' : null,
          'identity_status': hasRequest ? 'rejected' : null,
          'identity_rejection_reason': hasRequest
              ? 'La foto está borrosa.'
              : null,
        };
      });
      final repository = SupabaseAdopterAdoptionRepository(client);

      expect(
        await repository.loadReadiness(accountId: _accountId, petId: _dogId),
        const AdoptionRequestReadiness(
          profileCompleted: false,
          identitySubmitted: false,
          identityVerified: false,
        ),
      );
      expect(
        await repository.loadReadiness(
          accountId: _accountId,
          petId: _dogId,
          requestId: 'request-id',
        ),
        const AdoptionRequestReadiness(
          profileCompleted: true,
          identitySubmitted: true,
          identityVerified: false,
          requestId: 'request-id',
          requestStatus: AdoptionStatus.awaitingVerification,
          identityStatus: AdoptionIdentityStatus.rejected,
          identityRejectionReason: 'La foto está borrosa.',
        ),
      );
      await expectLater(
        repository.loadReadiness(accountId: 'another-account', petId: _dogId),
        throwsA(isA<AuthException>()),
      );
      expect(params, [
        {'p_pet_id': _dogId},
        {'p_pet_id': _dogId, 'p_request_id': 'request-id'},
      ]);
    },
  );

  test('loads a rejected request reason scoped to the applicant', () async {
    final client = await _signedInClient((request) {
      if (request.url.path == '/rest/v1/adoption_requests') {
        expect(request.url.queryParameters['id'], 'eq.request-id');
        expect(request.url.queryParameters['applicant_id'], 'eq.$_accountId');
        expect(request.url.queryParameters['select'], 'rejection_reason');
        return {'rejection_reason': 'Datos incompletos'};
      }
      return {
        'request_id': 'request-id',
        'request_status': 'rejected',
        'profile_completed': true,
        'identity_submitted': true,
        'identity_verified': true,
        'identity_status': 'approved',
        'identity_rejection_reason': null,
      };
    });
    final repository = SupabaseAdopterAdoptionRepository(client);
    final readiness = await repository.ensure(
      accountId: _accountId,
      petId: _dogId,
    );
    expect(readiness.rejectionReason, 'Datos incompletos');
  });

  test(
    'submits adoption consent and reads the returned application ID',
    () async {
      var attempts = 0;
      final client = await _signedInClient((request) {
        expect(request.method, 'POST');
        expect(request.url.path, '/rest/v1/rpc/submit_adoption_request');
        expect(request.headers['authorization'], 'Bearer adopter-token');
        expect(jsonDecode(request.body), {
          'p_pet_id': _dogId,
          'p_home_visit_consented': true,
        });
        final row = {
          'id': 'request-id',
          'pet_id': _dogId,
          'applicant_id': _accountId,
        };
        return switch (++attempts) {
          1 => row,
          2 => [row],
          _ => {...row, 'applicant_id': 'another-account'},
        };
      });
      final repository = SupabaseAdopterAdoptionRepository(client);
      Future<String> submit() => repository.submit(
        accountId: _accountId,
        petId: _dogId,
        homeVisitConsented: true,
      );

      expect(await submit(), 'request-id');
      expect(await submit(), 'request-id');
      await expectLater(submit(), throwsFormatException);
    },
  );

  test('loads paginated active requests and signed covers', () async {
    final pages = <int>[];
    final client = await _signedInClient((request) {
      expect(request.url.path, '/functions/v1/list-adoption-requests');
      expect(request.headers['authorization'], 'Bearer adopter-token');
      final body = jsonDecode(request.body) as Map;
      expect(body['scope'], 'adopter');
      expect(body['statuses'], [
        'awaiting_verification',
        'pending',
        'in_progress',
      ]);
      expect(body['page_size'], 20);
      pages.add(body['page'] as int);
      final row = _row('request', 'in_progress');
      row['pet'] = {
        'id': _dogId,
        'name': 'Moka',
        'cover_photo': {
          'url': 'https://example.test/photo',
          'expires_at': '2026-12-27T12:00:00Z',
        },
      };
      return {
        'requests': [row],
        'has_more': body['page'] == 0,
        'page': body['page'],
        'page_size': 20,
      };
    });
    final repository = SupabaseAdopterAdoptionRepository(client);
    final first = await repository.loadActive(accountId: _accountId, page: 0);
    expect(first.hasMore, isTrue);
    expect(first.entries.single.petName, 'Moka');
    expect(
      first.entries.single.coverPhotoUrl,
      Uri.parse('https://example.test/photo'),
    );
    expect(
      first.entries.single.coverPhotoExpiresAt,
      DateTime.utc(2026, 12, 27, 12),
    );
    expect(
      (await repository.loadActive(accountId: _accountId, page: 1)).hasMore,
      isFalse,
    );
    await expectLater(
      repository.loadActive(accountId: 'other', page: 0),
      throwsA(isA<AuthException>()),
    );
    expect(pages, [0, 1]);
  });

  test('maps terminal rows and their closure date for future history', () {
    const wireStatuses = {
      'completed': AdoptionStatus.completed,
      'rejected': AdoptionStatus.rejected,
      'cancelled': AdoptionStatus.cancelled,
      'closed_unavailable': AdoptionStatus.closedUnavailable,
    };
    for (final status in wireStatuses.entries) {
      final row = _row('request', status.key)
        ..['closed_at'] = '2026-12-01T16:30:00Z';
      final request = AdopterAdoptionRow.fromResponse(row).toEntity();
      expect(request.status, status.value);
      expect(request.closedAt, DateTime.utc(2026, 12, 1, 16, 30));
    }
  });
}

Map<String, dynamic> _row(String id, String status) => {
  'id': id,
  'pet_id': _dogId,
  'status': status,
  'created_at': '2026-10-25T13:00:00Z',
  'approved_at': null,
  'review_due_at': null,
  'closed_at': null,
  'pet': {'id': _dogId, 'name': ' Moka '},
};

Future<SupabaseClient> _signedInClient(
  Object Function(http.Request) load,
) async {
  final client = SupabaseClient(
    'https://adoption.example.test',
    'test-key',
    httpClient: MockClient((request) async {
      final data = request.url.path == '/auth/v1/token'
          ? {
              'access_token': 'adopter-token',
              'refresh_token': 'adopter-refresh-token',
              'token_type': 'bearer',
              'user': {'id': _accountId, 'created_at': '2026-01-01T00:00:00Z'},
            }
          : load(request);
      return http.Response(
        jsonEncode(data),
        200,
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
