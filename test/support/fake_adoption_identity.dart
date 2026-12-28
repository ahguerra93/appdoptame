import 'dart:typed_data';

import 'package:appdoptame/features/pets/domain/adoption_identity_verification.dart';
import 'package:appdoptame/features/pets/domain/adoption_request_readiness.dart';

final class FakeAdoptionIdentityRepository
    implements AdoptionIdentityRepository {
  FakeAdoptionIdentityRepository({this.onStart, this.onAttach, this.onSubmit});

  static const attemptId = 'attempt-id';
  final Future<AdoptionIdentityAttempt> Function(AdoptionIdentityScope)?
  onStart;
  final Future<void> Function(AdoptionIdentityDocument)? onAttach;
  final Future<AdoptionIdentityAttempt> Function()? onSubmit;
  final starts = <AdoptionIdentityScope>[];
  final attachments = <AdoptionIdentityDocument>[];
  final submissions = <String>[];

  @override
  Future<AdoptionIdentityAttempt> start(AdoptionIdentityScope scope) async {
    starts.add(scope);
    return onStart?.call(scope) ??
        const AdoptionIdentityAttempt(attemptId, AdoptionIdentityStatus.draft);
  }

  @override
  Future<void> attach(
    AdoptionIdentityScope scope,
    String attemptId,
    AdoptionIdentityDocument document,
    Uint8List jpeg,
  ) async {
    attachments.add(document);
    await onAttach?.call(document);
  }

  @override
  Future<AdoptionIdentityAttempt> submit(
    AdoptionIdentityScope scope,
    String attemptId,
  ) async {
    submissions.add(attemptId);
    return onSubmit?.call() ??
        AdoptionIdentityAttempt(attemptId, AdoptionIdentityStatus.pending);
  }
}
