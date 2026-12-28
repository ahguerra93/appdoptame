import 'pet_catalog.dart';
import 'pet_catalog_filters.dart';

enum PetCatalogFailure implements Exception {
  invalidRequest,
  session,
  retryable,
}

abstract interface class PetCatalogRepository {
  Future<PetCatalogPage> loadPage({
    required int page,
    required PetFilterSelection filters,
  });

  Future<CatalogPetProfile?> findPet(String petId);

  Future<List<CatalogPet>> loadRecentPets({required String accountId});

  Future<FavoritePetsPage> loadFavoritePets({
    required String accountId,
    required int page,
  });

  Future<void> setFavorite({
    required String accountId,
    required String petId,
    required bool isFavorite,
  });
}
