import 'package:freezed_annotation/freezed_annotation.dart';

import 'shelter_identity_verification.dart';

part 'shelter_registration_readiness.freezed.dart';

enum ShelterRegistrationStatus { pending, approved, rejected }

@freezed
abstract class ShelterRegistrationReadiness
    with _$ShelterRegistrationReadiness {
  const factory ShelterRegistrationReadiness({
    required String? shelterId,
    required ShelterRegistrationStatus? shelterStatus,
    required bool profileCompleted,
    required bool shelterDataCompleted,
    required bool shelterPhotosCompleted,
    required bool identityVerified,
    ShelterIdentityStatus? identityStatus,
    required bool registrationComplete,
  }) = _ShelterRegistrationReadiness;
}
