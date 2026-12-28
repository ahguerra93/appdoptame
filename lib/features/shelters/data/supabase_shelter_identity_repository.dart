import 'package:supabase_flutter/supabase_flutter.dart';

import '../domain/pet_submission.dart';
import '../domain/shelter_identity_verification.dart';

final class SupabaseShelterIdentityRepository
    implements ShelterIdentityRepository {
  const SupabaseShelterIdentityRepository(this._client);

  static const _bucket = 'identity-documents';
  static const _provider = 'supabase';

  final SupabaseClient _client;

  void _checkAccount(String accountId) {
    if (_client.auth.currentUser?.id != accountId) {
      throw const AuthException('The shelter session changed');
    }
  }

  @override
  Future<ShelterIdentityVerification> start(
    String accountId,
    String shelterId,
  ) async {
    _checkAccount(accountId);
    final row = await _client
        .rpc('start_shelter_identity', params: {'p_shelter_id': shelterId})
        .single();
    _checkAccount(accountId);
    final status = _status(row, accountId, shelterId);
    final verificationId = row['id'] as String;
    if (status != ShelterIdentityStatus.draft) {
      return ShelterIdentityVerification(verificationId, status);
    }

    final rows = await _client
        .from('identity_documents')
        .select('document_type,provider,bucket,object_key')
        .eq('verification_id', verificationId);
    final documents = <ShelterIdentityDocument>{};
    for (final row in rows) {
      final key = _objectKey(row, accountId, verificationId);
      if (key != null && await _exists(accountId, key)) {
        documents.add(_documentType(row['document_type']));
      }
    }
    _checkAccount(accountId);
    return ShelterIdentityVerification(
      verificationId,
      status,
      documents: Set.unmodifiable(documents),
    );
  }

  @override
  Future<void> attach(
    String accountId,
    String verificationId,
    ShelterIdentityDocument document,
    PetPhoto photo,
  ) async {
    if (photo.jpeg.isEmpty ||
        photo.jpeg.length > PetPhoto.maxBytes ||
        !RegExp(r'^[a-zA-Z0-9_-]+$').hasMatch(photo.id)) {
      throw const FormatException('Invalid identity photo');
    }

    final existing = await _findDocument(accountId, verificationId, document);
    if (existing != null) {
      final savedKey = _objectKey(existing, accountId, verificationId);
      if (savedKey != null && await _exists(accountId, savedKey)) return;
      _checkAccount(accountId);
      await _client
          .from('identity_documents')
          .delete()
          .eq('verification_id', verificationId)
          .eq('document_type', _wireType(document))
          .eq('object_key', existing['object_key'] as String);
    }

    final key = '$accountId/$verificationId/${photo.id}.jpg';
    if (!await _exists(accountId, key)) {
      _checkAccount(accountId);
      await _client.storage
          .from(_bucket)
          .uploadBinary(
            key,
            photo.jpeg,
            fileOptions: const FileOptions(contentType: 'image/jpeg'),
            retryAttempts: 0,
          );
    }

    _checkAccount(accountId);
    try {
      await _client
          .from('identity_documents')
          .insert({
            'verification_id': verificationId,
            'document_type': _wireType(document),
            'provider': _provider,
            'bucket': _bucket,
            'object_key': key,
          })
          .retry(enabled: false);
    } on PostgrestException catch (error) {
      if (error.code != '23505') rethrow;
      final registered = await _findDocument(
        accountId,
        verificationId,
        document,
      );
      final registeredKey = registered == null
          ? null
          : _objectKey(registered, accountId, verificationId);
      if (registeredKey == null || !await _exists(accountId, registeredKey)) {
        rethrow;
      }
      if (registeredKey != key) {
        _checkAccount(accountId);
        await _client.storage.from(_bucket).remove([key]);
      }
    }
    _checkAccount(accountId);
  }

  @override
  Future<ShelterIdentityStatus> submit(
    String accountId,
    String shelterId,
    String verificationId,
  ) async {
    _checkAccount(accountId);
    final row = await _client
        .rpc(
          'submit_identity_verification',
          params: {'p_verification_id': verificationId},
        )
        .single();
    _checkAccount(accountId);
    if (row['id'] != verificationId) {
      throw const FormatException('Unexpected shelter identity attempt');
    }
    return _status(row, accountId, shelterId);
  }

  Future<Map<String, dynamic>?> _findDocument(
    String accountId,
    String verificationId,
    ShelterIdentityDocument document,
  ) {
    _checkAccount(accountId);
    return _client
        .from('identity_documents')
        .select('provider,bucket,object_key')
        .eq('verification_id', verificationId)
        .eq('document_type', _wireType(document))
        .maybeSingle();
  }

  Future<bool> _exists(String accountId, String key) {
    _checkAccount(accountId);
    return _client.storage.from(_bucket).exists(key);
  }

  static String? _objectKey(
    Map<String, dynamic> row,
    String accountId,
    String verificationId,
  ) {
    final key = row['object_key'];
    if (row['provider'] != _provider ||
        row['bucket'] != _bucket ||
        key is! String) {
      return null;
    }
    final parts = key.split('/');
    return parts.length == 3 &&
            parts[0] == accountId &&
            parts[1] == verificationId &&
            parts[2].isNotEmpty
        ? key
        : null;
  }

  static ShelterIdentityStatus _status(
    Map<String, dynamic> row,
    String accountId,
    String shelterId,
  ) {
    if (row['profile_id'] != accountId || row['shelter_id'] != shelterId) {
      throw const FormatException('Unexpected shelter identity scope');
    }
    return switch (row['status']) {
      'draft' => ShelterIdentityStatus.draft,
      'pending' => ShelterIdentityStatus.pending,
      'approved' => ShelterIdentityStatus.approved,
      'rejected' => ShelterIdentityStatus.rejected,
      _ => throw const FormatException('Unknown shelter identity status'),
    };
  }

  static ShelterIdentityDocument _documentType(Object? value) =>
      switch (value) {
        'photo_with_id' => ShelterIdentityDocument.photoWithId,
        'official_id' => ShelterIdentityDocument.officialId,
        _ => throw const FormatException('Unknown shelter identity document'),
      };

  static String _wireType(ShelterIdentityDocument document) =>
      switch (document) {
        ShelterIdentityDocument.photoWithId => 'photo_with_id',
        ShelterIdentityDocument.officialId => 'official_id',
      };
}
