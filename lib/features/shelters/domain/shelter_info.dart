import 'shelter_registration.dart';

typedef ShelterInfo = ({
  ShelterRegistration registration,
  List<ShelterRegistrationPhoto> photos,
});

abstract interface class ShelterInfoRepository {
  Future<ShelterInfo?> load(String accountId);
}

final class LoadShelterInfo {
  const LoadShelterInfo(this._repository);
  final ShelterInfoRepository _repository;
  Future<ShelterInfo?> call(String accountId) => _repository.load(accountId);
}
