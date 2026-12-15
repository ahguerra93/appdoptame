import 'package:get_it/get_it.dart';

import '../data/supabase_adopter_adoption_repository.dart';
import '../domain/adopter_adoption_repository.dart';
import '../domain/load_active_adoption_requests.dart';
import '../presentation/cubit/adopter_adoptions_cubit.dart';

void registerAdopterAdoptions(GetIt locator) {
  locator.registerLazySingleton<AdopterAdoptionRepository>(
    () => SupabaseAdopterAdoptionRepository(locator()),
  );
  locator.registerLazySingleton(() => LoadActiveAdoptionRequests(locator()));
  locator.registerFactoryParam<AdopterAdoptionsCubit, String, void>(
    (accountId, _) => AdopterAdoptionsCubit(locator(), accountId),
  );
}
