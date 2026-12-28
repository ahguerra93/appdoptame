import 'dart:convert';

import 'package:appdoptame/features/shelters/data/supabase_adopter_identity_review_repository.dart';
import 'package:appdoptame/features/shelters/domain/adopter_identity_review.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

void main() {
  test('loads only pending request documents and sends scoped decisions', () async {
    final calls = <http.Request>[];
    final client = SupabaseClient(
      'https://test.example',
      'key',
      httpClient: MockClient((request) async {
        calls.add(request);
        Object body;
        switch (request.url.path) {
          case '/auth/v1/token':
            body = {
              'access_token': 'token',
              'refresh_token': 'refresh',
              'token_type': 'bearer',
              'user': {'id': 'staff', 'created_at': '2026-01-01T00:00:00Z'},
            };
          case '/rest/v1/identity_verifications':
            expect(
              request.url.queryParameters['adoption_request_id'],
              'eq.request',
            );
            expect(request.url.queryParameters['status'], 'eq.pending');
            body = {'id': 'attempt'};
          case '/rest/v1/identity_documents':
            expect(
              request.url.queryParameters['verification_id'],
              'eq.attempt',
            );
            body = [
              {
                'document_type': 'photo_with_id',
                'object_key': 'applicant/attempt/photo.jpg',
              },
              {
                'document_type': 'official_id',
                'object_key': 'applicant/other/id.jpg',
              },
            ];
          case '/storage/v1/object/sign/identity-documents/applicant/attempt/photo.jpg':
            body = {'signedURL': '/object/sign/file?token=secret'};
          case '/rest/v1/rpc/review_adoption_identity':
            expect(jsonDecode(request.body), {
              'p_request_id': 'request',
              'p_verification_id': 'attempt',
              'p_approved': false,
              'p_rejection_reason': 'Foto borrosa',
            });
            body = {};
          default:
            fail('Unexpected request: ${request.url.path}');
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
    await client.auth.signInWithPassword(
      email: 'test@example.com',
      password: 'password',
    );
    final repository = SupabaseAdopterIdentityReviewRepository(
      client,
      fetch: (_) async => http.Response.bytes([1, 2], 200),
    );
    final review = await repository.load('staff', 'request');
    expect(review!.attemptId, 'attempt');
    expect(review.images.keys, [AdopterIdentityDocument.photoWithId]);
    await expectLater(
      repository.decide(
        'staff',
        'request',
        'attempt',
        approved: false,
        reason: '  ',
      ),
      throwsArgumentError,
    );
    await repository.decide(
      'staff',
      'request',
      'attempt',
      approved: false,
      reason: ' Foto borrosa ',
    );
    expect(
      calls.where((r) => r.url.path.contains('/rpc/review_adoption_identity')),
      hasLength(1),
    );
    await expectLater(
      repository.load('another', 'request'),
      throwsA(isA<AdopterIdentityConflict>()),
    );
  });
}
