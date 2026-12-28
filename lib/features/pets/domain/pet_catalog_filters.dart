import 'package:freezed_annotation/freezed_annotation.dart';

import 'pet_attributes.dart';

part 'pet_catalog_filters.freezed.dart';

enum PetSex { male, female, both }

enum PetAge { puppy, adult, senior, young }

enum PetHealth { sterilized, vaccinated, dewormed }

@freezed
abstract class PetFilterSelection with _$PetFilterSelection {
  const factory PetFilterSelection({
    @Default(PetHousing.both) PetHousing housing,
    @Default(PetSex.both) PetSex sex,
    @Default(<PetAge>{}) Set<PetAge> ages,
    @Default(false) bool goodWithOtherPets,
    @Default(<PetHealth>{}) Set<PetHealth> health,
    PetEnergy? energy,
  }) = _PetFilterSelection;
}
