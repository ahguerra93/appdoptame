import 'dart:typed_data';

import 'package:supabase_flutter/supabase_flutter.dart';

import '../domain/adoption_identity_verification.dart';
import '../domain/adoption_request_readiness.dart';

final class SupabaseAdoptionIdentityRepository
    implements AdoptionIdentityRepository {
  const SupabaseAdoptionIdentityRepository(this._client);

  static const _bucket = 'identity-documents';
  static const _provider = 'supabase';
  static const _timeout = Duration(seconds: 30);
  static const _maxBytes = 10 * 1024 * 1024;

  final SupabaseClient _client;

  @override
  Future<AdoptionIdentityAttempt> start(AdoptionIdentityScope scope) async {
    final token = _token(scope);
    final row = await _client
        .rpc(
          'start_adoption_identity',
          params: {'p_request_id': scope.requestId},
        )
        .setHeader('Authorization', token)
        .single()
        .timeout(_timeout);
    _token(scope);
    final attempt = _attempt(row, scope);
    if (attempt.status != AdoptionIdentityStatus.draft) return attempt;

    final saved = <AdoptionIdentityDocument>{};
    for (final document in AdoptionIdentityDocument.values) {
      if (await _recover(scope, attempt.id, document)) saved.add(document);
    }
    return AdoptionIdentityAttempt(
      attempt.id,
      attempt.status,
      saved: Set.unmodifiable(saved),
    );
  }

  @override
  Future<void> attach(
    AdoptionIdentityScope scope,
    String attemptId,
    AdoptionIdentityDocument document,
    Uint8List jpeg,
  ) async {
    if (jpeg.isEmpty || jpeg.length > _maxBytes) {
      throw const FormatException('Invalid identity image size');
    }
    if (await _recover(scope, attemptId, document)) return;

    final key = _key(scope, attemptId, document);
    _token(scope);
    try {
      await _client.storage
          .from(_bucket)
          .uploadBinary(
            key,
            jpeg,
            fileOptions: const FileOptions(contentType: 'image/jpeg'),
            retryAttempts: 0,
          )
          .timeout(_timeout);
    } on StorageException catch (error) {
      if (error.statusCode != '409' || !await _exists(scope, key)) rethrow;
    }
    await _register(scope, attemptId, document, key);
  }

  @override
  Future<AdoptionIdentityAttempt> submit(
    AdoptionIdentityScope scope,
    String attemptId,
  ) async {
    final row = await _client
        .rpc(
          'submit_identity_verification',
          params: {'p_verification_id': attemptId},
        )
        .setHeader('Authorization', _token(scope))
        .single()
        .timeout(_timeout);
    _token(scope);
    final attempt = _attempt(row, scope);
    if (attempt.id != attemptId) {
      throw const FormatException('Unexpected adoption identity attempt');
    }
    return attempt;
  }

  Future<bool> _recover(
    AdoptionIdentityScope scope,
    String attemptId,
    AdoptionIdentityDocument document,
  ) async {
    final metadata = await _metadata(scope, attemptId, document);
    if (metadata != null) {
      final savedKey = _savedKey(metadata, scope, attemptId);
      if (await _exists(scope, savedKey)) return true;

      await _client
          .from('identity_documents')
          .delete()
          .eq('verification_id', attemptId)
          .eq('document_type', _wireType(document))
          .eq('object_key', savedKey)
          .setHeader('Authorization', _token(scope))
          .timeout(_timeout);
    }

    final key = _key(scope, attemptId, document);
    if (!await _exists(scope, key)) return false;

    await _register(scope, attemptId, document, key);
    return true;
  }

  Future<Map<String, dynamic>?> _metadata(
    AdoptionIdentityScope scope,
    String attemptId,
    AdoptionIdentityDocument document,
  ) => _client
      .from('identity_documents')
      .select('provider,bucket,object_key')
      .eq('verification_id', attemptId)
      .eq('document_type', _wireType(document))
      .setHeader('Authorization', _token(scope))
      .maybeSingle()
      .timeout(_timeout);

  Future<void> _register(
    AdoptionIdentityScope scope,
    String attemptId,
    AdoptionIdentityDocument document,
    String key,
  ) async {
    try {
      await _client
          .from('identity_documents')
          .insert({
            'verification_id': attemptId,
            'document_type': _wireType(document),
            'provider': _provider,
            'bucket': _bucket,
            'object_key': key,
          })
          .setHeader('Authorization', _token(scope))
          .retry(enabled: false)
          .timeout(_timeout);
    } on PostgrestException catch (error) {
      if (error.code != '23505') rethrow;
      final existing = await _metadata(scope, attemptId, document);
      if (existing == null ||
          !await _exists(scope, _savedKey(existing, scope, attemptId))) {
        rethrow;
      }
    }
    _token(scope);
  }

  Future<bool> _exists(AdoptionIdentityScope scope, String key) async {
    _token(scope);
    final exists = await _client.storage
        .from(_bucket)
        .exists(key)
        .timeout(_timeout);
    _token(scope);
    return exists;
  }

  String _token(AdoptionIdentityScope scope) {
    final session = _client.auth.currentSession;
    if (session == null || session.user.id != scope.accountId) {
      throw const AuthException('Adopter session changed');
    }
    return 'Bearer ${session.accessToken}';
  }

  static AdoptionIdentityAttempt _attempt(
    Map<String, dynamic> row,
    AdoptionIdentityScope scope,
  ) {
    final id = row['id'];
    if (row['profile_id'] != scope.accountId ||
        row['adoption_request_id'] != scope.requestId ||
        id is! String ||
        id.isEmpty) {
      throw const FormatException('Unexpected adoption identity scope');
    }

    return AdoptionIdentityAttempt(id, switch (row['status']) {
      'draft' => AdoptionIdentityStatus.draft,
      'pending' => AdoptionIdentityStatus.pending,
      'approved' => AdoptionIdentityStatus.approved,
      'rejected' => AdoptionIdentityStatus.rejected,
      _ => throw const FormatException('Unknown adoption identity status'),
    }, rejectionReason: row['rejection_reason'] as String?);
  }

  static String _savedKey(
    Map<String, dynamic> metadata,
    AdoptionIdentityScope scope,
    String attemptId,
  ) {
    final key = metadata['object_key'];
    if (metadata['provider'] == _provider &&
        metadata['bucket'] == _bucket &&
        key is String) {
      final parts = key.split('/');
      if (parts.length == 3 &&
          parts[0] == scope.accountId &&
          parts[1] == attemptId &&
          parts[2].isNotEmpty) {
        return key;
      }
    }
    throw const FormatException('Unexpected adoption identity document');
  }

  static String _key(
    AdoptionIdentityScope scope,
    String attemptId,
    AdoptionIdentityDocument document,
  ) => '${scope.accountId}/$attemptId/${_wireType(document)}.jpg';

  static String _wireType(AdoptionIdentityDocument document) =>
      switch (document) {
        AdoptionIdentityDocument.photoWithId => 'photo_with_id',
        AdoptionIdentityDocument.officialId => 'official_id',
      };
}
