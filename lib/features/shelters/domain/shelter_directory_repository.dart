import 'shelter_directory_entry.dart';

abstract interface class ShelterDirectoryRepository {
  Future<List<ShelterDirectoryEntry>> loadPage({
    required int page,
    required int pageSize,
  });
}
