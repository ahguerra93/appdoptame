import 'package:appdoptame/features/shelters/domain/pet_submission.dart';
import 'package:appdoptame/features/shelters/domain/shelter_registration.dart';
import 'package:appdoptame/features/shelters/domain/shelter_registration_readiness.dart';
import 'package:appdoptame/features/shelters/domain/shelter_registration_readiness_repository.dart';
import 'package:appdoptame/features/shelters/domain/shelter_registration_repository.dart';

class FakeShelterRegistrationRepository
    implements
        ShelterRegistrationRepository,
        ShelterRegistrationReadinessRepository {
  FakeShelterRegistrationRepository({
    this.registration,
    List<ShelterRegistrationPhoto> photos = const [],
  }) : photos = [...photos];

  ShelterRegistration? registration;
  final List<ShelterRegistrationPhoto> photos;
  final saves = <ShelterRegistrationDetails>[];
  final attachAttempts = <String>[];
  final readinessScopes = <String?>[];
  final phoneLoads = <(String, String)>[];
  Future<void> Function(PetPhoto)? beforeAttach;

  @override
  Future<ShelterRegistration?> loadRegistration(
    String accountId, {
    String? shelterId,
  }) async => registration;

  @override
  Future<String?> loadPhone(String accountId, String shelterId) async {
    phoneLoads.add((accountId, shelterId));
    final current = registration;
    return current?.id == shelterId ? current?.details.phone : null;
  }

  @override
  Future<ShelterRegistration> save(
    String accountId,
    String? shelterId,
    ShelterRegistrationDetails details,
  ) async {
    saves.add(details);
    return registration =
        (registration ??
                ShelterRegistration(
                  id: 'shelter-id',
                  status: ShelterRegistrationStatus.pending,
                  details: details,
                ))
            .copyWith(details: details);
  }

  @override
  Future<ShelterRegistration> resubmit(
    String accountId,
    String shelterId,
  ) async => registration = registration!.copyWith(
    status: ShelterRegistrationStatus.pending,
    rejectionReason: null,
  );

  @override
  Future<List<ShelterRegistrationPhoto>> listPhotos(
    String accountId,
    String shelterId,
  ) async => [...photos];

  @override
  Future<List<ShelterRegistrationPhoto>> attachPhoto(
    String accountId,
    String shelterId,
    PetPhoto photo,
  ) async {
    attachAttempts.add(photo.id);
    await beforeAttach?.call(photo);
    final position = Iterable<int>.generate(PetPhoto.maxCount).firstWhere(
      (position) => photos.every((saved) => saved.position != position),
    );
    photos.add(
      ShelterRegistrationPhoto(
        objectKey: '$shelterId/${photo.id}.jpg',
        position: position,
      ),
    );
    photos.sort((a, b) => a.position.compareTo(b.position));
    return [...photos];
  }

  @override
  Future<void> removePhoto(
    String accountId,
    String shelterId,
    String objectKey,
  ) async {
    photos.removeWhere((photo) => photo.objectKey == objectKey);
  }

  @override
  Future<ShelterRegistrationReadiness> load({
    String? shelterId,
    bool managedOnly = false,
  }) async {
    readinessScopes.add(shelterId);
    return ShelterRegistrationReadiness(
      shelterId: registration?.id,
      shelterStatus: registration?.status,
      profileCompleted: false,
      shelterDataCompleted: registration != null,
      shelterPhotosCompleted: photos.isNotEmpty,
      identityVerified: false,
      registrationComplete: false,
    );
  }
}
