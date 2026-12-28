import '../../auth/domain/auth_use_cases.dart';
import 'personal_profile.dart';

abstract interface class PersonalProfileRepository {
  Future<PersonalProfile?> load(String accountId);
  Future<PersonalProfile?> save(
    String accountId,
    PersonalProfile profile, {
    bool includeLocation = true,
  });
}

enum PersonalProfileFailure implements Exception { unavailable }

final class LoadPersonalProfile {
  const LoadPersonalProfile(this._repository, this._ensureProfile);

  final PersonalProfileRepository _repository;
  final EnsureProfile _ensureProfile;

  Future<PersonalProfile> call(String accountId) async {
    final profile = await _repository.load(accountId);
    if (profile != null) return profile;

    await _ensureProfile(accountId);
    return await _repository.load(accountId) ??
        (throw PersonalProfileFailure.unavailable);
  }
}

final class SavePersonalProfile {
  const SavePersonalProfile(this._repository);

  final PersonalProfileRepository _repository;

  Future<PersonalProfile> call(
    String accountId,
    PersonalProfile profile, {
    bool includeLocation = true,
  }) async =>
      await _repository.save(
        accountId,
        profile,
        includeLocation: includeLocation,
      ) ??
      (throw PersonalProfileFailure.unavailable);
}
