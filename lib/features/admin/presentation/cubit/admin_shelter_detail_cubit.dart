import 'package:flutter_bloc/flutter_bloc.dart';

import '../../admin_image_diagnostics.dart';
import '../../domain/admin_shelter_request.dart';
import '../../domain/admin_shelter_use_cases.dart';

sealed class AdminShelterDetailState {
  const AdminShelterDetailState();
}

final class AdminShelterDetailLoading extends AdminShelterDetailState {
  const AdminShelterDetailLoading();
}

final class AdminShelterDetailLoaded extends AdminShelterDetailState {
  const AdminShelterDetailLoaded(
    this.shelter, {
    this.photos,
    this.photoLoadFailed = false,
  });

  final AdminShelterDetails shelter;
  final List<AdminShelterPhoto>? photos;
  final bool photoLoadFailed;
}

final class AdminShelterDetailNotFound extends AdminShelterDetailState {
  const AdminShelterDetailNotFound();
}

final class AdminShelterDetailFailed extends AdminShelterDetailState {
  const AdminShelterDetailFailed();
}

final class AdminShelterDetailCubit extends Cubit<AdminShelterDetailState> {
  AdminShelterDetailCubit(this._find, this._loadPhotos, this._shelterId)
    : super(const AdminShelterDetailLoading());

  final FindAdminShelterRequest _find;
  final LoadAdminShelterPhotos _loadPhotos;
  final String _shelterId;
  int _readId = 0;

  Future<void> refresh() async {
    if (isClosed) return;
    final readId = ++_readId;
    emit(const AdminShelterDetailLoading());
    try {
      final shelter = await _find(_shelterId);
      if (isClosed || readId != _readId) return;
      if (shelter == null) {
        emit(const AdminShelterDetailNotFound());
        return;
      }
      final detail = AdminShelterDetailLoaded(shelter);
      emit(detail);
      await _readPhotos(detail);
    } on Exception {
      if (!isClosed && readId == _readId) {
        emit(const AdminShelterDetailFailed());
      }
    }
  }

  Future<void> retryPhotos() async {
    final current = state;
    if (current is! AdminShelterDetailLoaded) return;
    final loading = AdminShelterDetailLoaded(current.shelter);
    emit(loading);
    await _readPhotos(loading);
  }

  Future<void> _readPhotos(AdminShelterDetailLoaded loading) async {
    try {
      final photos = await _loadPhotos(_shelterId);
      if (!isClosed && identical(state, loading)) {
        emit(
          AdminShelterDetailLoaded(
            loading.shelter,
            photos: photos,
            photoLoadFailed: photos.any((photo) => photo.url == null),
          ),
        );
      }
    } on Exception catch (error) {
      if (!isClosed && identical(state, loading)) {
        logAdminImageEvent('shelter photos load failed', error: error);
        emit(
          AdminShelterDetailLoaded(
            loading.shelter,
            photos: const [],
            photoLoadFailed: true,
          ),
        );
      }
    }
  }
}
