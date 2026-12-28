import 'admin_identity_review.dart';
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

final class LoadAdminShelterPhotos {
  const LoadAdminShelterPhotos(this._repository);

  final AdminShelterRepository _repository;

  Future<List<AdminShelterPhoto>> call(String shelterId) =>
      _repository.loadPhotos(shelterId);
}

final class LoadAdminIdentityReview {
  const LoadAdminIdentityReview(this._repository);

  final AdminShelterRepository _repository;

  Future<AdminIdentityReview?> call(String shelterId) =>
      _repository.loadIdentityReview(shelterId);
}

final class ApproveAdminIdentity {
  const ApproveAdminIdentity(this._repository);

  final AdminShelterRepository _repository;

  Future<void> call(String verificationId) =>
      _repository.approveIdentity(verificationId);
}

final class RejectAdminIdentity {
  const RejectAdminIdentity(this._repository);

  final AdminShelterRepository _repository;

  Future<void> call(String verificationId, String reason) =>
      _repository.rejectIdentity(verificationId, reason);
}
