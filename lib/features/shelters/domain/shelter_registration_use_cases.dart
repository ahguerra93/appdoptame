import 'pet_submission.dart';
import 'shelter_registration.dart';
import 'shelter_registration_readiness.dart';
import 'shelter_registration_repository.dart';

final class LoadShelterRegistration {
  const LoadShelterRegistration(this._repository);

  final ShelterRegistrationRepository _repository;

  Future<
    ({ShelterRegistration? registration, List<ShelterRegistrationPhoto> photos})
  >
  call(String accountId, {String? shelterId}) async {
    final registration = await _repository.loadRegistration(
      accountId,
      shelterId: shelterId,
    );
    final photos = registration == null
        ? <ShelterRegistrationPhoto>[]
        : await _repository.listPhotos(accountId, registration.id);
    return (registration: registration, photos: photos);
  }
}

final class LoadShelterRegistrationPhone {
  const LoadShelterRegistrationPhone(this._repository);

  final ShelterRegistrationRepository _repository;

  Future<String?> call(String accountId, String shelterId) =>
      _repository.loadPhone(accountId, shelterId);
}

final class SaveShelterRegistration {
  const SaveShelterRegistration(this._repository);

  final ShelterRegistrationRepository _repository;

  Future<ShelterRegistration> call(
    String accountId,
    ShelterRegistration? registration,
    ShelterRegistrationDetails details,
  ) async {
    final saved = await _repository.save(accountId, registration?.id, details);
    if (registration?.status == ShelterRegistrationStatus.rejected &&
        saved.status == ShelterRegistrationStatus.rejected) {
      return _repository.resubmit(accountId, saved.id);
    }
    return saved;
  }
}

final class ManageShelterRegistrationPhotos {
  const ManageShelterRegistrationPhotos(this._repository);

  final ShelterRegistrationRepository _repository;

  Future<List<ShelterRegistrationPhoto>> list(
    String accountId,
    String shelterId,
  ) => _repository.listPhotos(accountId, shelterId);

  Future<List<ShelterRegistrationPhoto>> attach(
    String accountId,
    String shelterId,
    PetPhoto photo,
  ) => _repository.attachPhoto(accountId, shelterId, photo);

  Future<List<ShelterRegistrationPhoto>> remove(
    String accountId,
    String shelterId,
    String objectKey,
  ) async {
    await _repository.removePhoto(accountId, shelterId, objectKey);
    return _repository.listPhotos(accountId, shelterId);
  }
}
