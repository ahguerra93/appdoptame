import 'package:freezed_annotation/freezed_annotation.dart';

import '../../shelters/data/list_shelters_function.dart';
import '../../shelters/domain/load_shelter_cover.dart';
import '../domain/admin_shelter_request.dart';

part 'admin_shelter_row.freezed.dart';

@freezed
abstract class AdminShelterRow with _$AdminShelterRow {
  const AdminShelterRow._();

  const factory AdminShelterRow({
    required String id,
    required String name,
    required String city,
    required AdminShelterStatus status,
    @Default(false) bool identityVerified,
    RepresentativeVerificationStatus? identityStatus,
    ShelterCover? cover,
  }) = _AdminShelterRow;

  factory AdminShelterRow.fromResponse(Map<String, dynamic> row) {
    if (row case {
      'id': final String id,
      'name': final String name,
      'city': final String city,
      'status': final String status,
    }) {
      return AdminShelterRow(
        id: id,
        name: name,
        city: city,
        status: AdminShelterStatusWire.parse(status),
        identityVerified: row['identity_verified'] == true,
        identityStatus: switch (row['shelter_identity_review_status']) {
          final String status => RepresentativeVerificationStatusWire.parse(
            status,
          ),
          _ => null,
        },
        cover: shelterCoverFromResponse(row['photos']),
      );
    }
    throw const FormatException('Invalid shelter request');
  }

  AdminShelterRequest toEntity() => AdminShelterRequest(
    id: id,
    name: name,
    city: city,
    status: status,
    identityVerified: identityVerified,
    identityStatus: identityStatus,
    cover: cover,
  );
}

@Freezed(toStringOverride: false)
abstract class AdminShelterDetailRow with _$AdminShelterDetailRow {
  const AdminShelterDetailRow._();

  const factory AdminShelterDetailRow({
    required AdminShelterRow shelter,
    required String? contactEmail,
    required String phone,
    required String address,
    String? postalCode,
    DateTime? reviewedAt,
    String? rejectionReason,
  }) = _AdminShelterDetailRow;

  factory AdminShelterDetailRow.fromResponse(Map<String, dynamic> row) {
    if (row case {
      'contact_email': final String? contactEmail,
      'phone': final String phone,
      'address': final String address,
      'postal_code': final String? postalCode,
      'reviewed_at': final String? reviewedAt,
      'rejection_reason': final String? rejectionReason,
    }) {
      return AdminShelterDetailRow(
        shelter: AdminShelterRow.fromResponse(row),
        contactEmail: contactEmail,
        phone: phone,
        address: address,
        postalCode: postalCode,
        reviewedAt: reviewedAt == null ? null : DateTime.parse(reviewedAt),
        rejectionReason: rejectionReason,
      );
    }
    throw const FormatException('Invalid shelter request details');
  }

  AdminShelterDetails toEntity(RepresentativeVerification? verification) =>
      AdminShelterDetails(
        request: shelter.toEntity(),
        contactEmail: contactEmail,
        phone: phone,
        address: address,
        postalCode: postalCode,
        reviewedAt: reviewedAt,
        rejectionReason: rejectionReason,
        verification: verification,
      );
}

extension AdminShelterStatusWire on AdminShelterStatus {
  String get wireName => switch (this) {
    AdminShelterStatus.pending => 'pending',
    AdminShelterStatus.approved => 'approved',
    AdminShelterStatus.rejected => 'rejected',
  };

  static AdminShelterStatus parse(String name) =>
      AdminShelterStatus.values.firstWhere(
        (status) => status.wireName == name,
        orElse: () => throw const FormatException('Unknown shelter status'),
      );
}

extension RepresentativeVerificationStatusWire
    on RepresentativeVerificationStatus {
  String get wireName => switch (this) {
    RepresentativeVerificationStatus.pending => 'pending',
    RepresentativeVerificationStatus.approved => 'approved',
    RepresentativeVerificationStatus.rejected => 'rejected',
  };

  static RepresentativeVerificationStatus parse(String name) =>
      RepresentativeVerificationStatus.values.firstWhere(
        (status) => status.wireName == name,
        orElse: () =>
            throw const FormatException('Unknown verification status'),
      );
}
