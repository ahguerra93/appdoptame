import 'adopter_adoption_request.dart';

abstract interface class AdopterAdoptionRepository {
  Future<AdopterAdoptionPage> loadActive({
    required String accountId,
    required int page,
  });

  Future<String> submit({
    required String accountId,
    required String petId,
    required bool homeVisitConsented,
  });
}
