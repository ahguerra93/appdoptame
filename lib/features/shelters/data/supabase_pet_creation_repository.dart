import 'package:supabase_flutter/supabase_flutter.dart';

import '../../pets/domain/pet_attributes.dart';
import '../domain/pet_creation_repository.dart';
import '../domain/pet_submission.dart';
import '../domain/shelter_inventory.dart';
import 'approved_shelter_lookup.dart' as lookup;

final class SupabasePetCreationRepository implements PetCreationRepository {
  const SupabasePetCreationRepository(this._client);

  final SupabaseClient _client;

  @override
  Future<String?> findApprovedShelter(String representativeId) async {
    if (_client.auth.currentUser?.id != representativeId) return null;
    final shelter = await lookup.findApprovedShelter(_client, representativeId);
    return shelter?['id'] as String?;
  }

  @override
  Future<String> createDraft(String shelterId, PetDetails details) async {
    try {
      final row = await _client
          .from('pets')
          .insert({
            'shelter_id': shelterId,
            'name': details.name,
            'description': details.description,
            'age_group': switch (details.ageGroup) {
              ShelterPetAgeGroup.puppy => 'puppy',
              ShelterPetAgeGroup.young => 'young',
              ShelterPetAgeGroup.adult => 'adult',
              ShelterPetAgeGroup.senior => 'senior',
            },
            'sex': switch (details.sex) {
              PetSex.male => 'male',
              PetSex.female => 'female',
            },
            'size': switch (details.size) {
              PetSize.small => 'small',
              PetSize.medium => 'medium',
              PetSize.large => 'large',
            },
            if (details.housing case final housing?)
              'housing': switch (housing) {
                PetHousing.house => 'house',
                PetHousing.apartment => 'apartment',
                PetHousing.both => 'both',
              },
            if (details.energy case final energy?)
              'energy': switch (energy) {
                PetEnergy.low => 'low',
                PetEnergy.medium => 'medium',
                PetEnergy.high => 'high',
              },
            'sterilized': ?details.sterilized,
            'vaccinations_up_to_date': ?details.vaccinationsUpToDate,
            'dewormed': ?details.dewormed,
            'good_with_other_pets': ?details.goodWithOtherPets,
            'good_with_people': ?details.goodWithPeople,
          })
          .select('id')
          .single()
          .retry(enabled: false);
      if (row['id'] case final String id when id.isNotEmpty) return id;
    } on PostgrestException catch (error) {
      // These SQLSTATE classes and auth responses reject the write outright.
      if (error.code case final code? when _rejectedDraftCode.hasMatch(code)) {
        rethrow;
      }
    } catch (_) {
      throw const DraftOutcomeUnknown();
    }
    throw const DraftOutcomeUnknown();
  }

  static final _rejectedDraftCode = RegExp(
    r'^(?:22|23|28|42)[A-Z0-9]{3}$|^(?:401|403|PGRST301|PGRST302|PGRST303)$',
  );

  @override
  Future<PetPhotoReference?> findPhoto(String petId, int sortOrder) async {
    final row = await _client
        .from('pet_photos')
        .select('provider,bucket,object_key')
        .eq('pet_id', petId)
        .eq('sort_order', sortOrder)
        .maybeSingle();
    if (row == null) return null;
    return PetPhotoReference(
      provider: row['provider'] as String,
      bucket: row['bucket'] as String,
      objectKey: row['object_key'] as String,
    );
  }

  @override
  Future<void> registerPhoto(
    String petId,
    int sortOrder,
    PetPhotoReference reference,
  ) async {
    await _client.from('pet_photos').insert({
      'pet_id': petId,
      'provider': reference.provider,
      'bucket': reference.bucket,
      'object_key': reference.objectKey,
      'sort_order': sortOrder,
    });
  }

  @override
  Future<void> publish(String petId) async {
    await _client.rpc(
      'set_pet_publication',
      params: {'p_pet_id': petId, 'p_publish': true},
    );
  }
}

final class SupabasePetPhotoStorage implements PetPhotoStorage {
  const SupabasePetPhotoStorage(this._client);

  final SupabaseClient _client;

  @override
  PetPhotoReference referenceFor(String petId, String photoId) =>
      PetPhotoReference(
        provider: 'supabase',
        bucket: 'pet-photos',
        objectKey: '$petId/$photoId.jpg',
      );

  @override
  Future<bool> exists(PetPhotoReference reference) =>
      _client.storage.from(reference.bucket).exists(reference.objectKey);

  @override
  Future<void> upload(PetPhotoReference reference, PetPhoto photo) async {
    await _client.storage
        .from(reference.bucket)
        .uploadBinary(
          reference.objectKey,
          photo.jpeg,
          fileOptions: const FileOptions(
            contentType: 'image/jpeg',
            upsert: false,
          ),
        );
  }
}
