import 'dart:typed_data';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../common/domain/adoption_status.dart';
import '../../domain/adoption_identity_verification.dart';
import '../../domain/adoption_request_readiness.dart';
import '../../domain/load_adoption_request_readiness.dart';

enum AdoptionIdentityPhase {
  loading,
  loadFailed,
  unavailable,
  profileIncomplete,
  correction,
  editing,
  picking,
  pickFailed,
  submitting,
  submitFailed,
  review,
  status,
  submitted,
}

final class AdoptionIdentityState {
  const AdoptionIdentityState(
    this.phase, {
    this.saved = const {},
    this.selected = const {},
    this.rejectionReason,
  });

  final AdoptionIdentityPhase phase;
  final Set<AdoptionIdentityDocument> saved;
  final Set<AdoptionIdentityDocument> selected;
  final String? rejectionReason;

  bool get busy =>
      phase == AdoptionIdentityPhase.picking ||
      phase == AdoptionIdentityPhase.submitting;

  bool get canPick =>
      phase == AdoptionIdentityPhase.editing ||
      phase == AdoptionIdentityPhase.pickFailed;

  bool get canSubmit =>
      (canPick || phase == AdoptionIdentityPhase.submitFailed) &&
      AdoptionIdentityDocument.values.every(
        (document) => saved.contains(document) || selected.contains(document),
      );
}

final class AdoptionIdentityCubit extends Cubit<AdoptionIdentityState> {
  AdoptionIdentityCubit(this._scope, this._loadReadiness, this._verify)
    : super(const AdoptionIdentityState(AdoptionIdentityPhase.loading));

  final AdoptionIdentityScope _scope;
  final LoadAdoptionRequestReadiness _loadReadiness;
  final VerifyAdoptionIdentity _verify;
  final _saved = <AdoptionIdentityDocument>{};
  final _selected = <AdoptionIdentityDocument, Uint8List>{};
  String? _attemptId;
  bool _loading = false;

  Future<void> load() => _load();
  Future<void> correct() => _load(correcting: true);

  Future<void> _load({bool correcting = false}) async {
    if (isClosed || _loading || state.busy) return;

    _loading = true;
    _emit(AdoptionIdentityPhase.loading);
    try {
      final readiness = await _readiness();
      if (isClosed || !_canCapture(readiness, correcting: correcting)) return;

      final attempt = await _verify.start(_scope);
      if (isClosed) return;

      _attemptId = attempt.id;
      _saved
        ..clear()
        ..addAll(attempt.saved);
      _selected.clear();
      _emit(switch (attempt.status) {
        AdoptionIdentityStatus.draft => AdoptionIdentityPhase.editing,
        AdoptionIdentityStatus.pending => AdoptionIdentityPhase.review,
        AdoptionIdentityStatus.approved => AdoptionIdentityPhase.status,
        AdoptionIdentityStatus.rejected => AdoptionIdentityPhase.correction,
      }, reason: attempt.rejectionReason);
    } on Exception {
      _emit(AdoptionIdentityPhase.loadFailed);
    } finally {
      _loading = false;
    }
  }

  Future<void> pick(
    AdoptionIdentityDocument document,
    Future<Uint8List?> Function() pickPhoto,
  ) async {
    if (isClosed || !state.canPick || _saved.contains(document)) return;

    _emit(AdoptionIdentityPhase.picking);
    try {
      final jpeg = await pickPhoto();
      if (isClosed) return;

      if (jpeg != null) _selected[document] = jpeg;
      _emit(AdoptionIdentityPhase.editing);
    } on Exception {
      _emit(AdoptionIdentityPhase.pickFailed);
    }
  }

  Future<void> submit() async {
    final attemptId = _attemptId;
    if (isClosed || !state.canSubmit || attemptId == null) return;

    _emit(AdoptionIdentityPhase.submitting);
    try {
      final readiness = await _readiness();
      if (isClosed || !_canCapture(readiness)) return;

      for (final document in AdoptionIdentityDocument.values) {
        if (_saved.contains(document)) continue;

        await _verify.attach(_scope, attemptId, document, _selected[document]!);
        if (isClosed) return;

        _saved.add(document);
        _selected.remove(document);
        _emit(AdoptionIdentityPhase.submitting);
      }
      final attempt = await _verify.submit(_scope, attemptId);
      _emit(switch (attempt.status) {
        AdoptionIdentityStatus.pending ||
        AdoptionIdentityStatus.approved => AdoptionIdentityPhase.submitted,
        _ => AdoptionIdentityPhase.submitFailed,
      });
    } on Exception {
      _emit(AdoptionIdentityPhase.submitFailed);
    }
  }

  Future<AdoptionRequestReadiness> _readiness() => _loadReadiness(
    accountId: _scope.accountId,
    petId: _scope.petId,
    requestId: _scope.requestId,
  );

  bool _canCapture(
    AdoptionRequestReadiness readiness, {
    bool correcting = false,
  }) {
    if (readiness.requestId != _scope.requestId ||
        readiness.requestStatus == null) {
      _emit(AdoptionIdentityPhase.unavailable);
    } else if (readiness.requestStatus != AdoptionStatus.awaitingVerification ||
        readiness.identityVerified) {
      _emit(AdoptionIdentityPhase.status);
    } else if (readiness.identityStatus != AdoptionIdentityStatus.rejected &&
        (readiness.identitySubmitted ||
            readiness.identityStatus == AdoptionIdentityStatus.pending)) {
      _emit(AdoptionIdentityPhase.review);
    } else if (!readiness.profileCompleted) {
      _emit(AdoptionIdentityPhase.profileIncomplete);
    } else if (readiness.identityStatus == AdoptionIdentityStatus.rejected) {
      if (correcting) return true;

      _emit(
        AdoptionIdentityPhase.correction,
        reason: readiness.identityRejectionReason,
      );
    } else {
      return true;
    }
    return false;
  }

  void _emit(AdoptionIdentityPhase phase, {String? reason}) {
    if (isClosed) return;
    if (phase == AdoptionIdentityPhase.unavailable ||
        phase == AdoptionIdentityPhase.profileIncomplete ||
        phase == AdoptionIdentityPhase.correction ||
        phase == AdoptionIdentityPhase.review ||
        phase == AdoptionIdentityPhase.status ||
        phase == AdoptionIdentityPhase.submitted) {
      _selected.clear();
    }

    emit(
      AdoptionIdentityState(
        phase,
        saved: Set.unmodifiable(_saved),
        selected: Set.unmodifiable(_selected.keys),
        rejectionReason: reason,
      ),
    );
  }
}
