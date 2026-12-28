import 'package:supabase_flutter/supabase_flutter.dart';

import '../domain/pet_submission.dart';
import '../domain/shelter_registration.dart';
import '../domain/shelter_registration_repository.dart';
import 'shelter_registration_row.dart';
import 'supabase_shelter_registration_readiness_repository.dart';

final class SupabaseShelterRegistrationRepository
    implements ShelterRegistrationRepository {
  const SupabaseShelterRegistrationRepository(this._client);

  static const _bucket = 'shelter-photos';

  final SupabaseClient _client;

  void _checkAccount(String accountId) {
    if (_client.auth.currentUser?.id != accountId) {
      throw const AuthException('The shelter session changed');
    }
  }

  @override
  Future<ShelterRegistration?> loadRegistration(
    String accountId, {
    String? shelterId,
  }) async {
    _checkAccount(accountId);
    final id =
        shelterId ??
        (await SupabaseShelterRegistrationReadinessRepository(
          _client,
        ).load()).shelterId;
    _checkAccount(accountId);
    if (id == null) return null;
    final row = await _client
        .from('shelters')
        .select()
        .eq('id', id)
        .eq('representative_id', accountId)
        .maybeSingle();
    _checkAccount(accountId);
    return row == null
        ? null
        : ShelterRegistrationRow.fromResponse(row, accountId).toEntity();
  }

  @override
  Future<String?> loadPhone(String accountId, String shelterId) async {
    _checkAccount(accountId);
    final row = await _client
        .from('shelters')
        .select('phone')
        .eq('id', shelterId)
        .eq('representative_id', accountId)
        .maybeSingle()
        .timeout(const Duration(seconds: 15));
    _checkAccount(accountId);
    return switch (row) {
      null => null,
      {'phone': final String phone} => phone,
      _ => throw const FormatException('Invalid shelter phone'),
    };
  }

  @override
  Future<ShelterRegistration> save(
    String accountId,
    String? shelterId,
    ShelterRegistrationDetails details,
  ) async {
    _checkAccount(accountId);
    final response = await _client
        .rpc<Object?>(
          'save_shelter_registration',
          params: ShelterRegistrationRow.saveParameters(shelterId, details),
        )
        .single()
        .retry(enabled: false);
    return ShelterRegistrationRow.fromResponse(response, accountId).toEntity();
  }

  @override
  Future<ShelterRegistration> resubmit(
    String accountId,
    String shelterId,
  ) async {
    _checkAccount(accountId);
    final response = await _client
        .rpc<Object?>('resubmit_shelter', params: {'p_shelter_id': shelterId})
        .single();
    return ShelterRegistrationRow.fromResponse(response, accountId).toEntity();
  }

  Future<List<ShelterRegistrationPhoto>> _listMetadata(
    String accountId,
    String shelterId,
  ) async {
    _checkAccount(accountId);
    final rows = await _client
        .from('shelter_photos')
        .select('object_key,sort_order')
        .eq('shelter_id', shelterId)
        .order('sort_order', ascending: true);
    return [
      for (final row in rows)
        ShelterRegistrationPhoto(
          objectKey: row['object_key'] as String,
          position: row['sort_order'] as int,
        ),
    ];
  }

  @override
  Future<List<ShelterRegistrationPhoto>> listPhotos(
    String accountId,
    String shelterId,
  ) async {
    final photos = await _listMetadata(accountId, shelterId);
    return Future.wait(
      photos.map((photo) async {
        try {
          _checkAccount(accountId);
          final url = await _client.storage
              .from(_bucket)
              .createSignedUrl(photo.objectKey, 900);
          return photo.copyWith(previewUrl: Uri.parse(url));
        } on StorageException {
          return photo;
        }
      }),
    );
  }

  @override
  Future<List<ShelterRegistrationPhoto>> attachPhoto(
    String accountId,
    String shelterId,
    PetPhoto photo,
  ) async {
    final key = '$shelterId/${photo.id}.jpg';
    final storage = _client.storage.from(_bucket);
    var stored = false;
    for (var attempt = 0; attempt <= PetPhoto.maxCount; attempt++) {
      final registered = await _listMetadata(accountId, shelterId);
      final alreadyRegistered = registered.any((row) => row.objectKey == key);
      final occupied = registered.map((row) => row.position).toSet();
      if (!alreadyRegistered && occupied.length >= PetPhoto.maxCount) {
        throw const ShelterPhotoLimitReached();
      }

      _checkAccount(accountId);
      stored = stored || await storage.exists(key);
      if (!stored) {
        _checkAccount(accountId);
        await storage.uploadBinary(
          key,
          photo.jpeg,
          fileOptions: const FileOptions(
            contentType: 'image/jpeg',
            upsert: false,
          ),
        );
        stored = true;
      }
      if (alreadyRegistered) return listPhotos(accountId, shelterId);

      final position = Iterable<int>.generate(PetPhoto.maxCount)
          .firstWhere((position) => !occupied.contains(position));
      _checkAccount(accountId);
      try {
        await _client
            .from('shelter_photos')
            .insert({
              'shelter_id': shelterId,
              'provider': 'supabase',
              'bucket': _bucket,
              'object_key': key,
              'sort_order': position,
            })
            .retry(enabled: false);
      } on PostgrestException catch (error) {
        if (error.code != '23505') rethrow;
        continue;
      }
      return listPhotos(accountId, shelterId);
    }
    throw const ShelterPhotoLimitReached();
  }

  @override
  Future<void> removePhoto(
    String accountId,
    String shelterId,
    String objectKey,
  ) async {
    if (!objectKey.startsWith('$shelterId/')) {
      throw const FormatException('Invalid shelter photo scope');
    }
    _checkAccount(accountId);
    await _client
        .from('shelter_photos')
        .delete()
        .eq('shelter_id', shelterId)
        .eq('object_key', objectKey);
    _checkAccount(accountId);
    final storage = _client.storage.from(_bucket);
    final deleted = await storage.remove([objectKey]);
    _checkAccount(accountId);
    if (deleted.isEmpty && await storage.exists(objectKey)) {
      throw const StorageException('Shelter photo cleanup did not complete');
    }
  }
}
