import 'package:freezed_annotation/freezed_annotation.dart';

import '../../shelters/domain/load_shelter_cover.dart';

part 'admin_shelter_request.freezed.dart';

enum AdminShelterRequestPeriod { current, past }

enum AdminShelterStatus { pending, approved, rejected }

enum RepresentativeVerificationStatus { pending, approved, rejected }

@Freezed(toStringOverride: false)
abstract class RepresentativeVerification with _$RepresentativeVerification {
  const factory RepresentativeVerification({
    required String id,
    required RepresentativeVerificationStatus status,
    DateTime? submittedAt,
    DateTime? reviewedAt,
    String? rejectionReason,
  }) = _RepresentativeVerification;
}

final class AdminShelterPhoto {
  const AdminShelterPhoto({required this.expiresAt, this.url});

  final DateTime expiresAt;
  final Uri? url;
}

@freezed
abstract class AdminShelterRequest with _$AdminShelterRequest {
  const factory AdminShelterRequest({
    required String id,
    required String name,
    required String city,
    required AdminShelterStatus status,
    @Default(false) bool identityVerified,
    RepresentativeVerificationStatus? identityStatus,
    ShelterCover? cover,
  }) = _AdminShelterRequest;
}

@Freezed(toStringOverride: false)
abstract class AdminShelterDetails with _$AdminShelterDetails {
  const AdminShelterDetails._();

  const factory AdminShelterDetails({
    required AdminShelterRequest request,
    required String? contactEmail,
    required String phone,
    required String address,
    String? postalCode,
    DateTime? reviewedAt,
    String? rejectionReason,
    RepresentativeVerification? verification,
  }) = _AdminShelterDetails;

  RepresentativeVerificationStatus? get verificationStatus =>
      verification?.status;

  bool get canReviewIdentity =>
      request.status != AdminShelterStatus.rejected &&
      verificationStatus == RepresentativeVerificationStatus.pending;
}
