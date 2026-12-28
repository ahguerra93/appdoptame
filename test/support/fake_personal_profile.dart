import 'package:appdoptame/features/pets/domain/bolivian_department.dart';
import 'package:appdoptame/features/pets/domain/personal_profile.dart';
import 'package:appdoptame/features/pets/domain/personal_profile_use_cases.dart';

final class FakePersonalProfileRepository implements PersonalProfileRepository {
  FakePersonalProfileRepository({this.onLoad, this.onSave});

  final Future<PersonalProfile?> Function(String accountId)? onLoad;
  final Future<PersonalProfile?> Function(
    String accountId,
    PersonalProfile profile,
  )?
  onSave;

  final _profiles = <String, PersonalProfile>{};

  @override
  Future<PersonalProfile?> load(String accountId) async {
    if (onLoad case final load?) return load(accountId);
    return _profiles[accountId] ?? const PersonalProfile();
  }

  @override
  Future<PersonalProfile?> save(
    String accountId,
    PersonalProfile profile, {
    bool includeLocation = true,
  }) async {
    if (onSave case final save?) return save(accountId, profile);
    final existing = _profiles[accountId];
    return _profiles[accountId] = includeLocation
        ? profile
        : profile.copyWith(
            address: existing?.address,
            city: existing?.city,
            department: existing?.department,
          );
  }
}

final completedPersonalProfile = PersonalProfile(
  firstName: 'Ana',
  firstSurname: 'Pérez',
  secondSurname: 'López',
  phone: '+59171234567',
  birthDate: DateTime.utc(1996, 2, 29),
  address: 'Av. Central 12',
  city: 'La Paz',
  department: BolivianDepartment.laPaz,
);
