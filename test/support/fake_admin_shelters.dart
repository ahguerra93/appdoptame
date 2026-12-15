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
  verificationStatus: RepresentativeVerificationStatus.approved,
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
  FakeAdminShelterRepository({
    List<AdminShelterDetails> shelters = const [pendingShelter],
  }) : entries = {for (final shelter in shelters) shelter.request.id: shelter};

  final Map<String, AdminShelterDetails> entries;
  final approvals = <String>[];
  Future<void> Function(String)? onApprove;
  Future<List<AdminShelterRequest>> Function(AdminShelterRequestPeriod)? onLoad;

  @override
  Future<List<AdminShelterRequest>> load(
    AdminShelterRequestPeriod period,
  ) async {
    if (onLoad case final load?) return load(period);
    return [
      for (final shelter in entries.values)
        if ((shelter.request.status == AdminShelterStatus.pending) ==
            (period == AdminShelterRequestPeriod.current))
          shelter.request,
    ];
  }

  @override
  Future<AdminShelterDetails?> find(String shelterId) async =>
      entries[shelterId];

  @override
  Future<void> approve(String shelterId) async {
    approvals.add(shelterId);
    if (onApprove case final approve?) await approve(shelterId);
    final shelter = entries[shelterId]!;
    entries[shelterId] = shelter.copyWith(
      request: shelter.request.copyWith(status: AdminShelterStatus.approved),
      reviewedAt: DateTime(2026, 12, 14, 12),
    );
  }
}
