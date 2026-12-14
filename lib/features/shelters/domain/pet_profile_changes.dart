import 'pet_submission.dart';
import 'shelter_inventory.dart';

enum PetProfileField {
  name,
  description,
  ageGroup,
  sex,
  size,
  housing,
  energy,
  sterilized,
  vaccinationsUpToDate,
  dewormed,
  goodWithOtherPets,
  goodWithPeople,
}

final class PetProfileChanges {
  PetProfileChanges.between(ShelterInventoryPet original, PetDetails edited)
    : values = Map.unmodifiable({
        for (final field in PetProfileField.values)
          if (_savedValue(original, field) != _editedValue(edited, field))
            field: _editedValue(edited, field),
      });

  final Map<PetProfileField, Object?> values;

  bool matches(ShelterInventoryPet pet) => values.entries.every(
    (entry) => _savedValue(pet, entry.key) == entry.value,
  );

  static Object? _savedValue(ShelterInventoryPet pet, PetProfileField field) =>
      switch (field) {
        PetProfileField.name => pet.name.trim(),
        PetProfileField.description => pet.description,
        PetProfileField.ageGroup => pet.ageGroup,
        PetProfileField.sex => pet.sex,
        PetProfileField.size => pet.size,
        PetProfileField.housing => pet.housing,
        PetProfileField.energy => pet.energy,
        PetProfileField.sterilized => pet.sterilized,
        PetProfileField.vaccinationsUpToDate => pet.vaccinationsUpToDate,
        PetProfileField.dewormed => pet.dewormed,
        PetProfileField.goodWithOtherPets => pet.goodWithOtherPets,
        PetProfileField.goodWithPeople => pet.goodWithPeople,
      };

  static Object? _editedValue(PetDetails pet, PetProfileField field) =>
      switch (field) {
        PetProfileField.name => pet.name,
        PetProfileField.description => pet.description,
        PetProfileField.ageGroup => pet.ageGroup,
        PetProfileField.sex => pet.sex,
        PetProfileField.size => pet.size,
        PetProfileField.housing => pet.housing,
        PetProfileField.energy => pet.energy,
        PetProfileField.sterilized => pet.sterilized,
        PetProfileField.vaccinationsUpToDate => pet.vaccinationsUpToDate,
        PetProfileField.dewormed => pet.dewormed,
        PetProfileField.goodWithOtherPets => pet.goodWithOtherPets,
        PetProfileField.goodWithPeople => pet.goodWithPeople,
      };
}
