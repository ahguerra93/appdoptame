import 'dart:convert';

import 'package:appdoptame/features/admin/data/supabase_admin_shelter_repository.dart';
import 'package:appdoptame/features/admin/domain/admin_identity_review.dart';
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
const _verificationId = '00000000-0000-4000-8000-000000000003';

void main() {
  for (final (period, sampleStatus) in [
    (AdminShelterRequestPeriod.current, 'pending'),
    (AdminShelterRequestPeriod.past, 'approved'),
  ]) {
    test(
      '${period.name} loads and maps covers across function pages',
      () async {
        final pages = <int>[];
        final repository = _repository((request) async {
          expect(request.url.path, '/functions/v1/list-shelters');
          expect(request.method, 'POST');
          final page = pages.length;
          expect(jsonDecode(request.body), {
            'scope': period.name,
            'page': page,
            'page_size': 50,
          });
          pages.add(page);
          return _json({
            'page': page,
            'page_size': 50,
            'has_more': page == 0,
            'shelters': [
              if (page == 0)
                for (var index = 0; index < 50; index++)
                  _summary('shelter-$index', sampleStatus)
              else
                {
                  ..._summary(
                    'last',
                    period == AdminShelterRequestPeriod.past
                        ? 'rejected'
                        : sampleStatus,
                  ),
                  'photos': [
                    {
                      'url': 'https://storage.example.test/cover.jpg',
                      'expires_at': '2099-01-01T00:00:00Z',
                    },
                  ],
                },
            ],
          });
        });

        final shelters = await repository.load(period);
        expect(pages, [0, 1]);
        expect(shelters, hasLength(51));
        expect(shelters.first.id, 'shelter-0');
        expect(shelters.first.cover, isNull);
        expect(shelters.last.id, 'last');
        expect(
          shelters.last.cover?.url,
          Uri.parse('https://storage.example.test/cover.jpg'),
        );
        expect(shelters.last.cover?.expiresAt, DateTime.utc(2099));
        expect(
          shelters.last.status,
          period == AdminShelterRequestPeriod.past
              ? AdminShelterStatus.rejected
              : AdminShelterStatus.pending,
        );
      },
    );
  }

  test('reads the latest submitted verification by shelter ID', () async {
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
        'select': 'id,status,submitted_at,reviewed_at,rejection_reason',
        'shelter_id': 'eq.$_shelterId',
        'status': 'in.("pending","approved","rejected")',
        'order': 'submitted_at.desc.nullslast,id.desc.nullslast',
        'limit': '1',
      });
      return _json([_verification('rejected', reason: 'Foto ilegible')]);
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
      RepresentativeVerificationStatus.rejected,
    );
    expect(details.verification?.rejectionReason, 'Foto ilegible');
  });

  test('decodes an omitted contact email', () async {
    final repository = _repository((request) async {
      if (request.url.path == _shelters) {
        return _json([
          {..._detail(), 'contact_email': null},
        ]);
      }
      return _json([]);
    });
    expect((await repository.find(_shelterId))!.contactEmail, isNull);
    expect((await repository.find(_shelterId))!.verification, isNull);
  });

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

  test('reads and signs only the pending attempt documents', () async {
    final signed = <String>[];
    final downloads = <String>[];
    const keyPrefix = '$_representativeId/$_verificationId';
    final repository = _repository(
      (request) async {
        final path = request.url.path;
        switch (path) {
          case _shelters:
            return _json([_detail(status: 'pending')]);
          case _verifications:
            expect(request.url.queryParameters['shelter_id'], 'eq.$_shelterId');
            return _json([_verification('pending')]);
          case '/rest/v1/identity_documents':
            expect(request.url.queryParameters, {
              'select': 'document_type,object_key',
              'verification_id': 'eq.$_verificationId',
              'provider': 'eq.supabase',
              'bucket': 'eq.identity-documents',
            });
            return _json([
              {
                'document_type': 'photo_with_id',
                'object_key': '$keyPrefix/photo.png',
              },
              {
                'document_type': 'official_id',
                'object_key': '$keyPrefix/id.png',
              },
              {'document_type': 'other', 'object_key': '$keyPrefix/other.png'},
            ]);
          default:
            expect(request.method, 'POST');
            expect(
              path,
              startsWith(
                '/storage/v1/object/sign/identity-documents/$keyPrefix/',
              ),
            );
            final file = request.url.pathSegments.last;
            signed.add(file);
            expect(jsonDecode(request.body), {'expiresIn': 60});
            return _json({
              'signedURL':
                  '/object/sign/identity-documents/$keyPrefix/$file?token=test',
            });
        }
      },
      fetchImage: (url) async {
        expect(url.queryParameters['token'], 'test');
        downloads.add(url.pathSegments.last);
        return http.Response.bytes([1, 2, 3], 200);
      },
    );

    final review = await repository.loadIdentityReview(_shelterId);
    expect(review?.verification.id, _verificationId);
    expect(
      review?.images.keys,
      unorderedEquals(RepresentativeIdentityDocument.values),
    );
    expect(signed, unorderedEquals(['photo.png', 'id.png']));
    expect(downloads, unorderedEquals(signed));
  });

  test(
    'skips document access when the registration is already reviewed',
    () async {
      final repository = _repository((request) async {
        return switch (request.url.path) {
          _shelters => _json([_detail()]),
          _verifications => _json([_verification('pending')]),
          _ => fail('Unexpected request to ${request.url.path}'),
        };
      });
      expect(await repository.loadIdentityReview(_shelterId), isNull);
    },
  );

  test('calls the identity approval RPC with the selected attempt', () async {
    final repository = _repository((request) async {
      expect(request.method, 'POST');
      expect(request.url.path, '/rest/v1/rpc/review_identity_verification');
      expect(jsonDecode(request.body), {
        'p_verification_id': _verificationId,
        'p_approved': true,
      });
      return _json(_verification('approved'));
    });
    await repository.approveIdentity(_verificationId);
  });

  test(
    'keeps shelter photo order after signing and skips signing empty galleries',
    () async {
      var empty = false;
      final repository = _repository((request) async {
        if (request.url.path == '/rest/v1/shelter_photos') {
          expect(request.url.queryParameters['shelter_id'], 'eq.$_shelterId');
          expect(
            request.url.queryParameters['order'],
            'sort_order.asc.nullslast',
          );
          return _json([
            if (!empty) ...[
              {'object_key': '$_shelterId/cover.png'},
              {'object_key': '$_shelterId/missing.png'},
              {'object_key': '$_shelterId/yard.png'},
            ],
          ]);
        }
        expect(empty, isFalse);
        expect(request.url.path, '/storage/v1/object/sign/shelter-photos');
        expect(jsonDecode(request.body), {
          'expiresIn': 900,
          'paths': [
            '$_shelterId/cover.png',
            '$_shelterId/missing.png',
            '$_shelterId/yard.png',
          ],
        });
        return _json([
          for (final name in ['yard.png', 'cover.png'])
            {
              'path': '$_shelterId/$name',
              'signedURL': '/object/sign/shelter-photos/$name?token=test',
            },
          {'path': '$_shelterId/missing.png', 'error': 'Not found'},
        ]);
      });
      expect(
        (await repository.loadPhotos(_shelterId))
            .map((photo) => photo.url?.pathSegments.last),
        ['cover.png', null, 'yard.png'],
      );
      empty = true;
      expect(await repository.loadPhotos(_shelterId), isEmpty);
    },
  );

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
  Future<http.Response> Function(http.Request) handler, {
  Future<http.Response> Function(Uri) fetchImage = http.get,
}) {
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
  return SupabaseAdminShelterRepository(client, fetchImage: fetchImage);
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

Map<String, dynamic> _detail({String status = 'rejected'}) => {
  ..._summary(_shelterId, status),
  'contact_email': 'shelter@example.test',
  'phone': '+59177700000',
  'address': 'Calle Uno',
  'postal_code': '101',
  'reviewed_at': '2026-12-14T12:00:00Z',
  'rejection_reason': 'Dirección incompleta',
};

Map<String, dynamic> _verification(String status, {String? reason}) => {
  'id': _verificationId,
  'status': status,
  'submitted_at': '2026-12-14T10:00:00Z',
  'reviewed_at': null,
  'rejection_reason': reason,
};
