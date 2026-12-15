import 'package:get_it/get_it.dart';

import '../data/supabase_pet_catalog_repository.dart';
import '../domain/pet_catalog_repository.dart';
import '../domain/pet_catalog_use_cases.dart';
import '../presentation/cubit/catalog_pet_detail_cubit.dart';
import '../presentation/cubit/favorite_pets_cubit.dart';
import '../presentation/cubit/pet_catalog_cubit.dart';
import '../presentation/cubit/pet_favorite_actions_cubit.dart';
import '../presentation/cubit/recent_pets_cubit.dart';

void registerPetCatalog(GetIt locator) {
  locator.registerLazySingleton<PetCatalogRepository>(
    () => SupabasePetCatalogRepository(locator()),
  );
  locator.registerLazySingleton(() => LoadPetCatalog(locator()));
  locator.registerLazySingleton(() => FindCatalogPet(locator()));
  locator.registerLazySingleton(() => LoadRecentPets(locator()));
  locator.registerFactoryParam<RecentPetsCubit, String, void>(
    (accountId, _) => RecentPetsCubit(locator(), accountId),
  );
  locator.registerLazySingleton(() => SetPetFavorite(locator()));
  locator.registerLazySingleton(() => LoadFavoritePets(locator()));
  locator.registerFactory(() => PetFavoriteActionsCubit(locator()));
  locator
      .registerFactoryParam<FavoritePetsCubit, String, PetFavoriteActionsCubit>(
        (accountId, actions) =>
            FavoritePetsCubit(locator(), actions, accountId),
      );
  locator
      .registerFactoryParam<PetCatalogCubit, String, PetFavoriteActionsCubit>(
        (accountId, actions) => PetCatalogCubit(locator(), actions, accountId),
      );
  locator.registerFactoryParam<
    CatalogPetDetailCubit,
    ({String petId, String accountId}),
    PetFavoriteActionsCubit
  >(
    (scope, actions) =>
        CatalogPetDetailCubit(locator(), actions, scope.petId, scope.accountId),
  );
}
