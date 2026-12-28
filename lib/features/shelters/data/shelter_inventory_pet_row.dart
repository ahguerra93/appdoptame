import 'package:freezed_annotation/freezed_annotation.dart';

import '../../pets/domain/pet_attributes.dart';
import '../domain/shelter_inventory.dart';

part 'shelter_inventory_pet_row.freezed.dart';

@freezed
abstract class ShelterInventoryPetRow with _$ShelterInventoryPetRow {
  const ShelterInventoryPetRow._();

  const factory ShelterInventoryPetRow({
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
  }) = _ShelterInventoryPetRow;

  static const _ageGroups = {
    'puppy': ShelterPetAgeGroup.puppy,
    'young': ShelterPetAgeGroup.young,
    'adult': ShelterPetAgeGroup.adult,
    'senior': ShelterPetAgeGroup.senior,
  };

  static const _statuses = {
    'listed': ShelterPetListingStatus.listed,
    'draft': ShelterPetListingStatus.draft,
  };

  static List<String> get listingStatuses => _statuses.keys.toList();

  factory ShelterInventoryPetRow.fromResponse(Object? row) {
    if (row
        case final Map<String, dynamic> values &&
            {
              'id': final String id,
              'name': final String name,
              'age_group': final String age,
              'listing_status': final String listingStatus,
            }) {
      final ageGroup = _ageGroups[age];
      final status = _statuses[listingStatus];
      if (ageGroup != null && status != null) {
        return ShelterInventoryPetRow(
          id: id,
          name: name,
          ageGroup: ageGroup,
          status: status,
          coverPhoto: _parseCoverPhoto(values),
          description: switch (values['description']) {
            final String value when value.trim().isNotEmpty => value.trim(),
            _ => null,
          },
          sex: _sexes[values['sex']],
          size: _sizes[values['size']],
          housing: _housing[values['housing']],
          energy: _energy[values['energy']],
          temperament: _parseTemperament(values['temperament']),
          goodWithPeople: _readBool(values['good_with_people']),
          goodWithChildren: _readBool(values['good_with_children']),
          goodWithOtherPets: _readBool(values['good_with_other_pets']),
          sterilized: _readBool(values['sterilized']),
          vaccinationsUpToDate: _readBool(values['vaccinations_up_to_date']),
          dewormed: _readBool(values['dewormed']),
        );
      }
    }
    throw const FormatException('Invalid shelter inventory pet');
  }

  static const _sexes = {'male': PetSex.male, 'female': PetSex.female};
  static const _sizes = {
    'small': PetSize.small,
    'medium': PetSize.medium,
    'large': PetSize.large,
  };
  static const _housing = {
    'house': PetHousing.house,
    'apartment': PetHousing.apartment,
    'both': PetHousing.both,
  };
  static const _energy = {
    'low': PetEnergy.low,
    'medium': PetEnergy.medium,
    'high': PetEnergy.high,
  };
  static const _temperament = {
    'playful': PetTemperament.playful,
    'calm': PetTemperament.calm,
    'affectionate': PetTemperament.affectionate,
    'social': PetTemperament.social,
    'shy': PetTemperament.shy,
    'protective': PetTemperament.protective,
    'curious': PetTemperament.curious,
    'independent': PetTemperament.independent,
    'loving': PetTemperament.loving,
  };

  static bool? _readBool(Object? value) => value is bool ? value : null;

  static List<PetTemperament> _parseTemperament(Object? value) {
    if (value is! List) return const [];
    return [for (final item in value) ?_temperament[item]];
  }

  static ShelterPetCoverPhoto? _parseCoverPhoto(Object? row) {
    if (row case {
      'photos': [
        {'url': final String url, 'expires_at': final String expiresAt},
      ],
    }) {
      final uri = Uri.tryParse(url);
      final expiry = DateTime.tryParse(expiresAt);
      if (uri != null &&
          (uri.scheme == 'https' || uri.scheme == 'http') &&
          uri.host.isNotEmpty &&
          expiry != null &&
          expiry.isUtc) {
        return ShelterPetCoverPhoto(url: uri, expiresAt: expiry);
      }
    }
    return null;
  }

  ShelterInventoryPet toEntity() => ShelterInventoryPet(
    id: id,
    name: name,
    ageGroup: ageGroup,
    status: status,
    coverPhoto: coverPhoto,
    description: description,
    sex: sex,
    size: size,
    housing: housing,
    energy: energy,
    temperament: temperament,
    goodWithPeople: goodWithPeople,
    goodWithChildren: goodWithChildren,
    goodWithOtherPets: goodWithOtherPets,
    sterilized: sterilized,
    vaccinationsUpToDate: vaccinationsUpToDate,
    dewormed: dewormed,
  );
}
