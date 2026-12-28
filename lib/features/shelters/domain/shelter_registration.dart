import 'package:freezed_annotation/freezed_annotation.dart';

import '../../../common/domain/bolivian_department.dart';
import 'shelter_registration_readiness.dart';

part 'shelter_registration.freezed.dart';

@freezed
abstract class ShelterRegistrationDetails with _$ShelterRegistrationDetails {
  const factory ShelterRegistrationDetails({
    required String name,
    required String phone,
    String? contactEmail,
    required String address,
    required String city,
    String? postalCode,
    BolivianDepartment? department,
  }) = _ShelterRegistrationDetails;
}

@freezed
abstract class ShelterRegistration with _$ShelterRegistration {
  const factory ShelterRegistration({
    required String id,
    required ShelterRegistrationStatus status,
    required ShelterRegistrationDetails details,
    @Default(false) bool identityVerified,
    String? rejectionReason,
  }) = _ShelterRegistration;
}

@freezed
abstract class ShelterRegistrationPhoto with _$ShelterRegistrationPhoto {
  const factory ShelterRegistrationPhoto({
    required String objectKey,
    required int position,
    Uri? previewUrl,
  }) = _ShelterRegistrationPhoto;
}
