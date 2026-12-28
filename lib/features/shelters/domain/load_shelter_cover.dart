import 'package:freezed_annotation/freezed_annotation.dart';

part 'load_shelter_cover.freezed.dart';

@freezed
abstract class ShelterCover with _$ShelterCover {
  const factory ShelterCover({required Uri url, required DateTime expiresAt}) =
      _ShelterCover;
}

abstract interface class ShelterCoverRepository {
  Future<ShelterCover?> load(String representativeId);
}

final class LoadShelterCover {
  const LoadShelterCover(this._repository);

  final ShelterCoverRepository _repository;

  Future<ShelterCover?> call(String representativeId) =>
      _repository.load(representativeId);
}
