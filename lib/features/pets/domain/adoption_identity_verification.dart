import 'dart:typed_data';

import 'adoption_request_readiness.dart';

enum AdoptionIdentityDocument { photoWithId, officialId }

typedef AdoptionIdentityScope = ({
  String accountId,
  String petId,
  String requestId,
});

final class AdoptionIdentityAttempt {
  const AdoptionIdentityAttempt(
    this.id,
    this.status, {
    this.saved = const {},
    this.rejectionReason,
  });

  final String id;
  final AdoptionIdentityStatus status;
  final Set<AdoptionIdentityDocument> saved;
  final String? rejectionReason;
}

abstract interface class AdoptionIdentityRepository {
  Future<AdoptionIdentityAttempt> start(AdoptionIdentityScope scope);

  Future<void> attach(
    AdoptionIdentityScope scope,
    String attemptId,
    AdoptionIdentityDocument document,
    Uint8List jpeg,
  );

  Future<AdoptionIdentityAttempt> submit(
    AdoptionIdentityScope scope,
    String attemptId,
  );
}

final class VerifyAdoptionIdentity {
  const VerifyAdoptionIdentity(this._repository);

  final AdoptionIdentityRepository _repository;

  Future<AdoptionIdentityAttempt> start(AdoptionIdentityScope scope) =>
      _repository.start(scope);

  Future<void> attach(
    AdoptionIdentityScope scope,
    String attemptId,
    AdoptionIdentityDocument document,
    Uint8List jpeg,
  ) => _repository.attach(scope, attemptId, document, jpeg);

  Future<AdoptionIdentityAttempt> submit(
    AdoptionIdentityScope scope,
    String attemptId,
  ) => _repository.submit(scope, attemptId);
}
