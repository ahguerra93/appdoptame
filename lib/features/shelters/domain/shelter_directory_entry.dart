import 'package:freezed_annotation/freezed_annotation.dart';

part 'shelter_directory_entry.freezed.dart';

@freezed
abstract class ShelterDirectoryEntry with _$ShelterDirectoryEntry {
  const factory ShelterDirectoryEntry({
    required String id,
    required String name,
    required String city,
  }) = _ShelterDirectoryEntry;
}
