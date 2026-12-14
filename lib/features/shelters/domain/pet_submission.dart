import 'dart:typed_data';

import 'package:freezed_annotation/freezed_annotation.dart';

import '../../pets/domain/pet_attributes.dart';
import 'shelter_inventory.dart';

export 'shelter_inventory.dart' show PetSex, PetSize;

part 'pet_submission.freezed.dart';

@freezed
abstract class PetDetails with _$PetDetails {
  const factory PetDetails({
    required String name,
    required ShelterPetAgeGroup ageGroup,
    required PetSex sex,
    required PetSize size,
    String? description,
    PetHousing? housing,
    PetEnergy? energy,
    bool? sterilized,
    bool? vaccinationsUpToDate,
    bool? dewormed,
    bool? goodWithOtherPets,
    bool? goodWithPeople,
  }) = _PetDetails;
}

final class PetPhoto {
  PetPhoto({required this.id, required Uint8List jpeg})
    : jpeg = jpeg.asUnmodifiableView();

  static const maxCount = 5;
  static const maxBytes = 10 * 1024 * 1024;

  final String id;
  final Uint8List jpeg;
}

@freezed
abstract class PetPhotoReference with _$PetPhotoReference {
  const factory PetPhotoReference({
    required String provider,
    required String bucket,
    required String objectKey,
  }) = _PetPhotoReference;
}
