import 'package:freezed_annotation/freezed_annotation.dart';

import '../../../common/domain/adoption_status.dart';

part 'adoption_request_readiness.freezed.dart';

enum AdoptionIdentityStatus { draft, pending, approved, rejected }

@freezed
abstract class AdoptionRequestReadiness with _$AdoptionRequestReadiness {
  const factory AdoptionRequestReadiness({
    required bool profileCompleted,
    required bool identitySubmitted,
    required bool identityVerified,
    String? requestId,
    AdoptionStatus? requestStatus,
    AdoptionIdentityStatus? identityStatus,
    String? identityRejectionReason,
    String? rejectionReason,
  }) = _AdoptionRequestReadiness;
}
