import 'package:freezed_annotation/freezed_annotation.dart';

import 'bolivian_department.dart';

part 'personal_profile.freezed.dart';

@freezed
abstract class PersonalProfile with _$PersonalProfile {
  const factory PersonalProfile({
    String? firstName,
    String? firstSurname,
    String? secondSurname,
    String? phone,
    DateTime? birthDate,
    String? address,
    String? city,
    BolivianDepartment? department,
  }) = _PersonalProfile;
}
