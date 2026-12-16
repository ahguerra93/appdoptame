import 'package:supabase_flutter/supabase_flutter.dart';

import '../domain/load_shelter_cover.dart';
import 'approved_shelter_lookup.dart';
import 'list_shelters_function.dart';

final class SupabaseShelterCoverRepository implements ShelterCoverRepository {
  const SupabaseShelterCoverRepository(this._client);

  final SupabaseClient _client;

  @override
  Future<ShelterCover?> load(String representativeId) async {
    final shelter = await findApprovedShelter(_client, representativeId);
    if (shelter == null) return null;
    if (shelter case {'id': final String id}) {
      final result = await ListSheltersFunction(
        _client,
      ).load(scope: ShelterListScope.own, shelterId: id, page: 0, pageSize: 1);
      final entry = result.shelters.firstOrNull;
      if (entry == null) return null;
      if (entry['id'] == id) return shelterCoverFromResponse(entry['photos']);
    }
    throw const FormatException('Invalid shelter cover response');
  }
}
