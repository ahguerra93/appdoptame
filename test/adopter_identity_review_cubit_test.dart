import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:appdoptame/features/shelters/domain/adopter_identity_review.dart';
import 'package:appdoptame/features/shelters/presentation/cubit/adopter_identity_review_cubit.dart';

class FakeReview implements AdopterIdentityReviewRepository {
  AdopterIdentityReview? result = const AdopterIdentityReview('attempt', {});
  String? reason;
  bool? approved;
  bool conflict = false;
  @override
  Future<AdopterIdentityReview?> load(
    String accountId,
    String requestId,
  ) async => result;
  @override
  Future<void> decide(
    String accountId,
    String requestId,
    String attemptId, {
    required bool approved,
    String? reason,
  }) async {
    if (conflict) throw const AdopterIdentityConflict();
    this.approved = approved;
    this.reason = reason;
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  test('requires correction reason and trims it before submission', () async {
    final repository = FakeReview();
    final cubit = AdopterIdentityReviewCubit(
      ReviewAdopterIdentity(repository),
      'account',
      'request',
    );
    await cubit.load();
    await cubit.decide(approved: false, reason: '  ');
    expect(repository.approved, isNull);
    await cubit.decide(approved: false, reason: '  Foto borrosa  ');
    expect(repository.reason, 'Foto borrosa');
    expect(cubit.state.status, AdopterReviewStatus.saved);
    await cubit.close();
  });
  test('unavailable and conflict discard review data', () async {
    final repository = FakeReview()..result = null;
    final cubit = AdopterIdentityReviewCubit(
      ReviewAdopterIdentity(repository),
      'account',
      'request',
    );
    await cubit.load();
    expect(cubit.state.status, AdopterReviewStatus.unavailable);
    repository.result = AdopterIdentityReview('attempt', {
      AdopterIdentityDocument.photoWithId: Uint8List.fromList([1]),
    });
    await cubit.load();
    expect(cubit.state.hasBoth, isFalse);
    await cubit.decide(approved: true);
    expect(repository.approved, isNull);
    repository.conflict = true;
    await cubit.decide(approved: false, reason: 'Corregir');
    expect(cubit.state.status, AdopterReviewStatus.conflict);
    expect(cubit.state.review, isNull);
    await cubit.close();
  });
}
