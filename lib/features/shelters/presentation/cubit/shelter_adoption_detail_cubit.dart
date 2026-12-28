import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../common/domain/adoption_status.dart';
import '../../domain/shelter_adoption.dart';
import '../../domain/shelter_adoption_repository.dart';
import '../../domain/shelter_adoption_use_cases.dart';

enum ShelterAdoptionDetailStatus {
  loading,
  loaded,
  unavailable,
  notFound,
  failed,
}

enum ShelterAdoptionSaveStatus { idle, saving, saved, conflicted, failed }

final class ShelterAdoptionDetailState {
  const ShelterAdoptionDetailState({
    this.status = ShelterAdoptionDetailStatus.loading,
    this.adoption,
    this.saveStatus = ShelterAdoptionSaveStatus.idle,
  });

  final ShelterAdoptionDetailStatus status;
  final ShelterAdoption? adoption;
  final ShelterAdoptionSaveStatus saveStatus;
}

final class ShelterAdoptionDetailCubit
    extends Cubit<ShelterAdoptionDetailState> {
  ShelterAdoptionDetailCubit(
    this._find,
    this._decide,
    this._accountId,
    this._requestId,
  ) : super(const ShelterAdoptionDetailState());

  final FindShelterAdoption _find;
  final DecideShelterAdoption _decide;
  final String _accountId;
  final String _requestId;

  int _readId = 0;

  Future<void> load() async {
    if (state.saveStatus != ShelterAdoptionSaveStatus.saving) await _load();
  }

  Future<void> _load({bool afterConflict = false, bool afterFailure = false}) async {
    if (isClosed) return;
    final readId = ++_readId;
    emit(const ShelterAdoptionDetailState());
    try {
      final result = await _find(_accountId, _requestId);
      if (isClosed || readId != _readId) return;
      emit(switch (result) {
        ShelterAdoptionFound(:final adoption) => ShelterAdoptionDetailState(
          status: ShelterAdoptionDetailStatus.loaded,
          adoption: adoption,
          saveStatus: afterConflict
              ? ShelterAdoptionSaveStatus.conflicted
              : afterFailure ? ShelterAdoptionSaveStatus.failed : ShelterAdoptionSaveStatus.idle,
        ),
        ShelterAdoptionNotFound() => const ShelterAdoptionDetailState(
          status: ShelterAdoptionDetailStatus.notFound,
        ),
        ShelterAdoptionAccessUnavailable() => const ShelterAdoptionDetailState(
          status: ShelterAdoptionDetailStatus.unavailable,
        ),
      });
    } on Exception {
      if (isClosed || readId != _readId) return;
      emit(
        const ShelterAdoptionDetailState(
          status: ShelterAdoptionDetailStatus.failed,
        ),
      );
    }
  }

  Future<void> decide(
    ShelterAdoptionDecision decision, {
    String? reason,
    bool identityRelated = false,
  }) async {
    if (decision == ShelterAdoptionDecision.reject &&
        (reason == null || reason.trim().isEmpty))
      return;
    final adoption = state.adoption;
    if (isClosed ||
        adoption == null ||
        state.saveStatus == ShelterAdoptionSaveStatus.saving ||
        state.saveStatus == ShelterAdoptionSaveStatus.saved) {
      return;
    }
    final expectedStatus = switch (decision) {
      ShelterAdoptionDecision.approve ||
      ShelterAdoptionDecision.reject => AdoptionStatus.pending,
      ShelterAdoptionDecision.complete => AdoptionStatus.inProgress,
    };
    if (adoption.status != expectedStatus) return;
    emit(
      ShelterAdoptionDetailState(
        status: ShelterAdoptionDetailStatus.loaded,
        adoption: adoption,
        saveStatus: ShelterAdoptionSaveStatus.saving,
      ),
    );
    try {
      await _decide(
        _requestId,
        decision,
        reason: reason?.trim(),
        identityRelated: identityRelated,
      );
      if (isClosed) return;
      emit(
        ShelterAdoptionDetailState(
          status: ShelterAdoptionDetailStatus.loaded,
          adoption: adoption,
          saveStatus: ShelterAdoptionSaveStatus.saved,
        ),
      );
    } on ShelterAdoptionConflict {
      await _load(afterConflict: true);
    } on Exception {
      await _load(afterFailure: true);
    }
  }
}
