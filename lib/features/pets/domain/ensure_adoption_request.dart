import 'adopter_adoption_repository.dart';
import 'adoption_request_readiness.dart';

final class EnsureAdoptionRequest {
  const EnsureAdoptionRequest(this._repository);

  final AdopterAdoptionRepository _repository;

  Future<AdoptionRequestReadiness> call({
    required String accountId,
    required String petId,
  }) => _repository.ensure(accountId: accountId, petId: petId);
}
