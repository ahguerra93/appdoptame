import 'pet_creation_repository.dart';
import 'pet_submission.dart';

enum PetCreationStage { creatingDraft, attachingPhotos, publishing }

/// A single form's immutable submission and its confirmed server progress.
final class PetCreationAttempt {
  PetCreationAttempt({
    required this.representativeId,
    required this.details,
    required List<PetPhoto> photos,
  }) : photos = List.unmodifiable(photos);

  final String representativeId;
  final PetDetails details;
  final List<PetPhoto> photos;

  String? _petId;
  int _registeredPhotos = 0;
  bool _photoAttempted = false;
  bool _running = false;
  bool _draftOutcomeUnknown = false;
  bool _published = false;

  bool get hasDraft => _petId != null;

  void _confirmPhoto() {
    _registeredPhotos++;
    _photoAttempted = false;
  }
}

final class ApprovedShelterUnavailable implements Exception {
  const ApprovedShelterUnavailable();
}

final class CreatePetUseCase {
  const CreatePetUseCase(this._pets, this._storage);

  final PetCreationRepository _pets;
  final PetPhotoStorage _storage;

  Future<bool> call(
    PetCreationAttempt attempt, {
    required void Function(PetCreationStage) onStage,
    required bool Function() isCancelled,
  }) async {
    if (attempt._published) return true;
    if (attempt._running || isCancelled()) return false;
    if (attempt._draftOutcomeUnknown) throw const DraftOutcomeUnknown();
    if (attempt.photos.isEmpty ||
        attempt.photos.length > PetPhoto.maxCount ||
        attempt.photos.any(
          (photo) =>
              photo.jpeg.isEmpty || photo.jpeg.length > PetPhoto.maxBytes,
        )) {
      throw ArgumentError('Invalid submission photos');
    }

    attempt._running = true;
    try {
      if (!attempt.hasDraft) {
        onStage(PetCreationStage.creatingDraft);
        final shelterId = await _pets.findApprovedShelter(
          attempt.representativeId,
        );
        if (isCancelled()) return false;
        if (shelterId == null) throw const ApprovedShelterUnavailable();
        try {
          attempt._petId = await _pets.createDraft(shelterId, attempt.details);
        } on DraftOutcomeUnknown {
          attempt._draftOutcomeUnknown = true;
          rethrow;
        }
      }

      final petId = attempt._petId!;
      if (isCancelled()) return false;
      if (attempt._registeredPhotos < attempt.photos.length) {
        onStage(PetCreationStage.attachingPhotos);
      }
      while (attempt._registeredPhotos < attempt.photos.length) {
        final order = attempt._registeredPhotos;
        final photo = attempt.photos[order];
        final reference = _storage.referenceFor(petId, photo.id);
        final retrying = attempt._photoAttempted;
        attempt._photoAttempted = true;

        // Reconcile operations whose responses might have been lost.
        if (retrying) {
          final existing = await _pets.findPhoto(petId, order);
          if (isCancelled()) return false;
          if (existing != null) {
            if (existing != reference || !await _storage.exists(reference)) {
              throw StateError('Unexpected stored photo');
            }
            if (isCancelled()) return false;
            attempt._confirmPhoto();
            continue;
          }
        }
        final stored = retrying && await _storage.exists(reference);
        if (isCancelled()) return false;
        if (!stored) await _storage.upload(reference, photo);
        if (isCancelled()) return false;
        await _pets.registerPhoto(petId, order, reference);
        attempt._confirmPhoto();
        if (isCancelled()) return false;
      }

      onStage(PetCreationStage.publishing);
      await _pets.publish(petId);
      attempt._published = true;
      return true;
    } finally {
      attempt._running = false;
    }
  }
}
