import 'dart:typed_data';

import 'package:http/http.dart' as http;
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../shelters/data/list_shelters_function.dart';
import '../admin_image_diagnostics.dart';
import '../domain/admin_identity_review.dart';
import '../domain/admin_shelter_repository.dart';
import '../domain/admin_shelter_request.dart';
import 'admin_shelter_row.dart';

final class SupabaseAdminShelterRepository implements AdminShelterRepository {
  const SupabaseAdminShelterRepository(
    this._client, {
    this._fetchImage = http.get,
  });

  static const _pageSize = 50;
  static const _shelterPhotoLifetime = Duration(minutes: 15);
  static const _identityPhotoLifetime = Duration(minutes: 1);
  static const _timeout = Duration(seconds: 15);
  static const _identityBucket = 'identity-documents';
  static const _shelterPhotoBucket = 'shelter-photos';
  static const _summaryFields = 'id,name,city,status,identity_verified';
  static const _detailFields =
      '$_summaryFields,contact_email,phone,address,'
      'postal_code,reviewed_at,rejection_reason';
  static final _shelterIdPattern = RegExp(
    r'^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$',
    caseSensitive: false,
  );

  final SupabaseClient _client;
  final Future<http.Response> Function(Uri) _fetchImage;

  @override
  Future<List<AdminShelterRequest>> load(
    AdminShelterRequestPeriod period,
  ) async {
    final requests = <String, AdminShelterRequest>{};
    final scope = switch (period) {
      AdminShelterRequestPeriod.current => ShelterListScope.current,
      AdminShelterRequestPeriod.past => ShelterListScope.past,
    };
    final function = ListSheltersFunction(_client);
    for (var page = 0; ; page++) {
      final result = await function.load(
        scope: scope,
        page: page,
        pageSize: _pageSize,
      );
      for (final row in result.shelters) {
        final request = AdminShelterRow.fromResponse(row).toEntity();
        requests.putIfAbsent(request.id, () => request);
      }
      if (!result.hasMore) return List.unmodifiable(requests.values);
    }
  }

  @override
  Future<AdminShelterDetails?> find(String shelterId) async {
    if (!_shelterIdPattern.hasMatch(shelterId)) return null;
    final row = await _client
        .from('shelters')
        .select(_detailFields)
        .eq('id', shelterId)
        .maybeSingle();
    if (row == null) return null;

    final shelter = AdminShelterDetailRow.fromResponse(row);
    final verification = await _findVerification(shelterId);
    return shelter.toEntity(verification);
  }

  Future<RepresentativeVerification?> _findVerification(
    String shelterId,
  ) async {
    final latest = await _client
        .from('identity_verifications')
        .select('id,status,submitted_at,reviewed_at,rejection_reason')
        .eq('shelter_id', shelterId)
        .inFilter('status', [
          for (final status in RepresentativeVerificationStatus.values)
            status.wireName,
        ])
        .order('submitted_at', ascending: false)
        .order('id', ascending: false)
        .limit(1)
        .maybeSingle();
    return switch (latest) {
      null => null,
      {
        'id': final String id,
        'status': final String status,
        'submitted_at': final String? submittedAt,
        'reviewed_at': final String? reviewedAt,
        'rejection_reason': final String? rejectionReason,
      } =>
        RepresentativeVerification(
          id: id,
          status: RepresentativeVerificationStatusWire.parse(status),
          submittedAt: submittedAt == null ? null : DateTime.parse(submittedAt),
          reviewedAt: reviewedAt == null ? null : DateTime.parse(reviewedAt),
          rejectionReason: rejectionReason,
        ),
      _ => throw const FormatException('Invalid representative verification'),
    };
  }

  @override
  Future<List<AdminShelterPhoto>> loadPhotos(String shelterId) async {
    final accountId = _client.auth.currentUser?.id;
    final rows = await _client
        .from('shelter_photos')
        .select('object_key')
        .eq('shelter_id', shelterId)
        .order('sort_order', ascending: true)
        .timeout(_timeout);
    final paths = [
      for (final row in rows)
        if (row case {'object_key': final String key}
            when key.startsWith('$shelterId/'))
          key,
    ];
    logAdminImageEvent(
      'shelter photo metadata rows=${rows.length} usable=${paths.length}',
    );
    if (paths.isEmpty) return const [];
    _checkAccount(accountId);
    final expiresAt = DateTime.now().add(_shelterPhotoLifetime);
    final signed = await _client.storage
        .from(_shelterPhotoBucket)
        .createSignedUrlsResult(paths, _shelterPhotoLifetime.inSeconds)
        .timeout(_timeout);
    _checkAccount(accountId);
    final urls = {
      for (final result in signed)
        if (result case SignedUrlSuccess(:final path, :final signedUrl))
          path: Uri.tryParse(signedUrl),
    };
    final signedCount = paths.where((path) => urls[path] != null).length;
    logAdminImageEvent(
      'shelter photo signing signed=$signedCount requested=${paths.length}',
    );
    return [
      for (final path in paths)
        AdminShelterPhoto(expiresAt: expiresAt, url: urls[path]),
    ];
  }

