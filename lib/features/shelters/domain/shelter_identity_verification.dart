import 'pet_submission.dart';

enum ShelterIdentityDocument { photoWithId, officialId }

enum ShelterIdentityStatus { draft, pending, approved, rejected }

final class ShelterIdentityVerification {
  const ShelterIdentityVerification(
    this.id,
    this.status, {
    this.documents = const {},
  });

  final String id;
  final ShelterIdentityStatus status;
  final Set<ShelterIdentityDocument> documents;
}

abstract interface class ShelterIdentityRepository {
  Future<ShelterIdentityVerification> start(String accountId, String shelterId);

  Future<void> attach(
    String accountId,
    String verificationId,
    ShelterIdentityDocument document,
    PetPhoto photo,
  );

  Future<ShelterIdentityStatus> submit(
    String accountId,
    String shelterId,
    String verificationId,
  );
}

final class VerifyShelterIdentity {
  const VerifyShelterIdentity(this._repository);

  final ShelterIdentityRepository _repository;

  Future<ShelterIdentityVerification> start(
    String accountId,
    String shelterId,
  ) => _repository.start(accountId, shelterId);

  Future<void> attach(
    String accountId,
    String verificationId,
    ShelterIdentityDocument document,
    PetPhoto photo,
  ) => _repository.attach(accountId, verificationId, document, photo);

  Future<ShelterIdentityStatus> submit(
    String accountId,
    String shelterId,
    String verificationId,
  ) => _repository.submit(accountId, shelterId, verificationId);
}
