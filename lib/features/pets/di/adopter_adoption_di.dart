import 'package:get_it/get_it.dart';

import '../data/supabase_adopter_adoption_repository.dart';
import '../data/supabase_adoption_identity_repository.dart';
import '../domain/adopter_adoption_repository.dart';
import '../domain/adoption_identity_verification.dart';
import '../domain/ensure_adoption_request.dart';
import '../domain/load_active_adoption_requests.dart';
import '../domain/load_adoption_request_readiness.dart';
import '../domain/submit_adoption_request.dart';
import '../presentation/cubit/adopter_adoptions_cubit.dart';
import '../presentation/cubit/adoption_identity_cubit.dart';
import '../presentation/cubit/adoption_request_readiness_cubit.dart';

void registerAdopterAdoptions(GetIt locator) {
  locator.registerLazySingleton<AdopterAdoptionRepository>(
    () => SupabaseAdopterAdoptionRepository(locator()),
  );
  locator.registerLazySingleton<AdoptionIdentityRepository>(
    () => SupabaseAdoptionIdentityRepository(locator()),
  );
  locator.registerLazySingleton(() => VerifyAdoptionIdentity(locator()));
  locator
      .registerFactoryParam<AdoptionIdentityCubit, AdoptionIdentityScope, void>(
        (scope, _) => AdoptionIdentityCubit(scope, locator(), locator()),
      );
  locator.registerLazySingleton(() => LoadActiveAdoptionRequests(locator()));
  locator.registerLazySingleton(() => SubmitAdoptionRequest(locator()));
  locator.registerLazySingleton(() => LoadAdoptionRequestReadiness(locator()));
  locator.registerLazySingleton(() => EnsureAdoptionRequest(locator()));
  locator.registerFactoryParam<
    AdoptionRequestReadinessCubit,
    AdoptionReadinessScope,
    void
  >((scope, _) => AdoptionRequestReadinessCubit(locator(), scope));
  locator.registerFactoryParam<AdopterAdoptionsCubit, String, void>(
    (accountId, _) => AdopterAdoptionsCubit(locator(), accountId),
  );
}
