import 'package:flutter_bloc/flutter_bloc.dart';

import '../../admin_image_diagnostics.dart';
import '../../domain/admin_shelter_repository.dart';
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
    this.approval = AdminShelterApproval.idle,
    this.photos,
    this.photoLoadFailed = false,
  });

  final AdminShelterDetails shelter;
  final AdminShelterApproval approval;
  final List<AdminShelterPhoto>? photos;
  final bool photoLoadFailed;

  bool get hasAvailablePhoto =>
      photos?.any((photo) => photo.url != null) == true;

  bool get canApprove =>
      shelter.request.status == AdminShelterStatus.pending &&
      shelter.verificationStatus == RepresentativeVerificationStatus.approved &&
      hasAvailablePhoto &&
      approval != AdminShelterApproval.saving &&
      approval != AdminShelterApproval.saved;

  AdminShelterDetailLoaded withApproval(AdminShelterApproval approval) =>
      AdminShelterDetailLoaded(
        shelter,
        approval: approval,
        photos: photos,
        photoLoadFailed: photoLoadFailed,
      );
}

enum AdminShelterApproval { idle, saving, saved, conflict, failed }

final class AdminShelterDetailNotFound extends AdminShelterDetailState {
  const AdminShelterDetailNotFound();
}

final class AdminShelterDetailFailed extends AdminShelterDetailState {
  const AdminShelterDetailFailed();
}

final class AdminShelterDetailCubit extends Cubit<AdminShelterDetailState> {
  AdminShelterDetailCubit(
    this._find,
    this._loadPhotos,
    this._approve,
    this._shelterId,
  ) : super(const AdminShelterDetailLoading());

  final FindAdminShelterRequest _find;
  final LoadAdminShelterPhotos _loadPhotos;
  final ApproveAdminShelterRequest _approve;
  final String _shelterId;
  int _readId = 0;

  Future<void> refresh() async {
    if (state case AdminShelterDetailLoaded(
      approval: AdminShelterApproval.saving || AdminShelterApproval.saved,
    )) {
      return;
    }
    await _read();
  }

  Future<void> _read({
    AdminShelterApproval approval = AdminShelterApproval.idle,
  }) async {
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
      final detail = AdminShelterDetailLoaded(shelter, approval: approval);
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
    if (current is! AdminShelterDetailLoaded ||
        current.approval == AdminShelterApproval.saving ||
        current.approval == AdminShelterApproval.saved) {
      return;
    }
    final loading = AdminShelterDetailLoaded(
      current.shelter,
      approval: current.approval,
    );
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
            approval: loading.approval,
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
            approval: loading.approval,
            photos: const [],
            photoLoadFailed: true,
          ),
        );
      }
    }
  }

  Future<void> approve() async {
    final current = state;
    if (isClosed ||
        current is! AdminShelterDetailLoaded ||
        !current.canApprove) {
      return;
    }

    emit(current.withApproval(AdminShelterApproval.saving));
    try {
      await _approve(_shelterId);
      if (!isClosed) {
        emit(current.withApproval(AdminShelterApproval.saved));
      }
    } on AdminShelterReviewConflict {
      await _read(approval: AdminShelterApproval.conflict);
    } on Exception {
      if (!isClosed) {
        emit(current.withApproval(AdminShelterApproval.failed));
      }
    }
  }
}
