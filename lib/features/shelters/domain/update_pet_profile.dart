import 'pet_profile_changes.dart';

abstract interface class PetProfileRepository {
  /// Returns false when the listing cannot be updated by this account.
  Future<bool> update(
    String representativeId,
    String petId,
    PetProfileChanges changes,
  );
}

final class PetProfileUpdateUnconfirmed implements Exception {
  const PetProfileUpdateUnconfirmed();
}

final class UpdatePetProfile {
  const UpdatePetProfile(this._repository);

  final PetProfileRepository _repository;

  Future<bool> call(
    String representativeId,
    String petId,
    PetProfileChanges changes,
  ) async =>
      changes.values.isEmpty ||
      await _repository.update(representativeId, petId, changes);
}
