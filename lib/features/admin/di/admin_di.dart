import 'package:get_it/get_it.dart';

import '../data/supabase_admin_shelter_repository.dart';
import '../domain/admin_shelter_repository.dart';
import '../domain/admin_shelter_use_cases.dart';
import '../presentation/cubit/admin_identity_review_cubit.dart';
import '../presentation/cubit/admin_shelter_detail_cubit.dart';
import '../presentation/cubit/admin_shelter_list_cubit.dart';

void registerAdmin(GetIt locator) {
  locator.registerLazySingleton<AdminShelterRepository>(
    () => SupabaseAdminShelterRepository(locator()),
  );
  locator.registerLazySingleton(() => LoadAdminShelterRequests(locator()));
  locator.registerLazySingleton(() => FindAdminShelterRequest(locator()));
  locator.registerLazySingleton(() => ApproveAdminShelterRequest(locator()));
  locator.registerLazySingleton(() => LoadAdminShelterPhotos(locator()));
  locator.registerLazySingleton(() => LoadAdminIdentityReview(locator()));
  locator.registerLazySingleton(() => ApproveAdminIdentity(locator()));
  locator.registerFactory(() => AdminShelterListCubit(locator()));
  locator.registerFactoryParam<AdminShelterDetailCubit, String, void>(
    (shelterId, _) =>
        AdminShelterDetailCubit(locator(), locator(), locator(), shelterId),
  );
  locator.registerFactoryParam<AdminIdentityReviewCubit, String, void>(
    (shelterId, _) => AdminIdentityReviewCubit(locator(), locator(), shelterId),
  );
}
