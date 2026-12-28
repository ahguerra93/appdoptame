import 'dart:typed_data';

import 'package:http/http.dart' as http;
import 'package:supabase_flutter/supabase_flutter.dart';

import '../domain/adopter_identity_review.dart';

final class SupabaseAdopterIdentityReviewRepository
    implements AdopterIdentityReviewRepository {
  const SupabaseAdopterIdentityReviewRepository(
    this.client, {
    this.fetch = http.get,
  });
  final SupabaseClient client;
  final Future<http.Response> Function(Uri) fetch;
  static const bucket = 'identity-documents';

  void _check(String accountId) {
    if (client.auth.currentUser?.id != accountId) {
      throw const AdopterIdentityConflict();
    }
  }

  @override
  Future<AdopterIdentityReview?> load(
    String accountId,
    String requestId,
  ) async {
    _check(accountId);
    final attempt = await client
        .from('identity_verifications')
        .select('id')
        .eq('adoption_request_id', requestId)
        .eq('status', 'pending')
        .maybeSingle()
        .timeout(const Duration(seconds: 15));
    _check(accountId);
    if (attempt == null) return null;
    final id = attempt['id'] as String;
    final rows = await client
        .from('identity_documents')
        .select('document_type,object_key')
        .eq('verification_id', id)
        .eq('provider', 'supabase')
        .eq('bucket', bucket)
        .timeout(const Duration(seconds: 15));
    _check(accountId);
    final images = <AdopterIdentityDocument, Uint8List>{};
    for (final row in rows) {
      final type = switch (row['document_type']) {
        'photo_with_id' => AdopterIdentityDocument.photoWithId,
        'official_id' => AdopterIdentityDocument.officialId,
        _ => null,
      };
      final key = row['object_key'];
      if (type == null ||
          key is! String ||
          key.split('/').elementAtOrNull(1) != id) {
        continue;
      }
      try {
        final url = await client.storage
            .from(bucket)
            .createSignedUrl(key, 60)
            .timeout(const Duration(seconds: 15));
        _check(accountId);
        final response = await fetch(Uri.parse(url))
            .timeout(const Duration(seconds: 15));
        _check(accountId);
        if (response.statusCode == 200 && response.bodyBytes.isNotEmpty) {
          images[type] = response.bodyBytes;
        }
      } on AdopterIdentityConflict {
        rethrow;
      } on Exception {
        continue;
      }
    }
    _check(accountId);
    return AdopterIdentityReview(id, images);
  }

  @override
  Future<void> decide(
    String accountId,
    String requestId,
    String attemptId, {
    required bool approved,
    String? reason,
  }) async {
    _check(accountId);
    final trimmed = reason?.trim();
    if (!approved && (trimmed == null || trimmed.isEmpty)) {
      throw ArgumentError('A correction reason is required');
    }
    try {
      await client.rpc(
        'review_adoption_identity',
        params: {
          'p_request_id': requestId,
          'p_verification_id': attemptId,
          'p_approved': approved,
          if (!approved) 'p_rejection_reason': trimmed,
        },
      );
      _check(accountId);
    } on PostgrestException catch (error) {
      if (error.code == '22023' || error.code == '42501') {
        throw const AdopterIdentityConflict();
      }
      rethrow;
    }
  }
}
