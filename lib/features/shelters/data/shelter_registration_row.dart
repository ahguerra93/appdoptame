import 'package:freezed_annotation/freezed_annotation.dart';

import '../../../common/data/bolivian_department_wire.dart';
import '../domain/shelter_registration.dart';
import '../domain/shelter_registration_readiness.dart';

part 'shelter_registration_row.freezed.dart';

@freezed
abstract class ShelterRegistrationRow with _$ShelterRegistrationRow {
  const ShelterRegistrationRow._();

  const factory ShelterRegistrationRow({
    required String id,
    required String status,
    required String name,
    required String phone,
    String? contactEmail,
    required String address,
    required String city,
    String? department,
    String? postalCode,
    String? rejectionReason,
  }) = _ShelterRegistrationRow;

  factory ShelterRegistrationRow.fromResponse(
    Object? response,
    String accountId,
  ) {
    if (response
        case {
          'id': final String id,
          'representative_id': final String owner,
          'status': final String status,
          'name': final String name,
          'phone': final String phone,
          'contact_email': final String? email,
          'address': final String address,
          'city': final String city,
          'department': final String? department,
          'postal_code': final String? postalCode,
          'rejection_reason': final String? rejectionReason,
        }
        when owner == accountId) {
      return ShelterRegistrationRow(
        id: id,
        status: status,
        name: name,
        phone: phone,
        contactEmail: email,
        address: address,
        city: city,
        department: department,
        postalCode: postalCode,
        rejectionReason: rejectionReason,
      );
    }
    throw const FormatException('Invalid shelter registration response');
  }

  static Map<String, String?> saveParameters(
    String? id,
    ShelterRegistrationDetails details,
  ) => {
    'p_shelter_id': id,
    'p_name': details.name,
    'p_phone': details.phone,
    'p_contact_email': details.contactEmail,
    'p_address': details.address,
    'p_city': details.city,
    'p_department': bolivianDepartmentWireName(details.department),
    'p_postal_code': details.postalCode,
  };

  ShelterRegistration toEntity() => ShelterRegistration(
    id: id,
    status: switch (status) {
      'pending' => ShelterRegistrationStatus.pending,
      'approved' => ShelterRegistrationStatus.approved,
      'rejected' => ShelterRegistrationStatus.rejected,
      _ => throw const FormatException('Invalid shelter registration status'),
    },
    details: ShelterRegistrationDetails(
      name: name,
      phone: phone,
      contactEmail: contactEmail,
      address: address,
      city: city,
      department: parseBolivianDepartment(department),
      postalCode: postalCode,
    ),
    rejectionReason: rejectionReason,
  );
}
