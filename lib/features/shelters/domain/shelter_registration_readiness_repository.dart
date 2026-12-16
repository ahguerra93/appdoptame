import 'shelter_registration_readiness.dart';

abstract interface class ShelterRegistrationReadinessRepository {
  Future<ShelterRegistrationReadiness> load({String? shelterId});
}
