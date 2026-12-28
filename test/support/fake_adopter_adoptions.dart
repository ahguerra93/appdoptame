import 'package:appdoptame/common/domain/adoption_status.dart';
import 'package:appdoptame/features/pets/domain/adopter_adoption_repository.dart';
import 'package:appdoptame/features/pets/domain/adopter_adoption_request.dart';
import 'package:appdoptame/features/pets/domain/adoption_request_readiness.dart';

final class FakeAdopterAdoptionRepository implements AdopterAdoptionRepository {
  FakeAdopterAdoptionRepository({
    this.onLoad,
    this.onSubmit,
    this.onLoadReadiness,
    this.onEnsure,
  });

  static const requestId = '45e17901-1426-4bb8-b786-4d768fa81d7b';
  final Future<AdopterAdoptionPage> Function(String accountId, int page)?
  onLoad;
  final Future<String> Function(
    String accountId,
    String petId,
    bool homeVisitConsented,
  )?
  onSubmit;
  final Future<AdoptionRequestReadiness> Function(
    String accountId,
    String petId,
    String? requestId,
  )?
  onLoadReadiness;
  final Future<AdoptionRequestReadiness> Function(
    String accountId,
    String petId,
  )?
  onEnsure;
  final ensured = <({String accountId, String petId})>[];
  final readinessLoads =
      <({String accountId, String petId, String? requestId})>[];
  final submissions = <({String accountId, String petId, bool consent})>[];
  final loads = <({String accountId, int page})>[];

  @override
  Future<AdopterAdoptionPage> loadActive({
    required String accountId,
    required int page,
  }) async {
    loads.add((accountId: accountId, page: page));
    return onLoad?.call(accountId, page) ??
        const AdopterAdoptionPage(entries: [], hasMore: false);
  }

  @override
  Future<AdoptionRequestReadiness> ensure({
    required String accountId,
    required String petId,
  }) async {
    ensured.add((accountId: accountId, petId: petId));
    return onEnsure?.call(accountId, petId) ??
        const AdoptionRequestReadiness(
          profileCompleted: false,
          identitySubmitted: false,
          identityVerified: false,
          requestId: requestId,
          requestStatus: AdoptionStatus.awaitingVerification,
        );
  }

  @override
  Future<AdoptionRequestReadiness> loadReadiness({
    required String accountId,
    required String petId,
    String? requestId,
  }) async {
    readinessLoads.add((
      accountId: accountId,
      petId: petId,
      requestId: requestId,
    ));
    return onLoadReadiness?.call(accountId, petId, requestId) ??
        AdoptionRequestReadiness(
          profileCompleted:
              requestId == FakeAdopterAdoptionRepository.requestId,
          identitySubmitted: false,
          identityVerified: false,
          requestId: requestId == FakeAdopterAdoptionRepository.requestId
              ? requestId
              : null,
          requestStatus: requestId == FakeAdopterAdoptionRepository.requestId
              ? AdoptionStatus.awaitingVerification
              : null,
        );
  }

  @override
  Future<String> submit({
    required String accountId,
    required String petId,
    required bool homeVisitConsented,
  }) async {
    submissions.add((
      accountId: accountId,
      petId: petId,
      consent: homeVisitConsented,
    ));
    return onSubmit?.call(accountId, petId, homeVisitConsented) ?? requestId;
  }
}
