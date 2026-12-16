import 'package:freezed_annotation/freezed_annotation.dart';

import '../domain/shelter_registration_readiness.dart';

part 'shelter_registration_readiness_response.freezed.dart';

@freezed
abstract class ShelterRegistrationReadinessResponse
    with _$ShelterRegistrationReadinessResponse {
  const ShelterRegistrationReadinessResponse._();

  const factory ShelterRegistrationReadinessResponse({
    required String? shelterId,
    required String? shelterStatus,
    required bool profileCompleted,
    required bool shelterDataCompleted,
    required bool shelterPhotosCompleted,
    required bool identityVerified,
    required bool readyForReview,
  }) = _ShelterRegistrationReadinessResponse;

  factory ShelterRegistrationReadinessResponse.fromResponse(Object? response) {
    if (response
        case {
          'shelter_id': final String? shelterId,
          'shelter_status': final String? shelterStatus,
          'profile_completed': final bool profileCompleted,
          'shelter_data_completed': final bool shelterDataCompleted,
          'shelter_photos_completed': final bool shelterPhotosCompleted,
          'identity_verified': final bool identityVerified,
          'ready_for_review': final bool readyForReview,
        }
        when (shelterId == null) == (shelterStatus == null)) {
      return ShelterRegistrationReadinessResponse(
        shelterId: shelterId,
        shelterStatus: shelterStatus,
        profileCompleted: profileCompleted,
        shelterDataCompleted: shelterDataCompleted,
        shelterPhotosCompleted: shelterPhotosCompleted,
        identityVerified: identityVerified,
        readyForReview: readyForReview,
      );
    }
    throw const FormatException('Invalid shelter registration readiness');
  }

  ShelterRegistrationReadiness toEntity() => ShelterRegistrationReadiness(
    shelterId: shelterId,
    shelterStatus: switch (shelterStatus) {
      'pending' => ShelterRegistrationStatus.pending,
      'approved' => ShelterRegistrationStatus.approved,
      'rejected' => ShelterRegistrationStatus.rejected,
      null => null,
      _ => throw const FormatException('Invalid shelter registration status'),
    },
    profileCompleted: profileCompleted,
    shelterDataCompleted: shelterDataCompleted,
    shelterPhotosCompleted: shelterPhotosCompleted,
    identityVerified: identityVerified,
    readyForReview: readyForReview,
  );
}
