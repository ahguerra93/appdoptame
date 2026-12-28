import 'dart:ui' as ui;

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../admin_image_diagnostics.dart';
import '../../domain/admin_identity_review.dart';
import '../../domain/admin_shelter_repository.dart';
import '../../domain/admin_shelter_use_cases.dart';

sealed class AdminIdentityReviewState {
  const AdminIdentityReviewState();
}

final class AdminIdentityReviewLoading extends AdminIdentityReviewState {
  const AdminIdentityReviewLoading();
}

final class AdminIdentityReviewUnavailable extends AdminIdentityReviewState {
  const AdminIdentityReviewUnavailable();
}

final class AdminIdentityReviewFailed extends AdminIdentityReviewState {
  const AdminIdentityReviewFailed();
}

enum AdminIdentityApproval { idle, saving, failed, conflict }

final class AdminIdentityReviewLoaded extends AdminIdentityReviewState {
  const AdminIdentityReviewLoaded(
    this.review, {
    this.approval = AdminIdentityApproval.idle,
  });

  final AdminIdentityReview review;
  final AdminIdentityApproval approval;

  bool get hasBothImages =>
      RepresentativeIdentityDocument.values.every(review.images.containsKey);
}

final class AdminIdentityReviewApproved extends AdminIdentityReviewState {
  const AdminIdentityReviewApproved();
}

final class AdminIdentityReviewCubit extends Cubit<AdminIdentityReviewState> {
  AdminIdentityReviewCubit(
    this._load,
    this._approve,
    this._reject,
    this._shelterId,
  ) : super(const AdminIdentityReviewLoading());

  final LoadAdminIdentityReview _load;
  final ApproveAdminIdentity _approve;
  final RejectAdminIdentity _reject;
  final String _shelterId;
  int _readId = 0;

  Future<void> load() async {
    if (state case AdminIdentityReviewLoaded(
      approval: AdminIdentityApproval.saving,
    )) {
      return;
    }
    await _read();
  }

  Future<void> _read({
    AdminIdentityApproval approval = AdminIdentityApproval.idle,
  }) async {
    if (isClosed) return;
    final readId = ++_readId;
    emit(const AdminIdentityReviewLoading());
    try {
      final review = await _load(_shelterId);
      if (isClosed || readId != _readId) return;
      if (review == null) {
        emit(const AdminIdentityReviewUnavailable());
        return;
      }

      // A successful download can still contain an invalid image.
      final images = await Future.wait(
        review.images.entries.map((entry) async {
          try {
            final codec = await ui.instantiateImageCodec(
              entry.value,
              // Specify both dimensions so a landscape image can't round
              // down to a zero-pixel height during validation.
              targetWidth: 1,
              targetHeight: 1,
            );
            try {
              final frame = await codec.getNextFrame();
              frame.image.dispose();
              logAdminImageEvent('identity document=${entry.key.name} decoded');
              return entry;
            } finally {
              codec.dispose();
            }
          } on Exception catch (error) {
            logAdminImageEvent(
              'identity document=${entry.key.name} decode failed',
              error: error,
            );
            return null;
          }
        }),
      );
      if (isClosed || readId != _readId) return;
      emit(
        AdminIdentityReviewLoaded(
          AdminIdentityReview(review.verification, {
            for (final image in images)
              if (image != null) image.key: image.value,
          }),
          approval: approval,
        ),
      );
    } on Exception catch (error) {
      if (!isClosed && readId == _readId) {
        logAdminImageEvent('identity review load failed', error: error);
        emit(const AdminIdentityReviewFailed());
      }
    }
  }

  Future<void> approve() async {
    if (await _decide(_approve.call) && !isClosed) {
      emit(const AdminIdentityReviewApproved());
    }
  }

  Future<bool> reject(String reason) {
    final explanation = reason.trim();
    if (explanation.isEmpty) return Future.value(false);
    return _decide((id) => _reject(id, explanation), requireBothImages: false);
  }

  Future<bool> _decide(
    Future<void> Function(String id) save, {
    bool requireBothImages = true,
  }) async {
    final current = state;
    if (isClosed ||
        current is! AdminIdentityReviewLoaded ||
        (requireBothImages && !current.hasBothImages) ||
        current.approval == AdminIdentityApproval.saving) {
      return false;
    }
    emit(
      AdminIdentityReviewLoaded(
        current.review,
        approval: AdminIdentityApproval.saving,
      ),
    );
    try {
      await save(current.review.verification.id);
      return !isClosed;
    } on AdminShelterReviewConflict {
      await _read(approval: AdminIdentityApproval.conflict);
    } on Exception {
      if (!isClosed) {
        emit(
          AdminIdentityReviewLoaded(
            current.review,
            approval: AdminIdentityApproval.failed,
          ),
        );
      }
    }
    return false;
  }
}
