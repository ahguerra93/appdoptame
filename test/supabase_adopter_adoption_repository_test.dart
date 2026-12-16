import 'dart:convert';

import 'package:appdoptame/common/domain/adoption_status.dart';
import 'package:appdoptame/features/pets/data/adopter_adoption_row.dart';
import 'package:appdoptame/features/pets/data/supabase_adopter_adoption_repository.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

const _accountId = 'cc320ef2-eaaf-49cd-8498-f109c08802e2';
const _dogId = '91f35a5a-4082-4cdb-8024-4e9aa7de31de';

void main() {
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

  test(
    'reads paged active rows with an account filter and embedded pets',
    () async {
      final offsets = <String?>[];
      final client = await _signedInClient((request) {
        expect(request.method, 'GET');
        expect(request.url.path, '/rest/v1/adoption_requests');
        expect(request.headers['authorization'], 'Bearer adopter-token');
        final query = request.url.queryParameters;
        expect(query['applicant_id'], 'eq.$_accountId');
        expect(
          query['status'],
          'in.("awaiting_verification","pending","in_progress")',
        );
        expect(query['order'], 'created_at.desc.nullslast,id.desc.nullslast');
        expect(
          query['select'],
          'id,pet_id,status,created_at,approved_at,review_due_at,closed_at,pet:pets!adoption_requests_pet_id_fkey(id,name)',
        );
        expect(query['limit'], '21');
        offsets.add(query['offset']);
        return switch (query['offset']) {
          '0' => [
            _row('trial', 'in_progress')
              ..['approved_at'] = '2026-10-27T16:15:00+00:00'
              ..['review_due_at'] = '2026-11-09T12:15:00-04:00',
            _row('pending', 'pending'),
            _row('verification', 'awaiting_verification'),
            for (var i = 3; i < 20; i++) _row('request-$i', 'pending'),
            _row('next-page', 'pending'),
          ],
          '20' => [_row('next-page', 'pending')..['pet'] = null],
          _ => fail('Unexpected offset'),
        };
      });
      final repository = SupabaseAdopterAdoptionRepository(client);

      final first = await repository.loadActive(accountId: _accountId, page: 0);
      expect(first.hasMore, isTrue);
      expect(first.entries, hasLength(20));
      expect(first.entries.take(3).map((entry) => entry.status), [
        AdoptionStatus.inProgress,
        AdoptionStatus.pending,
        AdoptionStatus.awaitingVerification,
      ]);
      final trial = first.entries.first;
      expect(trial.id, 'trial');
      expect(trial.petId, _dogId);
      expect(trial.petName, 'Moka');
      expect(trial.createdAt, DateTime.utc(2026, 10, 25, 13));
      expect(trial.approvedAt, DateTime.utc(2026, 10, 27, 16, 15));
      expect(trial.reviewDueAt, DateTime.utc(2026, 11, 9, 16, 15));
      expect(trial.closedAt, isNull);

      final second = await repository.loadActive(
        accountId: _accountId,
        page: 1,
      );
      expect(second.hasMore, isFalse);
      expect(second.entries.single.id, 'next-page');
      expect(second.entries.single.petName, isNull);
      await expectLater(
        repository.loadActive(accountId: 'another-account', page: 0),
        throwsA(isA<AuthException>()),
      );
      expect(offsets, ['0', '20']);
    },
  );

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
