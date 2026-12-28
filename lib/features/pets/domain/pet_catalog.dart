import 'package:freezed_annotation/freezed_annotation.dart';

import 'adoption_request_readiness.dart';
import 'pet_attributes.dart';
import 'pet_catalog_filters.dart';

part 'pet_catalog.freezed.dart';

enum CatalogPetSize { small, medium, large }

@freezed
abstract class CatalogPetPhoto with _$CatalogPetPhoto {
  const factory CatalogPetPhoto({
    required Uri url,
    required DateTime expiresAt,
  }) = _CatalogPetPhoto;
}

@freezed
abstract class CatalogPet with _$CatalogPet {
  const factory CatalogPet({
    required String id,
    required String shelterId,
    required String name,
    required PetAge age,
    @Default(false) bool isFavorite,
    PetSex? sex,
    CatalogPetSize? size,
    PetHousing? housing,
    PetEnergy? energy,
    String? description,
    DateTime? publishedAt,
    CatalogPetPhoto? cover,
    @Default(<PetTemperament>[]) List<PetTemperament> temperament,
    bool? goodWithPeople,
    bool? goodWithChildren,
    bool? goodWithOtherPets,
    bool? sterilized,
    bool? vaccinationsUpToDate,
    bool? dewormed,
  }) = _CatalogPet;
}

@freezed
abstract class PetCatalogPage with _$PetCatalogPage {
  const factory PetCatalogPage({
    required List<CatalogPet> pets,
    required bool hasMore,
  }) = _PetCatalogPage;
}

@freezed
abstract class CatalogPetProfile with _$CatalogPetProfile {
  const CatalogPetProfile._();

  const factory CatalogPetProfile({
    required CatalogPet pet,
    required String? shelterName,
    @Default(false) bool shelterIdentityVerified,
    required List<CatalogPetPhoto> gallery,
    AdoptionRequestReadiness? adoption,
  }) = _CatalogPetProfile;

  bool get hasActiveAdoptionRequest =>
      adoption?.requestStatus?.isActive ?? false;
}

@freezed
abstract class FavoritePet with _$FavoritePet {
  const factory FavoritePet({
    required String petId,
    required DateTime savedAt,
    required CatalogPet? pet,
    required bool isAvailable,
  }) = _FavoritePet;
}

@freezed
abstract class FavoritePetsPage with _$FavoritePetsPage {
  const factory FavoritePetsPage({
    required List<FavoritePet> entries,
    required bool hasMore,
  }) = _FavoritePetsPage;
}
