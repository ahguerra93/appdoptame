import 'adopter_adoption_request.dart';
import 'adoption_request_readiness.dart';

abstract interface class AdopterAdoptionRepository {
  Future<AdopterAdoptionPage> loadActive({
    required String accountId,
    required int page,
  });

  Future<AdoptionRequestReadiness> ensure({
    required String accountId,
    required String petId,
  });

  Future<AdoptionRequestReadiness> loadReadiness({
    required String accountId,
    required String petId,
    String? requestId,
  });

  Future<String> submit({
    required String accountId,
    required String petId,
    required bool homeVisitConsented,
  });
}
