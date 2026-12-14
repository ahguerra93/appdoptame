import 'pet_submission.dart';

abstract interface class PetCreationRepository {
  Future<String?> findApprovedShelter(String representativeId);
  Future<String> createDraft(String shelterId, PetDetails details);
  Future<PetPhotoReference?> findPhoto(String petId, int sortOrder);
  Future<void> registerPhoto(
    String petId,
    int sortOrder,
    PetPhotoReference reference,
  );
  Future<void> publish(String petId);
}

abstract interface class PetPhotoStorage {
  PetPhotoReference referenceFor(String petId, String photoId);
  Future<bool> exists(PetPhotoReference reference);
  Future<void> upload(PetPhotoReference reference, PetPhoto photo);
}

/// The server may have written the draft even though its ID was lost.
final class DraftOutcomeUnknown implements Exception {
  const DraftOutcomeUnknown();
}
