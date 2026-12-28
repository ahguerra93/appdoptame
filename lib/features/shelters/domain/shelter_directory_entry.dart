import 'package:freezed_annotation/freezed_annotation.dart';

import 'load_shelter_cover.dart';

part 'shelter_directory_entry.freezed.dart';

@freezed
abstract class ShelterDirectoryEntry with _$ShelterDirectoryEntry {
  const factory ShelterDirectoryEntry({
    required String id,
    required String name,
    required String city,
    @Default(false) bool identityVerified,
    ShelterCover? cover,
  }) = _ShelterDirectoryEntry;
}
