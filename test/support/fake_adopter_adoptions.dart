import 'package:appdoptame/features/pets/domain/adopter_adoption_repository.dart';
import 'package:appdoptame/features/pets/domain/adopter_adoption_request.dart';

final class FakeAdopterAdoptionRepository implements AdopterAdoptionRepository {
  FakeAdopterAdoptionRepository({this.onLoad});

  final Future<AdopterAdoptionPage> Function(String accountId, int page)?
  onLoad;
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
}
