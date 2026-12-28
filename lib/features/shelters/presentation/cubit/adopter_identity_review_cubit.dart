import 'dart:ui' as ui;
import 'dart:typed_data';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/adopter_identity_review.dart';

enum AdopterReviewStatus {
  loading,
  loaded,
  unavailable,
  failed,
  saving,
  saved,
  conflict,
}

final class AdopterReviewState {
  const AdopterReviewState(this.status, [this.review]);
  final AdopterReviewStatus status;
  final AdopterIdentityReview? review;
  bool get hasBoth => AdopterIdentityDocument.values.every(
    (type) => review?.images.containsKey(type) == true,
  );
}

final class AdopterIdentityReviewCubit extends Cubit<AdopterReviewState> {
  AdopterIdentityReviewCubit(this._review, this.accountId, this.requestId)
    : super(const AdopterReviewState(AdopterReviewStatus.loading));
  final ReviewAdopterIdentity _review;
  final String accountId, requestId;
  int _generation = 0;

  Future<void> load() async {
    if (state.status == AdopterReviewStatus.saving || isClosed) return;
    final generation = ++_generation;
    emit(const AdopterReviewState(AdopterReviewStatus.loading));
    try {
      final result = await _review.load(accountId, requestId);
      if (isClosed || generation != _generation) return;
      if (result == null) {
        emit(const AdopterReviewState(AdopterReviewStatus.unavailable));
        return;
      }
      final images = <AdopterIdentityDocument, Uint8List>{};
      for (final entry in result.images.entries) {
        try {
          final codec = await ui.instantiateImageCodec(
            entry.value,
            targetWidth: 1,
            targetHeight: 1,
          );
          final frame = await codec.getNextFrame();
          frame.image.dispose();
          codec.dispose();
          images[entry.key] = entry.value;
        } on Exception {
          continue;
        }
      }
      if (!isClosed && generation == _generation) {
        emit(
          AdopterReviewState(
            AdopterReviewStatus.loaded,
            AdopterIdentityReview(result.attemptId, images),
          ),
        );
      }
    } on Exception {
      if (!isClosed && generation == _generation) {
        emit(const AdopterReviewState(AdopterReviewStatus.failed));
      }
    }
  }

  Future<void> decide({required bool approved, String? reason}) async {
    final current = state;
    final review = current.review;
    if (isClosed ||
        current.status == AdopterReviewStatus.saving ||
        review == null ||
        (approved && !current.hasBoth) ||
        (!approved && (reason?.trim().isEmpty ?? true))) {
      return;
    }
    emit(AdopterReviewState(AdopterReviewStatus.saving, review));
    try {
      await _review.decide(
        accountId,
        requestId,
        review.attemptId,
        approved: approved,
        reason: reason?.trim(),
      );
      if (!isClosed) emit(const AdopterReviewState(AdopterReviewStatus.saved));
    } on AdopterIdentityConflict {
      if (!isClosed) {
        emit(const AdopterReviewState(AdopterReviewStatus.conflict));
      }
    } on Exception {
      if (!isClosed) {
        emit(AdopterReviewState(AdopterReviewStatus.failed, review));
      }
    }
  }
}
