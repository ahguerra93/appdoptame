import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/load_shelter_registration_readiness.dart';
import '../../domain/pet_submission.dart';
import '../../domain/shelter_registration.dart';
import '../../domain/shelter_registration_readiness.dart';
import '../../domain/shelter_registration_repository.dart';
import '../../domain/shelter_registration_use_cases.dart';

enum ShelterDataStatus {
  loading,
  loadFailed,
  editing,
  savingDetails,
  savingPhotos,
  removingPhoto,
  saveFailed,
  photosFailed,
  photoLimitReached,
  removalFailed,
  resumeSubmission,
  saved,
}

final class ShelterDataState {
  const ShelterDataState(
    this.status, {
    this.registration,
    this.photos = const [],
    this.selected = const [],
    this.photosCompleted,
    this.registrationComplete = false,
  });

  final ShelterDataStatus status;
  final ShelterRegistration? registration;
  final List<ShelterRegistrationPhoto> photos;
  final List<PetPhoto> selected;
  final bool? photosCompleted;
  final bool registrationComplete;

  bool get busy => switch (status) {
    ShelterDataStatus.savingDetails ||
    ShelterDataStatus.savingPhotos ||
    ShelterDataStatus.removingPhoto => true,
    _ => false,
  };

  bool get retrying => switch (status) {
    ShelterDataStatus.photosFailed ||
    ShelterDataStatus.photoLimitReached ||
    ShelterDataStatus.removalFailed ||
    ShelterDataStatus.resumeSubmission => true,
    _ => false,
  };

  int get remainingPhotos =>
      (PetPhoto.maxCount -
              photos.length -
              selected
                  .where(
                    (photo) => !photos.any(
                      (saved) =>
                          saved.objectKey ==
                          '${registration?.id}/${photo.id}.jpg',
                    ),
                  )
                  .length)
          .clamp(0, PetPhoto.maxCount);
}

final class ShelterDataCubit extends Cubit<ShelterDataState> {
  ShelterDataCubit(
    this.accountId,
    this._load,
    this._save,
    this._photos,
    this._readiness,
    this._shelterId,
  ) : super(const ShelterDataState(ShelterDataStatus.loading));

  final String accountId;
  final LoadShelterRegistration _load;
  final SaveShelterRegistration _save;
  final ManageShelterRegistrationPhotos _photos;
  final LoadShelterRegistrationReadiness _readiness;
  final String? _shelterId;

  ShelterRegistration? _registration;
  ShelterRegistrationDetails? _detailsToSave;
  List<ShelterRegistrationPhoto> _savedPhotos = [];
  final _selected = <PetPhoto>[];
  String? _attemptedPhotoId;
  String? _removalKey;
  bool _loading = false;
  bool _submitting = false;
  bool _photosOnly = false;
  bool? _photosCompleted;
  bool _registrationComplete = false;

  void _emitStatus(ShelterDataStatus status) {
    if (isClosed) return;
    emit(
      ShelterDataState(
        status,
        registration: _registration,
        photos: List.unmodifiable(_savedPhotos),
        selected: List.unmodifiable(_selected),
        photosCompleted: _photosCompleted,
        registrationComplete: _registrationComplete,
      ),
    );
  }

  Future<void> load() async {
    if (isClosed || _loading) return;
    _loading = true;
    _emitStatus(ShelterDataStatus.loading);
    try {
      final loaded = await _load(accountId, shelterId: _shelterId);
      if (isClosed) return;
      _registration = loaded.registration;
      _savedPhotos = loaded.photos;
      await _refreshReadiness();
      _emitStatus(ShelterDataStatus.editing);
    } on Exception {
      _emitStatus(ShelterDataStatus.loadFailed);
    } finally {
      _loading = false;
    }
  }

  void addPhotos(List<PetPhoto> photos) {
    if (isClosed || state.busy || state.retrying) return;
    _selected.addAll(photos.take(state.remainingPhotos));
    _emitStatus(ShelterDataStatus.editing);
  }

  Future<void> submit(ShelterRegistrationDetails details) async {
    if (isClosed || state.busy || state.retrying || _submitting) {
      return;
    }
    _photosOnly = false;
    _detailsToSave = details.copyWith(
      postalCode: _registration?.details.postalCode,
    );
    _submitting = true;
    await _resumeSubmission();
  }

  Future<void> submitPhotos() async {
    if (isClosed ||
        state.busy ||
        state.retrying ||
        _submitting ||
        (_registration == null ||
            _registration?.status == ShelterRegistrationStatus.rejected) ||
        (_selected.isEmpty && _photosCompleted != true)) {
      return;
    }
    _photosOnly = true;
    _submitting = true;
    await _resumeSubmission();
  }

