import 'package:freezed_annotation/freezed_annotation.dart';

import '../domain/pet_attributes.dart';
import '../domain/pet_catalog.dart';
import '../domain/pet_catalog_filters.dart';

part 'catalog_pet_row.freezed.dart';

@freezed
abstract class CatalogPetRow with _$CatalogPetRow {
  const CatalogPetRow._();

  const factory CatalogPetRow({
    required String id,
    required String shelterId,
    required String name,
    required String ageGroup,
    @Default(false) bool isFavorite,
    String? sex,
    String? size,
    String? housing,
    String? energy,
    String? description,
    String? publishedAt,
    @Default(<String>[]) List<String> temperament,
    CatalogPetPhoto? cover,
    bool? goodWithPeople,
    bool? goodWithChildren,
    bool? goodWithOtherPets,
    bool? sterilized,
    bool? vaccinationsUpToDate,
    bool? dewormed,
  }) = _CatalogPetRow;

  factory CatalogPetRow.fromResponse(Object? response) {
    if (response
        case final Map<String, dynamic> row &&
            {
              'id': final String id,
              'shelter_id': final String shelterId,
              'name': final String name,
              'age_group': final String ageGroup,
            }
        when id.isNotEmpty && shelterId.isNotEmpty && name.trim().isNotEmpty) {
      return CatalogPetRow(
        id: id,
        shelterId: shelterId,
        name: name.trim(),
        ageGroup: ageGroup,
        isFavorite: _boolean(row['is_favorite']) ?? false,
        sex: _text(row['sex']),
        size: _text(row['size']),
        housing: _text(row['housing']),
        energy: _text(row['energy']),
        description: _text(row['description']),
        publishedAt: _text(row['published_at']),
        temperament: switch (row['temperament']) {
          final List<Object?> items => items.whereType<String>().toList(),
          _ => const [],
        },
        cover: switch (row['photos']) {
          [{'url': final String url, 'expires_at': final String expiration}] =>
            parseCatalogPhoto(url, DateTime.tryParse(expiration)),
          _ => null,
        },
        goodWithPeople: _boolean(row['good_with_people']),
        goodWithChildren: _boolean(row['good_with_children']),
        goodWithOtherPets: _boolean(row['good_with_other_pets']),
        sterilized: _boolean(row['sterilized']),
        vaccinationsUpToDate: _boolean(row['vaccinations_up_to_date']),
        dewormed: _boolean(row['dewormed']),
      );
    }
    throw const FormatException('Invalid catalog pet');
  }

  CatalogPet toEntity() => CatalogPet(
    id: id,
    shelterId: shelterId,
    name: name,
    isFavorite: isFavorite,
    age:
        _enumValue(PetAge.values, ageGroup) ??
        (throw const FormatException('Invalid catalog age group')),
    sex: _enumValue(const [PetSex.male, PetSex.female], sex),
    size: _enumValue(CatalogPetSize.values, size),
    housing: _enumValue(PetHousing.values, housing),
    energy: _enumValue(PetEnergy.values, energy),
    description: description,
    publishedAt: publishedAt == null ? null : DateTime.tryParse(publishedAt!),
    temperament: [
      for (final value in temperament)
        ?_enumValue(PetTemperament.values, value),
    ],
    cover: cover,
    goodWithPeople: goodWithPeople,
    goodWithChildren: goodWithChildren,
    goodWithOtherPets: goodWithOtherPets,
    sterilized: sterilized,
    vaccinationsUpToDate: vaccinationsUpToDate,
    dewormed: dewormed,
  );

  static T? _enumValue<T extends Enum>(List<T> values, String? name) =>
      values.where((value) => value.name == name).firstOrNull;

  static String? _text(Object? value) => switch (value) {
    final String text when text.trim().isNotEmpty => text.trim(),
    _ => null,
  };

  static bool? _boolean(Object? value) => value is bool ? value : null;
}

String? catalogCoverPath(Object? photos, String petId) => switch (photos) {
  [
    {
      'provider': 'supabase',
      'bucket': 'pet-photos',
      'object_key': final String path,
    },
  ]
      when path.startsWith('$petId/') && path.length > petId.length + 1 =>
    path,
  _ => null,
};

CatalogPetPhoto? parseCatalogPhoto(String url, DateTime? expiration) {
  final uri = Uri.tryParse(url);
  if (uri == null ||
      (uri.scheme != 'https' && uri.scheme != 'http') ||
      uri.host.isEmpty ||
      expiration == null ||
      !expiration.isUtc) {
    return null;
  }
  return CatalogPetPhoto(url: uri, expiresAt: expiration);
}
