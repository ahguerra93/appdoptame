import 'package:freezed_annotation/freezed_annotation.dart';

import '../../pets/domain/pet_attributes.dart';

part 'shelter_inventory.freezed.dart';

enum ShelterPetAgeGroup { puppy, young, adult, senior }

enum ShelterPetListingStatus { listed, draft }

enum PetSex { male, female }

enum PetSize { small, medium, large }

@freezed
abstract class ShelterPetCoverPhoto with _$ShelterPetCoverPhoto {
  const factory ShelterPetCoverPhoto({
    required Uri url,
    required DateTime expiresAt,
  }) = _ShelterPetCoverPhoto;
}

@freezed
abstract class ShelterInventoryPet with _$ShelterInventoryPet {
  const factory ShelterInventoryPet({
    required String id,
    required String name,
    required ShelterPetAgeGroup ageGroup,
    required ShelterPetListingStatus status,
    ShelterPetCoverPhoto? coverPhoto,
    String? description,
    PetSex? sex,
    PetSize? size,
    PetHousing? housing,
    PetEnergy? energy,
    @Default([]) List<PetTemperament> temperament,
    bool? goodWithPeople,
    bool? goodWithChildren,
    bool? goodWithOtherPets,
    bool? sterilized,
    bool? vaccinationsUpToDate,
    bool? dewormed,
  }) = _ShelterInventoryPet;
}

@freezed
abstract class ShelterInventory with _$ShelterInventory {
  const factory ShelterInventory({
    required String shelterName,
    @Default(false) bool identityVerified,
    required List<ShelterInventoryPet> pets,
  }) = _ShelterInventory;
}