  Future<void> retry() async {
    if (isClosed || state.busy || !state.retrying) return;
    final removalKey = _removalKey;
    if (removalKey != null) {
      await _remove(removalKey);
    } else if (_submitting) {
      await _resumeSubmission();
    }
  }

  Future<void> removeSelected(PetPhoto photo) async {
    if (isClosed || state.busy || _removalKey != null) return;
    if (_attemptedPhotoId == photo.id && _registration != null) {
      await _remove('${_registration!.id}/${photo.id}.jpg');
    } else {
      _selected.remove(photo);
      _emitStatus(_statusAfterRemoval());
    }
  }

  Future<void> removeSaved(ShelterRegistrationPhoto photo) async {
    if (isClosed ||
        state.busy ||
        _removalKey != null ||
        (_registration == null ||
            _registration?.status == ShelterRegistrationStatus.rejected)) {
      return;
    }
    await _remove(photo.objectKey);
  }

  ShelterDataStatus _statusAfterRemoval() {
    if (!_submitting) return ShelterDataStatus.editing;
    return _selected.isEmpty
        ? ShelterDataStatus.resumeSubmission
        : ShelterDataStatus.photosFailed;
  }

  Future<void> _remove(String objectKey) async {
    final id = _registration!.id;
    _removalKey = objectKey;
    _emitStatus(ShelterDataStatus.removingPhoto);
    try {
      _savedPhotos = await _photos.remove(accountId, id, objectKey);
      if (isClosed) return;
      _selected.removeWhere((photo) => objectKey == '$id/${photo.id}.jpg');
      if (objectKey == '$id/$_attemptedPhotoId.jpg') _attemptedPhotoId = null;
      await _refreshReadiness();
      _removalKey = null;
      _emitStatus(_statusAfterRemoval());
    } on Exception {
      _emitStatus(ShelterDataStatus.removalFailed);
    }
  }

  Future<void> _resumeSubmission() async {
    try {
      if (_detailsToSave case final details?) {
        _emitStatus(ShelterDataStatus.savingDetails);
        final saved = await _save(accountId, _registration, details);
        if (isClosed) return;
        if (saved.status == ShelterRegistrationStatus.rejected) {
          _savedPhotos = await _photos.list(accountId, saved.id);
          if (isClosed) return;
          _registration = saved;
          _submitting = false;
          _detailsToSave = null;
          _emitStatus(ShelterDataStatus.editing);
          return;
        }
        _registration = saved;
        _detailsToSave = null;
      }

      if (_detailsToSave == null && _selected.isEmpty && !_photosOnly) {
        await _refreshReadiness();
        _submitting = false;
        _emitStatus(ShelterDataStatus.saved);
        return;
      }
      _emitStatus(ShelterDataStatus.savingPhotos);
      while (_selected.isNotEmpty && !isClosed) {
        final photo = _selected.first;
        _attemptedPhotoId = photo.id;
        _savedPhotos = await _photos.attach(
          accountId,
          _registration!.id,
          photo,
        );
        _selected.removeAt(0);
        _attemptedPhotoId = null;
        if (_selected.isNotEmpty) await _refreshReadiness();
        _emitStatus(ShelterDataStatus.savingPhotos);
      }
      if (isClosed) return;
      await _refreshReadiness();
      _submitting = false;
      _emitStatus(
        _photosCompleted == true
            ? ShelterDataStatus.saved
            : ShelterDataStatus.editing,
      );
    } on ShelterPhotoLimitReached {
      if (isClosed) return;
      try {
        _savedPhotos = await _photos.list(accountId, _registration!.id);
      } on Exception {
        // Keep the current previews if the refresh also fails.
      }
      _emitStatus(ShelterDataStatus.photoLimitReached);
    } on Exception {
      final detailsFailed = _detailsToSave != null;
      if (detailsFailed) _submitting = false;
      _emitStatus(
        detailsFailed
            ? ShelterDataStatus.saveFailed
            : ShelterDataStatus.photosFailed,
      );
    }
  }

  Future<void> _refreshReadiness() async {
    if (isClosed) return;
    final id = _registration?.id;
    if (id == null) return;
    final readiness = await _readiness(shelterId: id);
    if (readiness.shelterId != id) {
      throw const FormatException('Shelter readiness scope changed');
    }
    _photosCompleted = readiness.shelterPhotosCompleted;
    _registrationComplete = readiness.registrationComplete;
  }
}
