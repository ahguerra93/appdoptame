import 'dart:typed_data';

import 'package:appdoptame/features/admin/domain/admin_identity_review.dart';
import 'package:appdoptame/features/admin/domain/admin_shelter_repository.dart';
import 'package:appdoptame/features/admin/domain/admin_shelter_request.dart';

const pendingShelter = AdminShelterDetails(
  request: AdminShelterRequest(
    id: 'huellas',
    name: 'Refugio Huellas',
    city: 'La Paz',
    status: AdminShelterStatus.pending,
  ),
  contactEmail: 'huellas@example.test',
  phone: '+59177700000',
  address: 'Calle Huellas',
  verification: RepresentativeVerification(
    id: 'huellas-identity',
    status: RepresentativeVerificationStatus.approved,
  ),
);

final pendingIdentityShelter = pendingShelter.copyWith(
  verification: pendingShelter.verification!.copyWith(
    status: RepresentativeVerificationStatus.pending,
  ),
);

final rejectedShelter = pendingShelter.copyWith(
  request: pendingShelter.request.copyWith(
    id: 'casa-animal',
    name: 'Casa Animal',
    status: AdminShelterStatus.rejected,
  ),
  reviewedAt: DateTime(2026, 12, 14, 12),
  rejectionReason: 'Dirección incompleta',
);

final class FakeAdminShelterRepository implements AdminShelterRepository {
  FakeAdminShelterRepository({List<AdminShelterDetails>? shelters})
    : entries = {
        for (final shelter in shelters ?? [pendingIdentityShelter])
          shelter.request.id: shelter,
      };

  final Map<String, AdminShelterDetails> entries;
  final identityApprovals = <String>[];
  final identityReads = <String>[];
  final identityRejections = <(String, String)>[];
  Future<void> Function(String)? onApproveIdentity;
  Future<List<AdminShelterPhoto>> Function(String)? onLoadPhotos;
  Future<List<AdminShelterRequest>> Function(AdminShelterRequestPeriod)? onLoad;
  Map<RepresentativeIdentityDocument, Uint8List> identityImages = {};

  @override
  Future<List<AdminShelterRequest>> load(
    AdminShelterRequestPeriod period,
  ) async {
    if (onLoad case final load?) return load(period);
    return [
      for (final shelter in entries.values)
        if (period == AdminShelterRequestPeriod.current
            ? shelter.canReviewIdentity
            : shelter.verificationStatus ==
                      RepresentativeVerificationStatus.approved ||
                  shelter.verificationStatus ==
                      RepresentativeVerificationStatus.rejected)
          shelter.request.copyWith(identityStatus: shelter.verificationStatus),
    ];
  }

  @override
  Future<AdminShelterDetails?> find(String shelterId) async =>
      entries[shelterId];

  @override
  Future<List<AdminShelterPhoto>> loadPhotos(String shelterId) async {
    if (onLoadPhotos case final load?) return load(shelterId);
    return [
      AdminShelterPhoto(
        url: Uri.parse('https://example.test/shelter.jpg'),
        expiresAt: DateTime.now().add(const Duration(minutes: 15)),
      ),
    ];
  }

  @override
  Future<AdminIdentityReview?> loadIdentityReview(String shelterId) async {
    identityReads.add(shelterId);
    final shelter = entries[shelterId];
    if (shelter?.canReviewIdentity != true) return null;
    return AdminIdentityReview(shelter!.verification!, identityImages);
  }

  @override
  Future<void> approveIdentity(String verificationId) async {
    identityApprovals.add(verificationId);
    if (onApproveIdentity case final approve?) await approve(verificationId);
    final shelter = entries.values.singleWhere(
      (shelter) => shelter.verification?.id == verificationId,
    );
    entries[shelter.request.id] = shelter.copyWith(
      verification: shelter.verification!.copyWith(
        status: RepresentativeVerificationStatus.approved,
      ),
    );
  }

  @override
  Future<void> rejectIdentity(String verificationId, String reason) async {
    identityRejections.add((verificationId, reason));
    final shelter = entries.values.singleWhere(
      (shelter) => shelter.verification?.id == verificationId,
    );
    entries[shelter.request.id] = shelter.copyWith(
      verification: shelter.verification!.copyWith(
        status: RepresentativeVerificationStatus.rejected,
        rejectionReason: reason,
      ),
    );
  }
}
