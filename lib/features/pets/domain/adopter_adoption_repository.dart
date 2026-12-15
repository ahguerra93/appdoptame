import 'adopter_adoption_request.dart';

abstract interface class AdopterAdoptionRepository {
  Future<AdopterAdoptionPage> loadActive({
    required String accountId,
    required int page,
  });
}
