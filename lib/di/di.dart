import 'package:get_it/get_it.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../features/auth/di/auth_di.dart';
import '../features/shelters/di/shelter_di.dart';

final getIt = GetIt.instance;

void initDependencies(SupabaseClient client) {
  getIt.registerSingleton(client);
  registerAuth(getIt);
  registerShelters(getIt);
}