  @override
  Future<AdminIdentityReview?> loadIdentityReview(String shelterId) async {
    final accountId = _client.auth.currentUser?.id;
    final shelter = await find(shelterId).timeout(_timeout);
    logAdminImageEvent(
      'identity eligibility shelterStatus=${shelter?.request.status.name ?? 'missing'} '
      'identityStatus=${shelter?.verificationStatus?.name ?? 'missing'}',
    );
    if (shelter?.canReviewIdentity != true) return null;
    final verification = shelter!.verification!;
    _checkAccount(accountId);
    final rows = await _client
        .from('identity_documents')
        .select('document_type,object_key')
        .eq('verification_id', verification.id)
        .eq('provider', 'supabase')
        .eq('bucket', _identityBucket)
        .timeout(_timeout);
    _checkAccount(accountId);
    final documents = <RepresentativeIdentityDocument, String>{};
    for (final row in rows) {
      final type = switch (row['document_type']) {
        'photo_with_id' => RepresentativeIdentityDocument.photoWithId,
        'official_id' => RepresentativeIdentityDocument.officialId,
        _ => null,
      };
      if ((type, row['object_key'])
          case (final RepresentativeIdentityDocument document, final String key)
          when key.split('/').elementAtOrNull(1) == verification.id) {
        documents[document] = key;
      }
    }
    logAdminImageEvent(
      'identity metadata rows=${rows.length} '
      'photoWithId=${documents.containsKey(RepresentativeIdentityDocument.photoWithId)} '
      'officialId=${documents.containsKey(RepresentativeIdentityDocument.officialId)}',
    );
    final images = await Future.wait(
      documents.entries.map(
        (entry) async => (
          entry.key,
          await _loadIdentityImage(accountId, entry.key, entry.value),
        ),
      ),
    );
    _checkAccount(accountId);
    return AdminIdentityReview(verification, {
      for (final (type, image) in images) type: ?image,
    });
  }

  Future<Uint8List?> _loadIdentityImage(
    String? accountId,
    RepresentativeIdentityDocument document,
    String key,
  ) async {
    final label = 'identity document=${document.name}';
    final String url;
    try {
      url = await _client.storage
          .from(_identityBucket)
          .createSignedUrl(key, _identityPhotoLifetime.inSeconds)
          .timeout(_timeout);
    } on StorageException catch (error) {
      logAdminImageEvent(
        '$label signing failed http=${int.tryParse(error.statusCode ?? '') ?? 'unknown'}',
        error: error,
      );
      return null;
    } on Exception catch (error) {
      logAdminImageEvent('$label signing failed', error: error);
      return null;
    }

    try {
      _checkAccount(accountId);
      final response = await _fetchImage(Uri.parse(url)).timeout(_timeout);
      logAdminImageEvent(
        '$label download http=${response.statusCode} '
        'empty=${response.bodyBytes.isEmpty}',
      );
      if (response.statusCode == 200 && response.bodyBytes.isNotEmpty) {
        return response.bodyBytes;
      }
      return null;
    } on Exception catch (error) {
      logAdminImageEvent('$label download failed', error: error);
      return null;
    }
  }

  void _checkAccount(String? accountId) {
    if (accountId != _client.auth.currentUser?.id) {
      throw const AdminShelterReviewConflict();
    }
  }

  @override
  Future<void> approveIdentity(String verificationId) =>
      _review(verificationId);

  @override
  Future<void> rejectIdentity(String verificationId, String reason) =>
      _review(verificationId, rejectionReason: reason.trim());

  Future<void> _review(String verificationId, {String? rejectionReason}) async {
    try {
      await _client.rpc(
        'review_identity_verification',
        params: {
          'p_verification_id': verificationId,
          'p_approved': rejectionReason == null,
          'p_rejection_reason': ?rejectionReason,
        },
      );
    } on PostgrestException catch (error) {
      if (error.code == '22023') throw const AdminShelterReviewConflict();
      rethrow;
    }
  }
}
