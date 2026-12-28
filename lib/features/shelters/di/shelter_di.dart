import '../data/supabase_shelter_info_repository.dart';
import '../domain/shelter_info.dart';
import '../presentation/cubit/shelter_info_cubit.dart';

import 'package:get_it/get_it.dart';
import 'package:image_picker/image_picker.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../data/supabase_adopter_identity_review_repository.dart';
import '../domain/adopter_identity_review.dart';
import '../presentation/cubit/adopter_identity_review_cubit.dart';

import '../data/supabase_shelter_identity_repository.dart';
import '../data/supabase_shelter_registration_repository.dart';
import '../domain/shelter_identity_verification.dart';
import '../domain/shelter_registration_repository.dart';
import '../domain/shelter_registration_use_cases.dart';
import '../presentation/cubit/shelter_data_cubit.dart';
import '../presentation/cubit/shelter_identity_cubit.dart';
import '../data/supabase_pet_creation_repository.dart';
import '../data/supabase_pet_profile_repository.dart';
import '../data/supabase_shelter_adoption_repository.dart';
import '../data/supabase_shelter_cover_repository.dart';
import '../data/supabase_shelter_directory_repository.dart';
import '../data/supabase_shelter_inventory_repository.dart';
import '../data/supabase_shelter_registration_readiness_repository.dart';
import '../domain/create_pet_use_case.dart';
import '../domain/load_shelter_cover.dart';
import '../domain/load_shelter_directory.dart';
import '../domain/load_shelter_inventory.dart';
import '../domain/load_shelter_registration_readiness.dart';
import '../domain/pet_creation_repository.dart';
import '../domain/shelter_adoption_repository.dart';
import '../domain/shelter_adoption_use_cases.dart';
import '../domain/shelter_directory_repository.dart';
import '../domain/shelter_inventory_repository.dart';
import '../domain/shelter_registration_readiness_repository.dart';
import '../domain/update_pet_profile.dart';
import '../presentation/cubit/add_pet_cubit.dart';
import '../presentation/cubit/edit_pet_cubit.dart';
import '../presentation/cubit/shelter_adoption_detail_cubit.dart';
import '../presentation/cubit/shelter_adoption_list_cubit.dart';
import '../presentation/cubit/shelter_cover_cubit.dart';
import '../presentation/cubit/shelter_directory_cubit.dart';
import '../presentation/cubit/shelter_inventory_cubit.dart';
import '../presentation/cubit/shelter_registration_readiness_cubit.dart';
import '../presentation/pet_photo_picker.dart';

