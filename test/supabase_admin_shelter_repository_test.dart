import 'dart:convert';

import 'package:appdoptame/features/admin/data/supabase_admin_shelter_repository.dart';
import 'package:appdoptame/features/admin/domain/admin_shelter_repository.dart';
import 'package:appdoptame/features/admin/domain/admin_shelter_request.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

const _shelterId = '00000000-0000-4000-8000-000000000001';
const _representativeId = '00000000-0000-4000-8000-000000000002';
const _shelters = '/rest/v1/shelters';
const _verifications = '/rest/v1/identity_verifications';

void main() {
  for (final (period, statusFilter, sortColumn, sampleStatus) in [
    (AdminShelterRequestPeriod.current, 'eq.pending', 'created_at', 'pending'),
    (
      AdminShelterRequestPeriod.past,
      'in.("approved","rejected")',
      'reviewed_at',
      'approved',
    ),
  ]) {
    test(
      '${period.name} filters and sorts before applying pagination',
      () async {
        final offsets = <String>[];
        final repository = _repository((request) async {
          expect(request.url.path, _shelters);
          final query = request.url.queryParameters;
          expect(query['select'], 'id,name,city,status');
          expect(query['status'], statusFilter);
          expect(
            query['order'],
            '$sortColumn.desc.nullslast,id.desc.nullslast',
          );
          expect(query['limit'], '50');
          offsets.add(query['offset']!);
          return _json([
            if (query['offset'] == '0')
              for (var index = 0; index < 50; index++)
                _summary('shelter-$index', sampleStatus)
            else
              _summary(
                'last',
                period == AdminShelterRequestPeriod.past
                    ? 'rejected'
                    : sampleStatus,
              ),
          ]);
        });

        final shelters = await repository.load(period);
        expect(offsets, ['0', '50']);
        expect(shelters, hasLength(51));
        expect(shelters.first.id, 'shelter-0');
        expect(shelters.last.id, 'last');
        expect(
          shelters.last.status,
          period == AdminShelterRequestPeriod.past
              ? AdminShelterStatus.rejected
              : AdminShelterStatus.pending,
        );
      },
    );
  }

  test('reads a detail by ID and prioritizes approved verification', () async {
    final paths = <String>[];
    final repository = _repository((request) async {
      final path = request.url.path;
      paths.add(path);
      final query = request.url.queryParameters;
      if (path == _shelters) {
        expect(query['id'], 'eq.$_shelterId');
        return _json([_detail()]);
      }
      expect(path, _verifications);
      expect(query, {
        'select': 'status',
        'profile_id': 'eq.$_representativeId',
        'status': 'eq.approved',
        'limit': '1',
      });
      return _json([
        {'status': 'approved'},
      ]);
    });

    final details = (await repository.find(_shelterId))!;
    expect(paths, [_shelters, _verifications]);
    expect(details.request.status, AdminShelterStatus.rejected);
    expect(details.contactEmail, 'shelter@example.test');
    expect(details.phone, '+59177700000');
    expect(details.address, 'Calle Uno');
    expect(details.postalCode, '101');
    expect(details.reviewedAt, DateTime.utc(2026, 12, 14, 12));
    expect(details.rejectionReason, 'Dirección incompleta');
    expect(
      details.verificationStatus,
      RepresentativeVerificationStatus.approved,
    );
  });

  for (final latest in [null, RepresentativeVerificationStatus.pending]) {
    test(
      'an unapproved representative has visible verification ${latest?.name}',
      () async {
        final repository = _repository((request) async {
          if (request.url.path == _shelters) return _json([_detail()]);
          expect(request.url.path, _verifications);
          final query = request.url.queryParameters;
          if (query['status'] == 'eq.approved') return _json([]);
          expect(query['profile_id'], 'eq.$_representativeId');
          expect(query['status'], 'in.("pending","rejected")');
          expect(
            query['order'],
            'submitted_at.desc.nullslast,id.desc.nullslast',
          );
          expect(query['limit'], '1');
          return _json([
            if (latest != null) {'status': 'pending'},
          ]);
        });

        final details = (await repository.find(_shelterId))!;
        expect(details.verificationStatus, latest);
      },
    );
  }

  test('missing and malformed IDs have no representative lookup', () async {
    final paths = <String>[];
    final repository = _repository((request) async {
      paths.add(request.url.path);
      return _json([]);
    });

    expect(await repository.find('wrong-id'), isNull);
    expect(await repository.find(_shelterId), isNull);
    expect(paths, [_shelters]);
  });

  test(
    'calls review_shelter with exact approval arguments and maps conflicts',
    () async {
      var calls = 0;
      final repository = _repository((request) async {
        expect(request.method, 'POST');
        expect(request.url.path, '/rest/v1/rpc/review_shelter');
        expect(jsonDecode(request.body), {
          'p_shelter_id': _shelterId,
          'p_approved': true,
        });
        if (++calls == 1) return _json(_summary(_shelterId, 'approved'));
        return _json({
          'code': '22023',
          'message': 'Only pending shelters can be reviewed',
        }, status: 400);
      });

      await repository.approve(_shelterId);
      await expectLater(
        repository.approve(_shelterId),
        throwsA(isA<AdminShelterReviewConflict>()),
      );
    },
  );
}

SupabaseAdminShelterRepository _repository(
  Future<http.Response> Function(http.Request) handler,
) {
  final client = SupabaseClient(
    'https://example.supabase.co',
    'fake-key',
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
  return SupabaseAdminShelterRepository(client);
}

http.Response _json(Object body, {int status = 200}) => http.Response(
  jsonEncode(body),
  status,
  headers: {'content-type': 'application/json; charset=utf-8'},
);

Map<String, dynamic> _summary(String id, String status) => {
  'id': id,
  'name': 'Casa Animal',
  'city': 'La Paz',
  'status': status,
};

Map<String, dynamic> _detail() => {
  ..._summary(_shelterId, 'rejected'),
  'representative_id': _representativeId,
  'contact_email': 'shelter@example.test',
  'phone': '+59177700000',
  'address': 'Calle Uno',
  'postal_code': '101',
  'reviewed_at': '2026-12-14T12:00:00Z',
  'rejection_reason': 'Dirección incompleta',
};
