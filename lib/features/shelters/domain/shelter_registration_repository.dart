import 'pet_submission.dart';
import 'shelter_registration.dart';

abstract interface class ShelterRegistrationRepository {
  Future<ShelterRegistration?> loadRegistration(String accountId);
  Future<ShelterRegistration> save(
    String accountId,
    String? shelterId,
    ShelterRegistrationDetails details,
  );
  Future<ShelterRegistration> resubmit(String accountId, String shelterId);
  Future<List<ShelterRegistrationPhoto>> listPhotos(
    String accountId,
    String shelterId,
  );
  Future<List<ShelterRegistrationPhoto>> attachPhoto(
    String accountId,
    String shelterId,
    PetPhoto photo,
  );
  Future<void> removePhoto(
    String accountId,
    String shelterId,
    String objectKey,
  );
}

final class ShelterPhotoLimitReached implements Exception {
  const ShelterPhotoLimitReached();
}
