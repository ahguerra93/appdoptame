import 'package:freezed_annotation/freezed_annotation.dart';

part 'shelter_adoption.freezed.dart';

enum ShelterAdoptionStatus {
  awaitingVerification,
  pending,
  inProgress,
  completed,
  rejected,
  cancelled,
  closedUnavailable,
}

enum ShelterAdoptionFilter { active, inProgress }

enum ShelterAdoptionDecision { approve, reject, complete }

@Freezed(toStringOverride: false)
abstract class ShelterAdoption with _$ShelterAdoption {
  const factory ShelterAdoption({
    required String id,
    required String petName,
    required ShelterAdoptionStatus status,
    required String applicantName,
    String? applicantPhone,
    String? applicantCity,
    DateTime? reviewDueAt,
  }) = _ShelterAdoption;
}

sealed class ShelterAdoptionLookup {
  const ShelterAdoptionLookup();
}

final class ShelterAdoptionFound extends ShelterAdoptionLookup {
  const ShelterAdoptionFound(this.adoption);

  final ShelterAdoption adoption;
}

final class ShelterAdoptionNotFound extends ShelterAdoptionLookup {
  const ShelterAdoptionNotFound();
}

final class ShelterAdoptionAccessUnavailable extends ShelterAdoptionLookup {
  const ShelterAdoptionAccessUnavailable();
}
