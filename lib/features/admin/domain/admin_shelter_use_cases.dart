import 'admin_shelter_repository.dart';
import 'admin_shelter_request.dart';

final class LoadAdminShelterRequests {
  const LoadAdminShelterRequests(this._repository);

  final AdminShelterRepository _repository;

  Future<List<AdminShelterRequest>> call(AdminShelterRequestPeriod period) =>
      _repository.load(period);
}

final class FindAdminShelterRequest {
  const FindAdminShelterRequest(this._repository);

  final AdminShelterRepository _repository;

  Future<AdminShelterDetails?> call(String shelterId) =>
      _repository.find(shelterId);
}

final class ApproveAdminShelterRequest {
  const ApproveAdminShelterRequest(this._repository);

  final AdminShelterRepository _repository;

  Future<void> call(String shelterId) => _repository.approve(shelterId);
}
