import 'package:appdoptame/features/pets/domain/pet_attributes.dart';
import 'package:appdoptame/features/pets/domain/pet_catalog.dart';
import 'package:appdoptame/features/pets/domain/pet_catalog_filters.dart';
import 'package:appdoptame/features/pets/domain/pet_catalog_repository.dart';

const catalogBimba = CatalogPet(
  id: '91f35a5a-4082-4cdb-8024-4e9aa7de31de',
  shelterId: 'e3b42443-95b1-4784-999f-d49068ada839',
  name: 'Bimba',
  age: PetAge.adult,
  sex: PetSex.female,
  size: CatalogPetSize.medium,
  energy: PetEnergy.high,
  goodWithPeople: true,
  goodWithOtherPets: true,
  sterilized: true,
);

const fakeCatalogPets = [
  catalogBimba,
  CatalogPet(
    id: 'yali',
    shelterId: 'shelter',
    name: 'Yali',
    age: PetAge.senior,
  ),
  CatalogPet(
    id: 'croqueta',
    shelterId: 'shelter',
    name: 'Croqueta',
    age: PetAge.senior,
  ),
  CatalogPet(id: 'luna', shelterId: 'shelter', name: 'Luna', age: PetAge.adult),
  CatalogPet(id: 'coco', shelterId: 'shelter', name: 'Coco', age: PetAge.adult),
];

FavoritePet savedCatalogPet(CatalogPet pet, {bool isAvailable = true}) =>
    FavoritePet(
      petId: pet.id,
      savedAt: DateTime.utc(2026, 12, 14, 12),
      pet: pet.copyWith(isFavorite: true),
      isAvailable: isAvailable,
    );

class FakePetCatalogRepository implements PetCatalogRepository {
  FakePetCatalogRepository({
    this.onLoad,
    this.onLoadRecent,
    this.onFind,
    this.onSetFavorite,
    this.onLoadFavorites,
  });

  final Future<PetCatalogPage> Function(int page, PetFilterSelection filters)?
  onLoad;
  final Future<List<CatalogPet>> Function(String accountId)? onLoadRecent;
  final Future<CatalogPetProfile?> Function(String petId)? onFind;
  final Future<FavoritePetsPage> Function(String accountId, int page)?
  onLoadFavorites;
  final Future<void> Function(String accountId, String petId, bool isFavorite)?
  onSetFavorite;
  final pages = <({int page, PetFilterSelection filters})>[];
  final details = <String>[];
  final favoritePages = <({String accountId, int page})>[];
  final recentAccounts = <String>[];
  final favoriteWrites =
      <({String accountId, String petId, bool isFavorite})>[];

  @override
  Future<void> setFavorite({
    required String accountId,
    required String petId,
    required bool isFavorite,
  }) async {
    favoriteWrites.add((
      accountId: accountId,
      petId: petId,
      isFavorite: isFavorite,
    ));
    await onSetFavorite?.call(accountId, petId, isFavorite);
  }

  @override
  Future<PetCatalogPage> loadPage({
    required int page,
    required PetFilterSelection filters,
  }) async {
    pages.add((page: page, filters: filters));
    if (onLoad case final load?) return load(page, filters);
    return const PetCatalogPage(pets: fakeCatalogPets, hasMore: false);
  }

  @override
  Future<List<CatalogPet>> loadRecentPets({required String accountId}) async {
    recentAccounts.add(accountId);
    if (onLoadRecent case final load?) return load(accountId);
    return fakeCatalogPets.sublist(1);
  }

  @override
  Future<FavoritePetsPage> loadFavoritePets({
    required String accountId,
    required int page,
  }) async {
    favoritePages.add((accountId: accountId, page: page));
    if (onLoadFavorites case final load?) return load(accountId, page);
    return const FavoritePetsPage(entries: [], hasMore: false);
  }

  @override
  Future<CatalogPetProfile?> findPet(String petId) async {
    details.add(petId);
    if (onFind case final find?) return find(petId);
    final pet = fakeCatalogPets.where((pet) => pet.id == petId).firstOrNull;
    if (pet == null) return null;
    return CatalogPetProfile(
      pet: pet,
      shelterName: 'Santuario Maison Amatlan (Bull and Bear)',
      gallery: const [],
    );
  }
}
