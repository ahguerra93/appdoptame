import 'adopter_adoption_repository.dart';

final class SubmitAdoptionRequest {
  const SubmitAdoptionRequest(this._repository);

  final AdopterAdoptionRepository _repository;

  Future<String> call({
    required String accountId,
    required String petId,
    required bool homeVisitConsented,
  }) => _repository.submit(
    accountId: accountId,
    petId: petId,
    homeVisitConsented: homeVisitConsented,
  );
}
