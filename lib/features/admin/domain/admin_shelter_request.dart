import 'package:freezed_annotation/freezed_annotation.dart';

part 'admin_shelter_request.freezed.dart';

enum AdminShelterRequestPeriod { current, past }

enum AdminShelterStatus { pending, approved, rejected }

enum RepresentativeVerificationStatus { pending, approved, rejected }

@freezed
abstract class AdminShelterRequest with _$AdminShelterRequest {
  const factory AdminShelterRequest({
    required String id,
    required String name,
    required String city,
    required AdminShelterStatus status,
  }) = _AdminShelterRequest;
}

@Freezed(toStringOverride: false)
abstract class AdminShelterDetails with _$AdminShelterDetails {
  const factory AdminShelterDetails({
    required AdminShelterRequest request,
    required String contactEmail,
    required String phone,
    required String address,
    String? postalCode,
    DateTime? reviewedAt,
    String? rejectionReason,
    RepresentativeVerificationStatus? verificationStatus,
  }) = _AdminShelterDetails;
}
