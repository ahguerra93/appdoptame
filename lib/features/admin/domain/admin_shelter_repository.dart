import 'admin_identity_review.dart';
import 'admin_shelter_request.dart';

abstract interface class AdminShelterRepository {
  Future<List<AdminShelterRequest>> load(AdminShelterRequestPeriod period);

  Future<AdminShelterDetails?> find(String shelterId);

  Future<List<AdminShelterPhoto>> loadPhotos(String shelterId);

  Future<AdminIdentityReview?> loadIdentityReview(String shelterId);

  Future<void> approveIdentity(String verificationId);

  Future<void> rejectIdentity(String verificationId, String reason);
}

final class AdminShelterReviewConflict implements Exception {
  const AdminShelterReviewConflict();
}
