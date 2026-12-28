import 'package:get_it/get_it.dart';

import '../data/supabase_personal_profile_repository.dart';
import '../domain/personal_profile_use_cases.dart';
import '../presentation/cubit/complete_profile_cubit.dart';

void registerPersonalProfile(GetIt locator) {
  locator.registerLazySingleton<PersonalProfileRepository>(
    () => SupabasePersonalProfileRepository(locator()),
  );
  locator.registerLazySingleton(
    () => LoadPersonalProfile(locator(), locator()),
  );
  locator.registerLazySingleton(() => SavePersonalProfile(locator()));
  locator
      .registerFactoryParam<CompleteProfileCubit, CompleteProfileScope, void>(
        (scope, _) => CompleteProfileCubit(
          locator(),
          locator(),
          locator(),
          locator(),
          scope,
        ),
      );
}
