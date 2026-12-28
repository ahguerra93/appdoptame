import 'package:freezed_annotation/freezed_annotation.dart';

import '../../../common/data/adoption_status_wire.dart';
import '../../../common/domain/adoption_status.dart';
import '../domain/adopter_adoption_request.dart';

part 'adopter_adoption_row.freezed.dart';

@freezed
abstract class AdopterAdoptionRow with _$AdopterAdoptionRow {
  const AdopterAdoptionRow._();

  const factory AdopterAdoptionRow({
    required String id,
    required String petId,
    required AdoptionStatus status,
    required DateTime createdAt,
    String? petName,
    DateTime? approvedAt,
    DateTime? reviewDueAt,
    DateTime? closedAt,
  }) = _AdopterAdoptionRow;

  factory AdopterAdoptionRow.fromResponse(Map<String, dynamic> row) {
    if (row
        case {
          'id': final String id,
          'pet_id': final String petId,
          'status': final String status,
          'created_at': final String createdAt,
          'approved_at': final String? approvedAt,
          'review_due_at': final String? reviewDueAt,
          'closed_at': final String? closedAt,
          'pet': final Object? pet,
        }
        when id.isNotEmpty && petId.isNotEmpty) {
      final petName = switch (pet) {
        null => null,
        {'id': final String id, 'name': final String name} when id == petId =>
          name.trim(),
        _ => throw const FormatException('Invalid pet on adoption request'),
      };
      return AdopterAdoptionRow(
        id: id,
        petId: petId,
        status: AdoptionStatusWire.parse(status),
        createdAt: DateTime.parse(createdAt).toUtc(),
        petName: petName,
        approvedAt: _parseDate(approvedAt),
        reviewDueAt: _parseDate(reviewDueAt),
        closedAt: _parseDate(closedAt),
      );
    }
    throw const FormatException('Invalid adopter adoption request');
  }

  static DateTime? _parseDate(String? value) =>
      value == null ? null : DateTime.parse(value).toUtc();

  AdopterAdoptionRequest toEntity({
    Uri? coverPhotoUrl,
    DateTime? coverPhotoExpiresAt,
  }) => AdopterAdoptionRequest(
    coverPhotoUrl: coverPhotoUrl,
    coverPhotoExpiresAt: coverPhotoExpiresAt,
    id: id,
    petId: petId,
    status: status,
    createdAt: createdAt,
    petName: petName,
    approvedAt: approvedAt,
    reviewDueAt: reviewDueAt,
    closedAt: closedAt,
  );
}
