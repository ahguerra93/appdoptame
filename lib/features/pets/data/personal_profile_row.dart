import 'package:freezed_annotation/freezed_annotation.dart';

import '../../../common/data/bolivian_department_wire.dart';
import '../domain/personal_profile.dart';

part 'personal_profile_row.freezed.dart';

@freezed
abstract class PersonalProfileRow with _$PersonalProfileRow {
  const PersonalProfileRow._();

  const factory PersonalProfileRow({
    String? firstName,
    String? firstSurname,
    String? secondSurname,
    String? phone,
    String? birthDate,
    String? address,
    String? city,
    String? department,
  }) = _PersonalProfileRow;

  static const fields =
      'id,first_name,first_surname,second_surname,'
      'phone,birth_date,address,city,department';

  factory PersonalProfileRow.fromResponse(
    Map<String, dynamic> row,
    String accountId,
  ) {
    if (row
        case {
          'id': final String id,
          'first_name': final String? firstName,
          'first_surname': final String? firstSurname,
          'second_surname': final String? secondSurname,
          'phone': final String? phone,
          'birth_date': final String? birthDate,
          'address': final String? address,
          'city': final String? city,
          'department': final String? department,
        }
        when id == accountId) {
      return PersonalProfileRow(
        firstName: firstName,
        firstSurname: firstSurname,
        secondSurname: secondSurname,
        phone: phone,
        birthDate: birthDate,
        address: address,
        city: city,
        department: department,
      );
    }
    throw const FormatException('Invalid profile response');
  }

  factory PersonalProfileRow.fromEntity(PersonalProfile profile) =>
      PersonalProfileRow(
        firstName: profile.firstName,
        firstSurname: profile.firstSurname,
        secondSurname: profile.secondSurname,
        phone: profile.phone,
        birthDate: switch (profile.birthDate) {
          final date? => DateTime.utc(
            date.year,
            date.month,
            date.day,
          ).toIso8601String().split('T').first,
          null => null,
        },
        address: profile.address,
        city: profile.city,
        department: bolivianDepartmentWireName(profile.department),
      );

  PersonalProfile toEntity() => PersonalProfile(
    firstName: firstName,
    firstSurname: firstSurname,
    secondSurname: secondSurname,
    phone: phone,
    birthDate: switch (birthDate) {
      final date? => DateTime.parse('${date}T00:00:00Z'),
      null => null,
    },
    address: address,
    city: city,
    department: parseBolivianDepartment(department),
  );

  Map<String, String?> toUpdate({bool includeLocation = true}) => {
    'first_name': firstName,
    'first_surname': firstSurname,
    'second_surname': secondSurname,
    'phone': phone,
    'birth_date': birthDate,
    if (includeLocation) ...{
      'address': address,
      'city': city,
      'department': department,
    },
  };
}
