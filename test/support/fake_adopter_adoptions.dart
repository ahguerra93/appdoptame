import 'package:appdoptame/features/pets/domain/adopter_adoption_repository.dart';
import 'package:appdoptame/features/pets/domain/adopter_adoption_request.dart';

final class FakeAdopterAdoptionRepository implements AdopterAdoptionRepository {
  FakeAdopterAdoptionRepository({this.onLoad, this.onSubmit});

  static const requestId = '45e17901-1426-4bb8-b786-4d768fa81d7b';
  final Future<AdopterAdoptionPage> Function(String accountId, int page)?
  onLoad;
  final Future<String> Function(
    String accountId,
    String petId,
    bool homeVisitConsented,
  )?
  onSubmit;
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
  Future<String> submit({
    required String accountId,
    required String petId,
    required bool homeVisitConsented,
  }) async => onSubmit?.call(accountId, petId, homeVisitConsented) ?? requestId;
}
