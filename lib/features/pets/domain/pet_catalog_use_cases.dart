import 'pet_catalog.dart';
import 'pet_catalog_filters.dart';
import 'pet_catalog_repository.dart';

final class LoadPetCatalog {
  const LoadPetCatalog(this._repository);

  final PetCatalogRepository _repository;

  Future<PetCatalogPage> call({
    required int page,
    required PetFilterSelection filters,
  }) => _repository.loadPage(page: page, filters: filters);
}

final class FindCatalogPet {
  const FindCatalogPet(this._repository);

  final PetCatalogRepository _repository;

  Future<CatalogPetProfile?> call(String petId) => _repository.findPet(petId);
}

final class LoadRecentPets {
  const LoadRecentPets(this._repository);

  final PetCatalogRepository _repository;

  Future<List<CatalogPet>> call(String accountId) =>
      _repository.loadRecentPets(accountId: accountId);
}

final class LoadFavoritePets {
  const LoadFavoritePets(this._repository);

  final PetCatalogRepository _repository;

  Future<FavoritePetsPage> call({
    required String accountId,
    required int page,
  }) => _repository.loadFavoritePets(accountId: accountId, page: page);
}

final class SetPetFavorite {
  const SetPetFavorite(this._repository);

  final PetCatalogRepository _repository;

  Future<void> call({
    required String accountId,
    required String petId,
    required bool isFavorite,
  }) => _repository.setFavorite(
    accountId: accountId,
    petId: petId,
    isFavorite: isFavorite,
  );
}
