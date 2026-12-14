import 'package:flutter_image_compress/flutter_image_compress.dart';
import 'package:image_picker/image_picker.dart';
import 'package:uuid/uuid.dart';

import '../domain/pet_submission.dart';

enum PetPhotoSource { camera, gallery }

abstract interface class PetPhotoPicker {
  Future<List<PetPhoto>> pick(PetPhotoSource source, int remaining);
}

final class DevicePetPhotoPicker implements PetPhotoPicker {
  DevicePetPhotoPicker(this._picker);

  final ImagePicker _picker;

  @override
  Future<List<PetPhoto>> pick(PetPhotoSource source, int remaining) async {
    const dimension = 2048.0;
    final List<XFile> files;
    if (source == PetPhotoSource.camera) {
      final file = await _picker.pickImage(
        source: ImageSource.camera,
        maxWidth: dimension,
        maxHeight: dimension,
        requestFullMetadata: false,
      );
      files = [?file];
    } else {
      files = await _picker.pickMultiImage(
        limit: remaining,
        maxWidth: dimension,
        maxHeight: dimension,
        requestFullMetadata: false,
      );
    }

    final photos = <PetPhoto>[];
    for (final file in files.take(remaining)) {
      final jpeg = await FlutterImageCompress.compressWithList(
        await file.readAsBytes(),
        minWidth: 1600,
        minHeight: 1600,
        quality: 82,
        format: CompressFormat.jpeg,
        keepExif: false,
      );
      if (jpeg.isEmpty || jpeg.length > PetPhoto.maxBytes) {
        throw const FormatException('Invalid compressed photo');
      }
      photos.add(PetPhoto(id: const Uuid().v4(), jpeg: jpeg));
    }
    return photos;
  }
}
