import 'package:appdoptame/features/shelters/domain/pet_submission.dart';
import 'package:appdoptame/features/shelters/domain/shelter_identity_verification.dart';

class FakeShelterIdentityRepository implements ShelterIdentityRepository {
  FakeShelterIdentityRepository({
    this.status = ShelterIdentityStatus.draft,
    Set<ShelterIdentityDocument> documents = const {},
  }) : documents = {...documents};

  final starts = <String>[];
  final attachments = <(ShelterIdentityDocument, String)>[];
  final submissions = <(String, String)>[];
  final Set<ShelterIdentityDocument> documents;
  ShelterIdentityStatus status;
  Future<void> Function(ShelterIdentityDocument)? beforeAttach;
  Future<void> Function()? beforeSubmit;

  @override
  Future<ShelterIdentityVerification> start(
    String accountId,
    String shelterId,
  ) async {
    starts.add(shelterId);
    return ShelterIdentityVerification(
      'attempt-id',
      status,
      documents: Set.unmodifiable(documents),
    );
  }

  @override
  Future<void> attach(
    String accountId,
    String verificationId,
    ShelterIdentityDocument document,
    PetPhoto photo,
  ) async {
    attachments.add((document, photo.id));
    await beforeAttach?.call(document);
    documents.add(document);
  }

  @override
  Future<ShelterIdentityStatus> submit(
    String accountId,
    String shelterId,
    String verificationId,
  ) async {
    submissions.add((shelterId, verificationId));
    await beforeSubmit?.call();
    return status = ShelterIdentityStatus.pending;
  }
}
