import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../common/data/adoption_status_wire.dart';
import '../../../common/domain/adoption_status.dart';
import '../domain/shelter_adoption.dart';
import '../domain/shelter_adoption_repository.dart';
import 'approved_shelter_lookup.dart';
import 'shelter_adoption_row.dart';

final class SupabaseShelterAdoptionRepository
    implements ShelterAdoptionRepository {
  const SupabaseShelterAdoptionRepository(this._client);

  static const _pageSize = 50;
  static final _requestIdPattern = RegExp(
    r'^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$',
    caseSensitive: false,
  );

  final SupabaseClient _client;

  @override
  Future<List<ShelterAdoption>?> load(
    String representativeId,
    ShelterAdoptionFilter filter,
  ) async {
    final shelterId = await _approvedShelterId(representativeId);
    if (shelterId == null) return null;

    final adoptions = <String, ShelterAdoption>{};
    for (var offset = 0; ; offset += _pageSize) {
      final query = _requests(shelterId);
      final filtered = switch (filter) {
        ShelterAdoptionFilter.active => query.inFilter('status', [
          AdoptionStatus.pending.wireName,
          AdoptionStatus.inProgress.wireName,
        ]),
        ShelterAdoptionFilter.inProgress => query.eq(
          'status',
          AdoptionStatus.inProgress.wireName,
        ),
      };
      final response = await filtered
          .order('created_at', ascending: false)
          .order('request_id', ascending: false)
          .range(offset, offset + _pageSize - 1);
      final rows = response.map(ShelterAdoptionRow.fromResponse).toList();
      if (rows.isNotEmpty) {
        final names = await _petNames(shelterId, rows);
        for (final row in rows) {
          adoptions.putIfAbsent(
            row.requestId,
            () => row.toEntity(names[row.petId] ?? ''),
          );
        }
      }
      if (rows.length < _pageSize) return List.unmodifiable(adoptions.values);
    }
  }

  @override
  Future<ShelterAdoptionLookup> find(
    String representativeId,
    String requestId,
  ) async {
    if (!_requestIdPattern.hasMatch(requestId)) {
      return const ShelterAdoptionNotFound();
    }
    final shelterId = await _approvedShelterId(representativeId);
    if (shelterId == null) return const ShelterAdoptionAccessUnavailable();
    final response = await _requests(shelterId).eq('request_id', requestId);
    if (response.isEmpty) return const ShelterAdoptionNotFound();
    if (response.length != 1) {
      throw const FormatException('Invalid shelter adoption detail');
    }
    final row = ShelterAdoptionRow.fromResponse(response.single);
    final names = await _petNames(shelterId, [row]);
    return ShelterAdoptionFound(row.toEntity(names[row.petId] ?? ''));
  }

  @override
  Future<void> decide(
    String requestId,
    ShelterAdoptionDecision decision,
  ) async {
    final rpc = switch (decision) {
      ShelterAdoptionDecision.approve => 'accept_adoption',
      ShelterAdoptionDecision.reject => 'reject_adoption',
      ShelterAdoptionDecision.complete => 'complete_adoption',
    };
    try {
      await _client.rpc(rpc, params: {'p_request_id': requestId});
    } on PostgrestException catch (error) {
      if (error.code == '22023' || error.code == '42501') {
        throw const ShelterAdoptionConflict();
      }
      rethrow;
    }
  }

  PostgrestFilterBuilder<List<Map<String, dynamic>>> _requests(
    String shelterId,
  ) => _client.rpc<List<Map<String, dynamic>>>(
    'shelter_adoption_requests',
    params: {'shelter': shelterId},
  );

  Future<String?> _approvedShelterId(String representativeId) async {
    final shelter = await findApprovedShelter(_client, representativeId);
    if (shelter == null) return null;
    if (shelter case {'id': final String id}) return id;
    throw const FormatException('Invalid approved shelter');
  }

  Future<Map<String, String>> _petNames(
    String shelterId,
    List<ShelterAdoptionRow> rows,
  ) async {
    final ids = {for (final row in rows) row.petId};
    final pets = await _client
        .from('pets')
        .select('id,name')
        .eq('shelter_id', shelterId)
        .inFilter('id', ids.toList());
    return {
      for (final pet in pets)
        if (pet case {'id': final String id, 'name': final String name})
          id: name,
    };
  }
}
