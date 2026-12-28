import 'package:freezed_annotation/freezed_annotation.dart';

import '../../../common/domain/adoption_status.dart';

part 'adopter_adoption_request.freezed.dart';

@freezed
abstract class AdopterAdoptionRequest with _$AdopterAdoptionRequest {
  const factory AdopterAdoptionRequest({
    required String id,
    required String petId,
    required AdoptionStatus status,
    required DateTime createdAt,
    String? petName,
    Uri? coverPhotoUrl,
    DateTime? coverPhotoExpiresAt,
    DateTime? approvedAt,
    DateTime? reviewDueAt,
    DateTime? closedAt,
  }) = _AdopterAdoptionRequest;
}

@freezed
abstract class AdopterAdoptionPage with _$AdopterAdoptionPage {
  const factory AdopterAdoptionPage({
    required List<AdopterAdoptionRequest> entries,
    required bool hasMore,
  }) = _AdopterAdoptionPage;
}
