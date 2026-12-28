import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/load_shelter_registration_readiness.dart';
import '../../domain/pet_submission.dart';
import '../../domain/shelter_identity_verification.dart';
import '../../domain/shelter_registration_readiness.dart';

enum ShelterIdentityPhase {
  loading,
  loadFailed,
  unavailable,
  editing,
  picking,
  pickFailed,
  submitting,
  submitFailed,
  review,
  submitted,
}

final class ShelterIdentityState {
  const ShelterIdentityState(
    this.phase, {
    this.status,
    this.saved = const {},
    this.selected = const {},
  });

  final ShelterIdentityPhase phase;
  final ShelterIdentityStatus? status;
  final Set<ShelterIdentityDocument> saved;
  final Set<ShelterIdentityDocument> selected;

  bool get busy =>
      phase == ShelterIdentityPhase.picking ||
      phase == ShelterIdentityPhase.submitting;

  bool get canPick =>
      phase == ShelterIdentityPhase.editing ||
      phase == ShelterIdentityPhase.pickFailed;

  bool get canSubmit =>
      (canPick || phase == ShelterIdentityPhase.submitFailed) &&
      ShelterIdentityDocument.values.every(
        (document) => saved.contains(document) || selected.contains(document),
      );
}

final class ShelterIdentityCubit extends Cubit<ShelterIdentityState> {
  ShelterIdentityCubit(
    this.accountId,
    this._readiness,
    this._verify,
    this._shelterId,
  ) : super(const ShelterIdentityState(ShelterIdentityPhase.loading));

  final String accountId;
  final LoadShelterRegistrationReadiness _readiness;
  final VerifyShelterIdentity _verify;

  String? _shelterId;
  String? _verificationId;
  ShelterIdentityStatus? _status;
  final _saved = <ShelterIdentityDocument>{};
  final _selected = <ShelterIdentityDocument, PetPhoto>{};
  bool _loading = false;

  Future<void> load() async {
    if (isClosed || _loading) return;
    _loading = true;
    _emit(ShelterIdentityPhase.loading);
    try {
      final readiness = await _readiness(shelterId: _shelterId);
      if (isClosed) return;
      final shelterId = readiness.shelterId;
      if (shelterId == null ||
          (_shelterId != null && _shelterId != shelterId) ||
          (readiness.shelterStatus != ShelterRegistrationStatus.pending &&
              readiness.shelterStatus != ShelterRegistrationStatus.approved)) {
        _emit(ShelterIdentityPhase.unavailable);
        return;
      }
      _shelterId = shelterId;
      final attempt = await _verify.start(accountId, shelterId);
      if (isClosed) return;
      _verificationId = attempt.id;
      _status = attempt.status;
      _saved.addAll(attempt.documents);
      _emit(switch (attempt.status) {
        ShelterIdentityStatus.draft => ShelterIdentityPhase.editing,
        ShelterIdentityStatus.pending ||
        ShelterIdentityStatus.approved => ShelterIdentityPhase.review,
        ShelterIdentityStatus.rejected => ShelterIdentityPhase.loadFailed,
      });
    } on Exception {
      _emit(ShelterIdentityPhase.loadFailed);
    } finally {
      _loading = false;
    }
  }

  Future<void> pick(
    ShelterIdentityDocument document,
    Future<PetPhoto?> Function() pickPhoto,
  ) async {
    if (isClosed || !state.canPick || _saved.contains(document)) return;
    _emit(ShelterIdentityPhase.picking);
    try {
      final photo = await pickPhoto();
      if (isClosed) return;
      if (photo != null) _selected[document] = photo;
      _emit(ShelterIdentityPhase.editing);
    } on Exception {
      _emit(ShelterIdentityPhase.pickFailed);
    }
  }

  Future<void> submit() async {
    final shelterId = _shelterId;
    final verificationId = _verificationId;
    if (isClosed ||
        !state.canSubmit ||
        shelterId == null ||
        verificationId == null) {
      return;
    }

    _emit(ShelterIdentityPhase.submitting);
    try {
      for (final document in ShelterIdentityDocument.values) {
        if (_saved.contains(document)) continue;
        await _verify.attach(
          accountId,
          verificationId,
          document,
          _selected[document]!,
        );
        if (isClosed) return;
        _saved.add(document);
        _selected.remove(document);
        _emit(ShelterIdentityPhase.submitting);
      }
      final status = await _verify.submit(accountId, shelterId, verificationId);
      if (isClosed) return;
      if (status != ShelterIdentityStatus.pending &&
          status != ShelterIdentityStatus.approved) {
        _emit(ShelterIdentityPhase.submitFailed);
        return;
      }
      _status = status;
      _emit(ShelterIdentityPhase.submitted);
    } on Exception {
      _emit(ShelterIdentityPhase.submitFailed);
    }
  }

  void _emit(ShelterIdentityPhase phase) {
    if (isClosed) return;
    emit(
      ShelterIdentityState(
        phase,
        status: _status,
        saved: Set.unmodifiable(_saved),
        selected: Set.unmodifiable(_selected.keys),
      ),
    );
  }
}
