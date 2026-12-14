import 'package:supabase_flutter/supabase_flutter.dart';

import '../domain/shelter_directory_entry.dart';
import '../domain/shelter_directory_repository.dart';
import 'shelter_directory_row.dart';

final class SupabaseShelterDirectoryRepository
    implements ShelterDirectoryRepository {
  const SupabaseShelterDirectoryRepository(this._client);

  final SupabaseClient _client;

  @override
  Future<List<ShelterDirectoryEntry>> loadPage({
    required int offset,
    required int pageSize,
  }) async {
    final rows = await _client
        .rpc<PostgrestList>('list_approved_shelters')
        .order('name', ascending: true)
        .order('id', ascending: true)
        .range(offset, offset + pageSize - 1);

    return rows
        .map((row) => ShelterDirectoryRow.fromResponse(row).toEntity())
        .toList(growable: false);
  }
}
