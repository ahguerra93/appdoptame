import '../domain/pet_attributes.dart';
import '../domain/pet_catalog.dart';
import '../domain/pet_catalog_filters.dart';

const petHousingLabels = {
  PetHousing.house: 'Casa',
  PetHousing.apartment: 'Departamento',
  PetHousing.both: 'Casa y departamento',
};

const petEnergyLabels = {
  PetEnergy.low: 'Baja',
  PetEnergy.medium: 'Media',
  PetEnergy.high: 'Alta',
};

const petSterilizedLabel = 'Esterilizado';
const petVaccinatedLabel = 'Vacunas al día';
const petDewormedLabel = 'Desparasitado';
const petGoodWithOtherPetsLabel = 'Sociable con otras mascotas';
const petGoodWithPeopleLabel = 'Sociable con personas';

const petSexLabels = {
  PetSex.male: 'Macho',
  PetSex.female: 'Hembra',
  PetSex.both: 'Ambos',
};

const petAgeLabels = {
  PetAge.puppy: 'Cachorro',
  PetAge.adult: 'Adulto',
  PetAge.senior: 'Senior',
  PetAge.young: 'Joven',
};

const catalogPetSizeLabels = {
  CatalogPetSize.small: 'Pequeño',
  CatalogPetSize.medium: 'Mediano',
  CatalogPetSize.large: 'Grande',
};

const petHealthLabels = {
  PetHealth.sterilized: petSterilizedLabel,
  PetHealth.vaccinated: petVaccinatedLabel,
  PetHealth.dewormed: petDewormedLabel,
};
