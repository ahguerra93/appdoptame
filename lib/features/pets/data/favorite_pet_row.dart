import 'package:freezed_annotation/freezed_annotation.dart';

import '../domain/pet_catalog.dart';
import 'catalog_pet_row.dart';

part 'favorite_pet_row.freezed.dart';

@freezed
abstract class FavoritePetRow with _$FavoritePetRow {
  const FavoritePetRow._();

  const factory FavoritePetRow({
    required String petId,
    required DateTime savedAt,
    CatalogPetRow? pet,
    String? coverPath,
  }) = _FavoritePetRow;

  factory FavoritePetRow.fromResponse(Map<String, dynamic> row) {
    if (row
        case {
          'pet_id': final String petId,
          'created_at': final String savedAt,
          'pet': final Object? summary,
        }
        when petId.isNotEmpty) {
      final date = DateTime.parse(savedAt).toUtc();
      if (summary == null) return FavoritePetRow(petId: petId, savedAt: date);
      if (summary is Map<String, dynamic> && summary['id'] == petId) {
        final pet = CatalogPetRow.fromResponse({
          ...summary,
          'is_favorite': true,
        });
        return FavoritePetRow(
          petId: petId,
          savedAt: date,
          pet: pet,
          coverPath: catalogCoverPath(summary['pet_photos'], petId),
        );
      }
    }
    throw const FormatException('Invalid saved pet');
  }

  FavoritePet toEntity({
    required bool isAvailable,
    required CatalogPetPhoto? cover,
  }) => FavoritePet(
    petId: petId,
    savedAt: savedAt,
    pet: pet?.toEntity().copyWith(cover: cover),
    isAvailable: isAvailable,
  );
}
