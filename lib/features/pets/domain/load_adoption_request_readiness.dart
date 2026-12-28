import 'adopter_adoption_repository.dart';
import 'adoption_request_readiness.dart';

final class LoadAdoptionRequestReadiness {
  const LoadAdoptionRequestReadiness(this._repository);

  final AdopterAdoptionRepository _repository;

  Future<AdoptionRequestReadiness> call({
    required String accountId,
    required String petId,
    String? requestId,
  }) => _repository.loadReadiness(
    accountId: accountId,
    petId: petId,
    requestId: requestId,
  );
}
