import 'adopter_adoption_repository.dart';
import 'adopter_adoption_request.dart';

final class LoadActiveAdoptionRequests {
  const LoadActiveAdoptionRequests(this._repository);

  final AdopterAdoptionRepository _repository;

  Future<AdopterAdoptionPage> call({
    required String accountId,
    required int page,
  }) => _repository.loadActive(accountId: accountId, page: page);
}
