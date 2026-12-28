import 'package:supabase_flutter/supabase_flutter.dart';

import '../domain/personal_profile.dart';
import '../domain/personal_profile_use_cases.dart';
import 'personal_profile_row.dart';

final class SupabasePersonalProfileRepository
    implements PersonalProfileRepository {
  const SupabasePersonalProfileRepository(this._client);

  static const _timeout = Duration(seconds: 15);

  final SupabaseClient _client;

  @override
  Future<PersonalProfile?> load(String accountId) async {
    _requireAccount(accountId);
    final row = await _client
        .from('profiles')
        .select(PersonalProfileRow.fields)
        .eq('id', accountId)
        .maybeSingle()
        .timeout(_timeout);
    return _read(row, accountId);
  }

  @override
  Future<PersonalProfile?> save(
    String accountId,
    PersonalProfile profile, {
    bool includeLocation = true,
  }) async {
    _requireAccount(accountId);
    final rows = await _client
        .from('profiles')
        .update(
          PersonalProfileRow.fromEntity(profile)
              .toUpdate(includeLocation: includeLocation),
        )
        .eq('id', accountId)
        .select(PersonalProfileRow.fields)
        .timeout(_timeout);
    return _read(rows.singleOrNull, accountId);
  }

  PersonalProfile? _read(Map<String, dynamic>? row, String accountId) {
    _requireAccount(accountId);
    return row == null
        ? null
        : PersonalProfileRow.fromResponse(row, accountId).toEntity();
  }

  void _requireAccount(String accountId) {
    if (_client.auth.currentSession?.user.id != accountId) {
      throw PersonalProfileFailure.unavailable;
    }
  }
}
