import 'package:supabase_flutter/supabase_flutter.dart';

import '../domain/shelter_directory_entry.dart';
import '../domain/shelter_directory_repository.dart';
import 'list_shelters_function.dart';
import 'shelter_directory_row.dart';

final class SupabaseShelterDirectoryRepository
    implements ShelterDirectoryRepository {
  const SupabaseShelterDirectoryRepository(this._client);

  final SupabaseClient _client;

  @override
  Future<List<ShelterDirectoryEntry>> loadPage({
    required int page,
    required int pageSize,
  }) async {
    final result = await ListSheltersFunction(_client)
        .load(scope: ShelterListScope.catalog, page: page, pageSize: pageSize);
    return result.shelters
        .map((row) => ShelterDirectoryRow.fromResponse(row).toEntity())
        .toList(growable: false);
  }
}
