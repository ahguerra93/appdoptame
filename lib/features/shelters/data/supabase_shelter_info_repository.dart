import 'package:supabase_flutter/supabase_flutter.dart';

import '../domain/shelter_info.dart';
import 'managed_shelter_lookup.dart';
import 'shelter_registration_row.dart';
import 'supabase_shelter_registration_repository.dart';

final class SupabaseShelterInfoRepository implements ShelterInfoRepository {
  const SupabaseShelterInfoRepository(this._client);
  final SupabaseClient _client;

  void _checkAccount(String accountId) {
    if (_client.auth.currentUser?.id != accountId) {
      throw const AuthException('The shelter session changed');
    }
  }

  @override
  Future<ShelterInfo?> load(String accountId) async {
    _checkAccount(accountId);
    final selected = await findManagedShelter(_client, accountId);
    _checkAccount(accountId);
    if (selected == null) return null;
    final id = selected['id'] as String;
    final row = await _client
        .from('shelters')
        .select('*,identity_verified')
        .eq('id', id)
        .eq('representative_id', accountId)
        .eq('can_operate', true)
        .maybeSingle();
    _checkAccount(accountId);
    if (row == null) return null;
    final registration = ShelterRegistrationRow.fromResponse(
      row,
      accountId,
    ).toEntity().copyWith(identityVerified: row['identity_verified'] == true);
    final photos = await SupabaseShelterRegistrationRepository(_client)
        .listPhotos(accountId, id);
    _checkAccount(accountId);
    return (registration: registration, photos: photos);
  }
}
