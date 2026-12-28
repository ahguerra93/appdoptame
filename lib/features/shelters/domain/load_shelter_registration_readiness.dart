import 'shelter_registration_readiness.dart';
import 'shelter_registration_readiness_repository.dart';

final class LoadShelterRegistrationReadiness {
  const LoadShelterRegistrationReadiness(this._repository);

  final ShelterRegistrationReadinessRepository _repository;

  Future<ShelterRegistrationReadiness> call({
    String? shelterId,
    bool managedOnly = false,
  }) => _repository.load(shelterId: shelterId, managedOnly: managedOnly);
}
