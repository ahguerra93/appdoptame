import 'dart:typed_data';

enum AdopterIdentityDocument { photoWithId, officialId }

final class AdopterIdentityReview {
  const AdopterIdentityReview(this.attemptId, this.images);
  final String attemptId;
  final Map<AdopterIdentityDocument, Uint8List> images;
}

abstract interface class AdopterIdentityReviewRepository {
  Future<AdopterIdentityReview?> load(String accountId, String requestId);
  Future<void> decide(
    String accountId,
    String requestId,
    String attemptId, {
    required bool approved,
    String? reason,
  });
}

final class AdopterIdentityConflict implements Exception {
  const AdopterIdentityConflict();
}

final class ReviewAdopterIdentity {
  const ReviewAdopterIdentity(this.repository);
  final AdopterIdentityReviewRepository repository;
  Future<AdopterIdentityReview?> load(String accountId, String requestId) =>
      repository.load(accountId, requestId);
  Future<void> decide(
    String accountId,
    String requestId,
    String attemptId, {
    required bool approved,
    String? reason,
  }) => repository.decide(
    accountId,
    requestId,
    attemptId,
    approved: approved,
    reason: reason,
  );
}
