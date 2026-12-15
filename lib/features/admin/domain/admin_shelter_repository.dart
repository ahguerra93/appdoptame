import 'admin_shelter_request.dart';

abstract interface class AdminShelterRepository {
  Future<List<AdminShelterRequest>> load(AdminShelterRequestPeriod period);

  Future<AdminShelterDetails?> find(String shelterId);

  Future<void> approve(String shelterId);
}

final class AdminShelterReviewConflict implements Exception {
  const AdminShelterReviewConflict();
}
