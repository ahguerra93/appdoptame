import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../common/data/adoption_status_wire.dart';
import '../../../common/data/adoption_request_photo.dart';
import '../../../common/domain/adoption_status.dart';
import '../domain/shelter_adoption.dart';
import '../domain/shelter_adoption_repository.dart';
import 'managed_shelter_lookup.dart';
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
    _requireAccount(representativeId);
    final shelterId = await _managedShelterId(representativeId);
    _requireAccount(representativeId);
    if (shelterId == null) return null;
    final statuses = switch (filter) {
      ShelterAdoptionFilter.active => [
        AdoptionStatus.awaitingVerification,
        AdoptionStatus.pending,
        AdoptionStatus.inProgress,
      ],
      ShelterAdoptionFilter.inProgress => [AdoptionStatus.inProgress],
    };
    final adoptions = <String, ShelterAdoption>{};
    for (var page = 0; ; page++) {
      final result = await _page(
        representativeId,
        shelterId,
        page: page,
        statuses: statuses,
      );
      for (final row in result.rows) {
        final adoption = _mapRequest(row);
        adoptions.putIfAbsent(adoption.id, () => adoption);
      }
      if (!result.hasMore) return List.unmodifiable(adoptions.values);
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
    _requireAccount(representativeId);
    final shelterId = await _managedShelterId(representativeId);
    _requireAccount(representativeId);
    if (shelterId == null) return const ShelterAdoptionAccessUnavailable();
    final result = await _page(
      representativeId,
      shelterId,
      page: 0,
      requestId: requestId,
    );
    if (result.rows.isEmpty) return const ShelterAdoptionNotFound();
    if (result.rows.length != 1 || result.hasMore) {
      throw const FormatException('Invalid shelter adoption detail');
    }
    return ShelterAdoptionFound(_mapRequest(result.rows.single));
  }

  Future<({List<Map<String, dynamic>> rows, bool hasMore})> _page(
    String accountId,
    String shelterId, {
    required int page,
    List<AdoptionStatus>? statuses,
    String? requestId,
  }) async {
    var session = _requireAccount(accountId);
    if (session.isExpired) {
      await _client.auth.getSession().timeout(const Duration(seconds: 15));
      session = _requireAccount(accountId);
    }
    final response = await _client.functions
        .invoke(
          'list-adoption-requests',
          headers: {'Authorization': 'Bearer ${session.accessToken}'},
          body: {
            'scope': 'shelter',
            'shelter_id': shelterId,
            'page': page,
            'page_size': _pageSize,
            if (statuses != null)
              'statuses': [for (final status in statuses) status.wireName],
            'request_id': ?requestId,
          },
        )
        .timeout(const Duration(seconds: 15));
    _requireAccount(accountId);
    final data = response.data;
    if (data is! Map ||
        data['requests'] is! List ||
        data['has_more'] is! bool) {
      throw const FormatException('Invalid shelter adoption page');
    }
    return (
      rows: [
        for (final row in data['requests'] as List)
          Map<String, dynamic>.from(row as Map),
      ],
      hasMore: data['has_more'] as bool,
    );
  }

  Session _requireAccount(String accountId) {
    final session = _client.auth.currentSession;
    if (session == null || session.user.id != accountId) {
      throw const AuthException('Representative session changed');
    }
    return session;
  }

  ShelterAdoption _mapRequest(Map<String, dynamic> row) {
    final pet = row['pet'];
    final parsed = ShelterAdoptionRow.fromResponse(row);
    final name = switch (pet) {
      null => '',
      {'id': final String id, 'name': final String name}
          when id == parsed.petId =>
        name.trim(),
      _ => throw const FormatException('Invalid pet on adoption request'),
    };
    final photo = adoptionRequestPhoto(pet);
    return parsed.toEntity(
      name,
      coverPhotoUrl: photo.url,
      coverPhotoExpiresAt: photo.expiresAt,
    );
  }

  @override
  Future<void> decide(
    String requestId,
    ShelterAdoptionDecision decision, {
    String? reason,
    bool identityRelated = false,
  }) async {
    final rpc = switch (decision) {
      ShelterAdoptionDecision.approve => 'accept_adoption',
      ShelterAdoptionDecision.reject => 'reject_adoption',
      ShelterAdoptionDecision.complete => 'complete_adoption',
    };
    try {
      await _client.rpc(
        rpc,
        params: {
          'p_request_id': requestId,
          if (decision == ShelterAdoptionDecision.reject) ...{
            'p_reason': reason?.trim(),
            'p_identity_related': identityRelated,
          },
        },
      );
    } on PostgrestException catch (error) {
      if (error.code == '22023' || error.code == '42501') {
        throw const ShelterAdoptionConflict();
      }
      rethrow;
    }
  }

  Future<String?> _managedShelterId(String representativeId) async {
    final shelter = await findManagedShelter(_client, representativeId);
    if (shelter == null) return null;
    if (shelter case {'id': final String id}) return id;
    throw const FormatException('Invalid approved shelter');
  }
}
