import 'package:freezed_annotation/freezed_annotation.dart';

import '../../../common/domain/adoption_status.dart';

part 'shelter_adoption.freezed.dart';

enum ShelterAdoptionFilter { active, inProgress }

enum ShelterAdoptionDecision { approve, reject, complete }

@Freezed(toStringOverride: false)
abstract class ShelterAdoption with _$ShelterAdoption {
  const factory ShelterAdoption({
    required String id,
    required String petName,
    Uri? coverPhotoUrl,
    DateTime? coverPhotoExpiresAt,
    required AdoptionStatus status,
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
