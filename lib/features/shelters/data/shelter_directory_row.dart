import 'package:freezed_annotation/freezed_annotation.dart';

import '../domain/shelter_directory_entry.dart';

part 'shelter_directory_row.freezed.dart';

@freezed
abstract class ShelterDirectoryRow with _$ShelterDirectoryRow {
  const ShelterDirectoryRow._();

  const factory ShelterDirectoryRow({
    required String id,
    required String name,
    required String city,
  }) = _ShelterDirectoryRow;

  factory ShelterDirectoryRow.fromResponse(Map<String, dynamic> row) {
    if (row case {
      'id': final String id,
      'name': final String name,
      'city': final String city,
    }) {
      return ShelterDirectoryRow(id: id, name: name, city: city);
    }
    throw const FormatException('Invalid shelter directory entry');
  }

  ShelterDirectoryEntry toEntity() =>
      ShelterDirectoryEntry(id: id, name: name, city: city);
}
