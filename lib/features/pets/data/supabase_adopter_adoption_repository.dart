import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../common/data/adoption_status_wire.dart';
import '../../../common/domain/adoption_status.dart';
import '../domain/adopter_adoption_repository.dart';
import '../domain/adopter_adoption_request.dart';
import 'adopter_adoption_row.dart';

final class SupabaseAdopterAdoptionRepository
    implements AdopterAdoptionRepository {
  const SupabaseAdopterAdoptionRepository(this._client);

  static const _pageSize = 20;
  static const _timeout = Duration(seconds: 15);

  final SupabaseClient _client;

  @override
  Future<AdopterAdoptionPage> loadActive({
    required String accountId,
    required int page,
  }) async {
    _requireAccount(accountId);
    final offset = page * _pageSize;
    final rows = await _client
        .from('adoption_requests')
        .select('''
          id, pet_id, status, created_at, approved_at, review_due_at, closed_at,
          pet:pets!adoption_requests_pet_id_fkey(id, name)
        ''')
        .eq('applicant_id', accountId)
        .inFilter('status', [
          AdoptionStatus.awaitingVerification.wireName,
          AdoptionStatus.pending.wireName,
          AdoptionStatus.inProgress.wireName,
        ])
        .order('created_at', ascending: false)
        .order('id', ascending: false)
        .range(offset, offset + _pageSize)
        .timeout(_timeout);
    _requireAccount(accountId);
    return AdopterAdoptionPage(
      entries: [
        for (final row in rows.take(_pageSize))
          AdopterAdoptionRow.fromResponse(row).toEntity(),
      ],
      hasMore: rows.length > _pageSize,
    );
  }

  void _requireAccount(String accountId) {
    if (_client.auth.currentUser?.id != accountId) {
      throw const AuthException('Adopter session changed');
    }
  }
}
