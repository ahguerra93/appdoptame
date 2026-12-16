import 'package:get_it/get_it.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../features/admin/di/admin_di.dart';
import '../features/auth/di/auth_di.dart';
import '../features/pets/di/adopter_adoption_di.dart';
import '../features/pets/di/personal_profile_di.dart';
import '../features/pets/di/pet_catalog_di.dart';
import '../features/shelters/di/shelter_di.dart';

final getIt = GetIt.instance;

void initDependencies(SupabaseClient client) {
  getIt.registerSingleton(client);
  registerAuth(getIt);
  registerAdmin(getIt);
  registerPetCatalog(getIt);
  registerAdopterAdoptions(getIt);
  registerPersonalProfile(getIt);
  registerShelters(getIt);
}
