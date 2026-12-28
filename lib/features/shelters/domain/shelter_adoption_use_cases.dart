import 'shelter_adoption.dart';
import 'shelter_adoption_repository.dart';

final class LoadShelterAdoptions {
  const LoadShelterAdoptions(this._repository);

  final ShelterAdoptionRepository _repository;

  Future<List<ShelterAdoption>?> call(
    String representativeId,
    ShelterAdoptionFilter filter,
  ) => _repository.load(representativeId, filter);
}

final class FindShelterAdoption {
  const FindShelterAdoption(this._repository);

  final ShelterAdoptionRepository _repository;

  Future<ShelterAdoptionLookup> call(
    String representativeId,
    String requestId,
  ) => _repository.find(representativeId, requestId);
}

final class DecideShelterAdoption {
  const DecideShelterAdoption(this._repository);

  final ShelterAdoptionRepository _repository;

  Future<void> call(
    String requestId,
    ShelterAdoptionDecision decision, {
    String? reason,
    bool identityRelated = false,
  }) => _repository.decide(
    requestId,
    decision,
    reason: reason,
    identityRelated: identityRelated,
  );
}
