import 'package:flutter_bloc/flutter_bloc.dart';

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
  });

  final AdminShelterDetails shelter;
  final AdminShelterApproval approval;
}

enum AdminShelterApproval { idle, saving, saved, conflict, failed }

final class AdminShelterDetailNotFound extends AdminShelterDetailState {
  const AdminShelterDetailNotFound();
}

final class AdminShelterDetailFailed extends AdminShelterDetailState {
  const AdminShelterDetailFailed();
}

final class AdminShelterDetailCubit extends Cubit<AdminShelterDetailState> {
  AdminShelterDetailCubit(this._find, this._approve, this._shelterId)
    : super(const AdminShelterDetailLoading());

  final FindAdminShelterRequest _find;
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
      emit(
        shelter == null
            ? const AdminShelterDetailNotFound()
            : AdminShelterDetailLoaded(shelter, approval: approval),
      );
    } on Exception {
      if (!isClosed && readId == _readId) {
        emit(const AdminShelterDetailFailed());
      }
    }
  }

  Future<void> approve() async {
    final current = state;
    if (isClosed ||
        current is! AdminShelterDetailLoaded ||
        current.approval == AdminShelterApproval.saving ||
        current.approval == AdminShelterApproval.saved ||
        current.shelter.request.status != AdminShelterStatus.pending ||
        current.shelter.verificationStatus !=
            RepresentativeVerificationStatus.approved) {
      return;
    }

    final shelter = current.shelter;
    emit(
      AdminShelterDetailLoaded(shelter, approval: AdminShelterApproval.saving),
    );
    try {
      await _approve(_shelterId);
      if (!isClosed) {
        emit(
          AdminShelterDetailLoaded(
            shelter,
            approval: AdminShelterApproval.saved,
          ),
        );
      }
    } on AdminShelterReviewConflict {
      await _read(approval: AdminShelterApproval.conflict);
    } on Exception {
      if (!isClosed) {
        emit(
          AdminShelterDetailLoaded(
            shelter,
            approval: AdminShelterApproval.failed,
          ),
        );
      }
    }
  }
}
