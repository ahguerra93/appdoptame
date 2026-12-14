import 'package:freezed_annotation/freezed_annotation.dart';

import '../domain/shelter_adoption.dart';

part 'shelter_adoption_row.freezed.dart';

extension ShelterAdoptionStatusWire on ShelterAdoptionStatus {
  String get wireName => switch (this) {
    ShelterAdoptionStatus.awaitingVerification => 'awaiting_verification',
    ShelterAdoptionStatus.pending => 'pending',
    ShelterAdoptionStatus.inProgress => 'in_progress',
    ShelterAdoptionStatus.completed => 'completed',
    ShelterAdoptionStatus.rejected => 'rejected',
    ShelterAdoptionStatus.cancelled => 'cancelled',
    ShelterAdoptionStatus.closedUnavailable => 'closed_unavailable',
  };
}

@Freezed(toStringOverride: false)
abstract class ShelterAdoptionRow with _$ShelterAdoptionRow {
  const ShelterAdoptionRow._();

  const factory ShelterAdoptionRow({
    required String requestId,
    required String petId,
    required ShelterAdoptionStatus status,
    required String applicantName,
    String? applicantPhone,
    String? applicantCity,
    DateTime? reviewDueAt,
  }) = _ShelterAdoptionRow;

  factory ShelterAdoptionRow.fromResponse(Map<String, dynamic> row) {
    if (row case {
      'request_id': final String requestId,
      'pet_id': final String petId,
      'status': final String status,
      'review_due_at': final String? deadline,
      'applicant_first_name': final String? firstName,
      'applicant_first_surname': final String? firstSurname,
      'applicant_second_surname': final String? secondSurname,
      'applicant_phone': final String? phone,
      'applicant_city': final String? city,
    }) {
      final reviewDueAt = deadline == null ? null : DateTime.tryParse(deadline);
      if (deadline != null && reviewDueAt == null) {
        throw const FormatException('Invalid adoption review deadline');
      }
      return ShelterAdoptionRow(
        requestId: requestId,
        petId: petId,
        status: ShelterAdoptionStatus.values.firstWhere(
          (value) => value.wireName == status,
          orElse: () => throw const FormatException('Unknown adoption status'),
        ),
        applicantName: [firstName, firstSurname, secondSurname].nonNulls
            .map((part) => part.trim())
            .where((part) => part.isNotEmpty)
            .join(' '),
        applicantPhone: phone,
        applicantCity: city,
        reviewDueAt: reviewDueAt,
      );
    }
    throw const FormatException('Invalid shelter adoption request');
  }

  ShelterAdoption toEntity(String petName) => ShelterAdoption(
    id: requestId,
    petName: petName,
    status: status,
    applicantName: applicantName,
    applicantPhone: applicantPhone,
    applicantCity: applicantCity,
    reviewDueAt: reviewDueAt,
  );
}
