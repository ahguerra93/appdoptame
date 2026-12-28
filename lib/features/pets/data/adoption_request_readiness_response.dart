import 'package:freezed_annotation/freezed_annotation.dart';

import '../../../common/data/adoption_status_wire.dart';
import '../domain/adoption_request_readiness.dart';

part 'adoption_request_readiness_response.freezed.dart';

@freezed
abstract class AdoptionRequestReadinessResponse
    with _$AdoptionRequestReadinessResponse {
  const AdoptionRequestReadinessResponse._();

  const factory AdoptionRequestReadinessResponse({
    required bool profileCompleted,
    required bool identitySubmitted,
    required bool identityVerified,
    required String? requestId,
    required String? requestStatus,
    required String? identityStatus,
    required String? identityRejectionReason,
  }) = _AdoptionRequestReadinessResponse;

  factory AdoptionRequestReadinessResponse.fromResponse(Object? response) =>
      switch (response) {
        {
          'profile_completed': final bool profileCompleted,
          'identity_submitted': final bool identitySubmitted,
          'identity_verified': final bool identityVerified,
          'request_id': final String? requestId,
          'request_status': final String? requestStatus,
          'identity_status': final String? identityStatus,
          'identity_rejection_reason': final String? identityRejectionReason,
        }
            when (requestId == null) == (requestStatus == null) =>
          AdoptionRequestReadinessResponse(
            profileCompleted: profileCompleted,
            identitySubmitted: identitySubmitted,
            identityVerified: identityVerified,
            requestId: requestId,
            requestStatus: requestStatus,
            identityStatus: identityStatus,
            identityRejectionReason: identityRejectionReason,
          ),
        _ => throw const FormatException('Invalid adoption readiness response'),
      };

  AdoptionRequestReadiness toEntity() => AdoptionRequestReadiness(
    profileCompleted: profileCompleted,
    identitySubmitted: identitySubmitted,
    identityVerified: identityVerified,
    requestId: requestId,
    requestStatus: switch (requestStatus) {
      final String status => AdoptionStatusWire.parse(status),
      null => null,
    },
    identityStatus: switch (identityStatus) {
      'draft' => AdoptionIdentityStatus.draft,
      'pending' => AdoptionIdentityStatus.pending,
      'approved' => AdoptionIdentityStatus.approved,
      'rejected' => AdoptionIdentityStatus.rejected,
      null => null,
      _ => throw const FormatException('Unknown adoption identity status'),
    },
    identityRejectionReason: identityRejectionReason,
  );
}
