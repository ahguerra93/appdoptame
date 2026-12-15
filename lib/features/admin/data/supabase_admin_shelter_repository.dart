import 'package:supabase_flutter/supabase_flutter.dart';

import '../domain/admin_shelter_repository.dart';
import '../domain/admin_shelter_request.dart';
import 'admin_shelter_row.dart';

final class SupabaseAdminShelterRepository implements AdminShelterRepository {
  const SupabaseAdminShelterRepository(this._client);

  static const _pageSize = 50;
  static const _summaryFields = 'id,name,city,status';
  static const _detailFields =
      '$_summaryFields,representative_id,contact_email,phone,address,'
      'postal_code,reviewed_at,rejection_reason';
  static final _shelterIdPattern = RegExp(
    r'^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$',
    caseSensitive: false,
  );

  final SupabaseClient _client;

  @override
  Future<List<AdminShelterRequest>> load(
    AdminShelterRequestPeriod period,
  ) async {
    final requests = <String, AdminShelterRequest>{};
    for (var offset = 0; ; offset += _pageSize) {
      final query = _client.from('shelters').select(_summaryFields);
      final (filtered, sortColumn) = switch (period) {
        AdminShelterRequestPeriod.current => (
          query.eq('status', AdminShelterStatus.pending.wireName),
          'created_at',
        ),
        AdminShelterRequestPeriod.past => (
          query.inFilter('status', [
            AdminShelterStatus.approved.wireName,
            AdminShelterStatus.rejected.wireName,
          ]),
          'reviewed_at',
        ),
      };
      final rows = await filtered
          .order(sortColumn, ascending: false)
          .order('id', ascending: false)
          .range(offset, offset + _pageSize - 1);
      for (final row in rows) {
        final request = AdminShelterRow.fromResponse(row).toEntity();
        requests.putIfAbsent(request.id, () => request);
      }
      if (rows.length < _pageSize) {
        return List.unmodifiable(requests.values);
      }
    }
  }

  @override
  Future<AdminShelterDetails?> find(String shelterId) async {
    if (!_shelterIdPattern.hasMatch(shelterId)) return null;
    final row = await _client
        .from('shelters')
        .select(_detailFields)
        .eq('id', shelterId)
        .maybeSingle();
    if (row == null) return null;

    final shelter = AdminShelterDetailRow.fromResponse(row);
    final verification = await _findVerification(shelter.representativeId);
    return shelter.toEntity(verification);
  }

  Future<RepresentativeVerificationStatus?> _findVerification(
    String representativeId,
  ) async {
    const approvedStatus = RepresentativeVerificationStatus.approved;
    final approved = await _verifications(representativeId)
        .eq('status', approvedStatus.wireName)
        .limit(1)
        .maybeSingle();
    if (approved != null) return approvedStatus;

    final latest = await _verifications(representativeId)
        .inFilter('status', [
          RepresentativeVerificationStatus.pending.wireName,
          RepresentativeVerificationStatus.rejected.wireName,
        ])
        .order('submitted_at', ascending: false)
        .order('id', ascending: false)
        .limit(1)
        .maybeSingle();
    return switch (latest) {
      null => null,
      {'status': final String status} =>
        RepresentativeVerificationStatusWire.parse(status),
      _ => throw const FormatException('Invalid representative verification'),
    };
  }

  PostgrestFilterBuilder<List<Map<String, dynamic>>> _verifications(
    String representativeId,
  ) => _client
      .from('identity_verifications')
      .select('status')
      .eq('profile_id', representativeId);

  @override
  Future<void> approve(String shelterId) async {
    try {
      await _client.rpc(
        'review_shelter',
        params: {'p_shelter_id': shelterId, 'p_approved': true},
      );
    } on PostgrestException catch (error) {
      if (error.code == '22023') throw const AdminShelterReviewConflict();
      rethrow;
    }
  }
}
