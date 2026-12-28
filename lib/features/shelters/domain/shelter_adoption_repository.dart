import 'shelter_adoption.dart';

abstract interface class ShelterAdoptionRepository {
  /// A null list means the account has no approved shelter.
  Future<List<ShelterAdoption>?> load(
    String representativeId,
    ShelterAdoptionFilter filter,
  );

  Future<ShelterAdoptionLookup> find(String representativeId, String requestId);

  Future<void> decide(
    String requestId,
    ShelterAdoptionDecision decision, {
    String? reason,
    bool identityRelated = false,
  });
}

final class ShelterAdoptionConflict implements Exception {
  const ShelterAdoptionConflict();
}
