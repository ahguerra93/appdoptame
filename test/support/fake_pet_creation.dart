import 'dart:convert';

import 'package:appdoptame/features/shelters/domain/pet_creation_repository.dart';
import 'package:appdoptame/features/shelters/domain/pet_submission.dart';
import 'package:appdoptame/features/shelters/presentation/pet_photo_picker.dart';

PetPhoto testPhoto(String id) => PetPhoto(
  id: id,
  jpeg: base64Decode(
    'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAIAAACQd1PeAAAADElEQVR4nGP4z8AAAAMBAQDJ/pLvAAAAAElFTkSuQmCC',
  ),
);

class FakePetPhotoPicker implements PetPhotoPicker {
  FakePetPhotoPicker({this.photos = const []});

  final List<PetPhoto> photos;
  final picks = <(PetPhotoSource, int)>[];

  @override
  Future<List<PetPhoto>> pick(PetPhotoSource source, int remaining) async {
    picks.add((source, remaining));
    return photos;
  }
}

class FakePetBackend implements PetCreationRepository, PetPhotoStorage {
  String? shelterId = 'approved-shelter';
  final calls = <String>[];
  final photoRows = <int, PetPhotoReference>{};
  final objects = <String>{};
  PetDetails? insertedDetails;
  bool published = false;

  Future<void> Function()? beforeCreate;
  void Function(PetPhotoReference)? beforeUpload;
  void Function(PetPhotoReference)? afterUpload;
  void Function(int)? beforeRegister;
  void Function(int)? afterRegister;
  void Function()? afterPublish;

  @override
  Future<String?> findApprovedShelter(String representativeId) async {
    calls.add('shelter:$representativeId');
    return shelterId;
  }

  @override
  Future<String> createDraft(String shelterId, PetDetails details) async {
    calls.add('draft:$shelterId');
    await beforeCreate?.call();
    insertedDetails = details;
    return 'pet-id';
  }

  @override
  PetPhotoReference referenceFor(String petId, String photoId) =>
      PetPhotoReference(
        provider: 'test-storage',
        bucket: 'test-bucket',
        objectKey: '$petId/$photoId.jpg',
      );

  @override
  Future<bool> exists(PetPhotoReference reference) async {
    calls.add('exists:${reference.objectKey}');
    return objects.contains(reference.objectKey);
  }

  @override
  Future<void> upload(PetPhotoReference reference, PetPhoto photo) async {
    calls.add('upload:${reference.objectKey}');
    beforeUpload?.call(reference);
    if (!objects.add(reference.objectKey)) throw StateError('Duplicate object');
    afterUpload?.call(reference);
  }

  @override
  Future<PetPhotoReference?> findPhoto(String petId, int sortOrder) async {
    calls.add('find:$petId:$sortOrder');
    return photoRows[sortOrder];
  }

  @override
  Future<void> registerPhoto(
    String petId,
    int sortOrder,
    PetPhotoReference reference,
  ) async {
    calls.add('register:$petId:$sortOrder');
    beforeRegister?.call(sortOrder);
    if (photoRows.containsKey(sortOrder)) throw StateError('Duplicate row');
    photoRows[sortOrder] = reference;
    afterRegister?.call(sortOrder);
  }

  @override
  Future<void> publish(String petId) async {
    calls.add('publish:$petId');
    published = true;
    afterPublish?.call();
  }
}
