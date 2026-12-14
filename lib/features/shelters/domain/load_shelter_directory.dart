import 'shelter_directory_entry.dart';
import 'shelter_directory_repository.dart';

final class LoadShelterDirectory {
  const LoadShelterDirectory(this._repository);

  final ShelterDirectoryRepository _repository;

  Future<List<ShelterDirectoryEntry>> call() =>
      _repository.loadPage(offset: 0, pageSize: 12);
}