void registerShelters(GetIt locator) {
  locator.registerLazySingleton<ShelterInfoRepository>(
    () => SupabaseShelterInfoRepository(locator<SupabaseClient>()),
  );
  locator.registerLazySingleton(() => LoadShelterInfo(locator()));
  locator.registerFactoryParam<ShelterInfoCubit, String, void>(
    (accountId, _) => ShelterInfoCubit(locator(), accountId),
  );
  locator.registerLazySingleton<AdopterIdentityReviewRepository>(
    () => SupabaseAdopterIdentityReviewRepository(locator()),
  );
  locator.registerLazySingleton(() => ReviewAdopterIdentity(locator()));
  locator.registerFactoryParam<AdopterIdentityReviewCubit, String, String>(
    (accountId, requestId) =>
        AdopterIdentityReviewCubit(locator(), accountId, requestId),
  );
  locator.registerLazySingleton<ShelterCoverRepository>(
    () => SupabaseShelterCoverRepository(locator<SupabaseClient>()),
  );
  locator.registerLazySingleton(() => LoadShelterCover(locator()));
  locator.registerFactoryParam<ShelterCoverCubit, String, void>(
    (accountId, _) => ShelterCoverCubit(locator(), accountId),
  );
  locator.registerLazySingleton<ShelterRegistrationRepository>(
    () => SupabaseShelterRegistrationRepository(locator<SupabaseClient>()),
  );
  locator.registerLazySingleton(() => LoadShelterRegistration(locator()));
  locator.registerLazySingleton(() => LoadShelterRegistrationPhone(locator()));
  locator.registerLazySingleton(() => SaveShelterRegistration(locator()));
  locator.registerLazySingleton(
    () => ManageShelterRegistrationPhotos(locator()),
  );
  locator.registerFactoryParam<ShelterDataCubit, String, String?>(
    (accountId, shelterId) => ShelterDataCubit(
      accountId,
      locator(),
      locator(),
      locator(),
      locator(),
      shelterId,
    ),
  );
  locator.registerLazySingleton<ShelterRegistrationReadinessRepository>(
    () => SupabaseShelterRegistrationReadinessRepository(
      locator<SupabaseClient>(),
    ),
  );
  locator.registerLazySingleton(
    () => LoadShelterRegistrationReadiness(locator()),
  );
  locator.registerFactory(() => ShelterRegistrationReadinessCubit(locator()));
  locator.registerLazySingleton<ShelterIdentityRepository>(
    () => SupabaseShelterIdentityRepository(locator<SupabaseClient>()),
  );
  locator.registerLazySingleton(() => VerifyShelterIdentity(locator()));
  locator.registerFactoryParam<ShelterIdentityCubit, String, String?>(
    (accountId, shelterId) =>
        ShelterIdentityCubit(accountId, locator(), locator(), shelterId),
  );
  locator.registerLazySingleton<ShelterDirectoryRepository>(
    () => SupabaseShelterDirectoryRepository(locator<SupabaseClient>()),
  );
  locator.registerLazySingleton(
    () => LoadShelterDirectory(locator<ShelterDirectoryRepository>()),
  );
  locator.registerFactory(() => ShelterDirectoryCubit(locator()));
  locator.registerLazySingleton<PetCreationRepository>(
    () => SupabasePetCreationRepository(locator<SupabaseClient>()),
  );
  locator.registerLazySingleton<PetPhotoStorage>(
    () => SupabasePetPhotoStorage(locator<SupabaseClient>()),
  );
  locator.registerLazySingleton<PetPhotoPicker>(
    () => DevicePetPhotoPicker(ImagePicker()),
  );
  locator.registerLazySingleton(
    () => CreatePetUseCase(
      locator<PetCreationRepository>(),
      locator<PetPhotoStorage>(),
    ),
  );
  locator.registerFactoryParam<AddPetCubit, String, void>(
    (representativeId, _) =>
        AddPetCubit(locator<CreatePetUseCase>(), representativeId),
  );
  locator.registerLazySingleton<PetProfileRepository>(
    () => SupabasePetProfileRepository(locator<SupabaseClient>()),
  );
  locator.registerLazySingleton(
    () => UpdatePetProfile(locator<PetProfileRepository>()),
  );
  locator.registerFactoryParam<EditPetCubit, String, String>(
    (representativeId, petId) => EditPetCubit(
      locator<LoadShelterInventory>(),
      locator<UpdatePetProfile>(),
      representativeId,
      petId,
    ),
  );
  locator.registerLazySingleton<ShelterInventoryRepository>(
    () => SupabaseShelterInventoryRepository(locator<SupabaseClient>()),
  );
  locator.registerLazySingleton(
    () => LoadShelterInventory(locator<ShelterInventoryRepository>()),
  );
  locator.registerFactoryParam<ShelterInventoryCubit, String, void>(
    (representativeId, _) => ShelterInventoryCubit(
      locator<LoadShelterInventory>(),
      representativeId,
    ),
  );
  locator.registerLazySingleton<ShelterAdoptionRepository>(
    () => SupabaseShelterAdoptionRepository(locator<SupabaseClient>()),
  );
  locator.registerLazySingleton(
    () => LoadShelterAdoptions(locator<ShelterAdoptionRepository>()),
  );
  locator.registerLazySingleton(
    () => FindShelterAdoption(locator<ShelterAdoptionRepository>()),
  );
  locator.registerLazySingleton(
    () => DecideShelterAdoption(locator<ShelterAdoptionRepository>()),
  );
  locator.registerFactoryParam<ShelterAdoptionListCubit, String, void>(
    (accountId, _) =>
        ShelterAdoptionListCubit(locator<LoadShelterAdoptions>(), accountId),
  );
  locator.registerFactoryParam<ShelterAdoptionDetailCubit, String, String>(
    (accountId, requestId) => ShelterAdoptionDetailCubit(
      locator<FindShelterAdoption>(),
      locator<DecideShelterAdoption>(),
      accountId,
      requestId,
    ),
  );
}
