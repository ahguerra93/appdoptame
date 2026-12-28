import 'package:appdoptame/features/shelters/domain/shelter_info.dart';

import 'dart:async';

import 'package:appdoptame/app_theme.dart';
import 'package:appdoptame/config/routing/router.dart';
import 'package:appdoptame/di/di.dart';
import 'package:appdoptame/features/admin/domain/admin_shelter_repository.dart';
import 'package:appdoptame/features/admin/domain/admin_shelter_use_cases.dart';
import 'package:appdoptame/features/admin/presentation/cubit/admin_identity_review_cubit.dart';
import 'package:appdoptame/features/admin/presentation/cubit/admin_shelter_detail_cubit.dart';
import 'package:appdoptame/features/admin/presentation/cubit/admin_shelter_list_cubit.dart';
import 'package:appdoptame/features/auth/domain/account_access.dart';
import 'package:appdoptame/features/auth/domain/auth_account.dart';
import 'package:appdoptame/features/auth/domain/auth_repository.dart';
import 'package:appdoptame/features/auth/domain/auth_use_cases.dart';
import 'package:appdoptame/features/auth/presentation/cubit/login_cubit.dart';
import 'package:appdoptame/features/auth/presentation/cubit/registration_cubit.dart';
import 'package:appdoptame/features/auth/presentation/cubit/session_cubit.dart';
import 'package:appdoptame/features/pets/domain/adopter_adoption_repository.dart';
import 'package:appdoptame/features/pets/domain/adoption_identity_verification.dart';
import 'package:appdoptame/features/pets/domain/ensure_adoption_request.dart';
import 'package:appdoptame/features/pets/domain/load_active_adoption_requests.dart';
import 'package:appdoptame/features/pets/domain/load_adoption_request_readiness.dart';
import 'package:appdoptame/features/pets/domain/personal_profile_use_cases.dart';
import 'package:appdoptame/features/pets/domain/submit_adoption_request.dart';
import 'package:appdoptame/features/pets/domain/pet_catalog_repository.dart';
import 'package:appdoptame/features/pets/domain/pet_catalog_use_cases.dart';
import 'package:appdoptame/features/pets/presentation/cubit/adopter_adoptions_cubit.dart';
import 'package:appdoptame/features/pets/presentation/cubit/adoption_identity_cubit.dart';
import 'package:appdoptame/features/pets/presentation/cubit/adoption_request_readiness_cubit.dart';
import 'package:appdoptame/features/pets/presentation/cubit/catalog_pet_detail_cubit.dart';
import 'package:appdoptame/features/pets/presentation/cubit/complete_profile_cubit.dart';
import 'package:appdoptame/features/pets/presentation/cubit/favorite_pets_cubit.dart';
import 'package:appdoptame/features/pets/presentation/cubit/pet_catalog_cubit.dart';
import 'package:appdoptame/features/pets/presentation/cubit/pet_favorite_actions_cubit.dart';
import 'package:appdoptame/features/pets/presentation/cubit/recent_pets_cubit.dart';
import 'package:appdoptame/features/shelters/domain/load_shelter_cover.dart';
import 'package:appdoptame/features/shelters/presentation/cubit/shelter_cover_cubit.dart';
import 'package:appdoptame/features/shelters/domain/shelter_identity_verification.dart';
import 'package:appdoptame/features/shelters/domain/shelter_registration_use_cases.dart';
import 'package:appdoptame/features/shelters/presentation/cubit/shelter_identity_cubit.dart';
import 'package:appdoptame/features/shelters/presentation/cubit/shelter_data_cubit.dart';
import 'package:appdoptame/features/shelters/domain/create_pet_use_case.dart';
import 'package:appdoptame/features/shelters/domain/load_shelter_directory.dart';
import 'package:appdoptame/features/shelters/domain/load_shelter_inventory.dart';
import 'package:appdoptame/features/shelters/domain/load_shelter_registration_readiness.dart';
import 'package:appdoptame/features/shelters/domain/shelter_adoption_repository.dart';
import 'package:appdoptame/features/shelters/domain/shelter_adoption_use_cases.dart';
import 'package:appdoptame/features/shelters/domain/shelter_directory_entry.dart';
import 'package:appdoptame/features/shelters/domain/shelter_directory_repository.dart';
import 'package:appdoptame/features/shelters/domain/shelter_inventory.dart';
import 'package:appdoptame/features/shelters/domain/shelter_inventory_repository.dart';
import 'package:appdoptame/features/shelters/domain/shelter_registration_readiness.dart';
import 'package:appdoptame/features/shelters/domain/shelter_registration_readiness_repository.dart';
import 'package:appdoptame/features/shelters/domain/update_pet_profile.dart';
import 'package:appdoptame/features/shelters/presentation/cubit/add_pet_cubit.dart';
import 'package:appdoptame/features/shelters/presentation/cubit/edit_pet_cubit.dart';
import 'package:appdoptame/features/shelters/presentation/cubit/shelter_adoption_detail_cubit.dart';
import 'package:appdoptame/features/shelters/presentation/cubit/shelter_adoption_list_cubit.dart';
import 'package:appdoptame/features/shelters/presentation/cubit/shelter_directory_cubit.dart';
import 'package:appdoptame/features/shelters/presentation/cubit/shelter_inventory_cubit.dart';
import 'package:appdoptame/features/shelters/presentation/cubit/shelter_registration_readiness_cubit.dart';
import 'package:appdoptame/features/shelters/presentation/pet_photo_picker.dart';
import 'package:appdoptame/main.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import 'fake_admin_shelters.dart';
import 'fake_adopter_adoptions.dart';
import 'fake_adoption_identity.dart';
import 'fake_pet_catalog.dart';
import 'fake_pet_creation.dart';
import 'fake_personal_profile.dart';
import 'fake_shelter_adoptions.dart';
import 'fake_shelter_identity.dart';
import 'fake_shelter_registration.dart';

class FakeAuthRepository implements AuthRepository {
  FakeAuthRepository({this._account, this.deferInitialSession = false});

  factory FakeAuthRepository.signedIn() =>
      FakeAuthRepository(account: testAccount)
        ..checkAccess = (_) async => const AccountAccess(
          permissions: {
            AccountPermission.manageShelters,
            AccountPermission.admin,
          },
        );

  static const testAccount = AuthAccount(
    id: 'test-user',
    email: 'test@example.test',
  );

  final bool deferInitialSession;
  final _changes = StreamController<AuthAccount?>.broadcast();
  final _googleIssues = StreamController<GoogleSignInIssue>.broadcast();
  AuthAccount? _account;
  Future<AuthAccount> Function(String email, String password)? authenticate;
  Future<void> Function()? openGoogle;
  Future<AuthAccount?> Function(String email, String password)? register;
  Future<void> Function(String accountId)? prepareProfile;
  Future<AccountAccess> Function(AuthAccount?)? checkAccess;
  AuthFailure? signOutFailure;
  int signOutCalls = 0;

  MyApp buildApp({
    PetCatalogRepository? catalogRepository,
    ShelterInventoryRepository? inventoryRepository,
    ShelterAdoptionRepository? adoptionRepository,
  }) {
    registerFeatureCubits(
      catalogRepository: catalogRepository,
      inventoryRepository: inventoryRepository,
      adoptionRepository: adoptionRepository,
    );
    return MyApp(createSessionCubit: createSessionCubit);
  }

  void registerFeatureCubits({
    AdminShelterRepository? adminShelterRepository,
    AdopterAdoptionRepository? adopterAdoptionRepository,
    AdoptionIdentityRepository? adoptionIdentityRepository,
    PersonalProfileRepository? personalProfileRepository,
    PetCatalogRepository? catalogRepository,
    ShelterInventoryRepository? inventoryRepository,
    ShelterAdoptionRepository? adoptionRepository,
    ShelterDirectoryRepository? directoryRepository,
    ShelterRegistrationReadinessRepository? readinessRepository,
    ShelterIdentityRepository? shelterIdentityRepository,
    FakeShelterRegistrationRepository? shelterRegistrationRepository,
    CreatePetUseCase? createPet,
    UpdatePetProfile? updatePet,
    PetPhotoPicker? photoPicker,
  }) {
    getIt.pushNewScope(
      init: (locator) {
        final adminShelters =
            adminShelterRepository ?? FakeAdminShelterRepository();
        locator.registerFactory(
          () => AdminShelterListCubit(LoadAdminShelterRequests(adminShelters)),
        );
        locator.registerFactoryParam<AdminShelterDetailCubit, String, void>(
          (shelterId, _) => AdminShelterDetailCubit(
            FindAdminShelterRequest(adminShelters),
            LoadAdminShelterPhotos(adminShelters),
            shelterId,
          ),
        );
        locator.registerFactoryParam<AdminIdentityReviewCubit, String, void>(
          (shelterId, _) => AdminIdentityReviewCubit(
            LoadAdminIdentityReview(adminShelters),
            ApproveAdminIdentity(adminShelters),
            RejectAdminIdentity(adminShelters),
            shelterId,
          ),
        );
        final petBackend = FakePetBackend();
        final catalog = catalogRepository ?? FakePetCatalogRepository();
        locator.registerFactoryParam<RecentPetsCubit, String, void>(
          (accountId, _) => RecentPetsCubit(LoadRecentPets(catalog), accountId),
        );
        final adopterAdoptions =
            adopterAdoptionRepository ?? FakeAdopterAdoptionRepository();
        locator.registerFactoryParam<
          AdoptionRequestReadinessCubit,
          AdoptionReadinessScope,
          void
        >(
          (scope, _) => AdoptionRequestReadinessCubit(
            EnsureAdoptionRequest(adopterAdoptions),
            scope,
          ),
        );
        final adoptionIdentity =
            adoptionIdentityRepository ?? FakeAdoptionIdentityRepository();
        locator.registerFactoryParam<
          AdoptionIdentityCubit,
          AdoptionIdentityScope,
          void
        >(
          (scope, _) => AdoptionIdentityCubit(
            scope,
            LoadAdoptionRequestReadiness(adopterAdoptions),
            VerifyAdoptionIdentity(adoptionIdentity),
          ),
        );
        final profiles =
            personalProfileRepository ?? FakePersonalProfileRepository();
        final registrations =
            shelterRegistrationRepository ??
            FakeShelterRegistrationRepository();
        locator.registerLazySingleton(
          () => LoadPersonalProfile(profiles, EnsureProfile(this)),
        );
        locator.registerFactoryParam<
          CompleteProfileCubit,
          CompleteProfileScope,
          void
        >(
          (scope, _) => CompleteProfileCubit(
            LoadPersonalProfile(profiles, EnsureProfile(this)),
            SavePersonalProfile(profiles),
            SubmitAdoptionRequest(adopterAdoptions),
            LoadShelterRegistrationPhone(registrations),
            scope,
          ),
        );
        locator.registerFactoryParam<AdopterAdoptionsCubit, String, void>(
          (accountId, _) => AdopterAdoptionsCubit(
            LoadActiveAdoptionRequests(adopterAdoptions),
            accountId,
          ),
        );
        locator.registerFactory(
          () => PetFavoriteActionsCubit(SetPetFavorite(catalog)),
        );
        locator.registerFactoryParam<
          FavoritePetsCubit,
          String,
          PetFavoriteActionsCubit
        >(
          (accountId, actions) =>
              FavoritePetsCubit(LoadFavoritePets(catalog), actions, accountId),
        );
        locator.registerFactoryParam<
          PetCatalogCubit,
          String,
          PetFavoriteActionsCubit
        >(
          (accountId, actions) =>
              PetCatalogCubit(LoadPetCatalog(catalog), actions, accountId),
        );
        locator.registerFactoryParam<
          CatalogPetDetailCubit,
          ({String petId, String accountId}),
          PetFavoriteActionsCubit
        >(
          (scope, actions) => CatalogPetDetailCubit(
            FindCatalogPet(catalog),
            actions,
            scope.petId,
            scope.accountId,
          ),
        );
        locator.registerSingleton<PetPhotoPicker>(
          photoPicker ?? FakePetPhotoPicker(),
        );
        locator.registerFactory<LoginCubit>(createLoginCubit);
        locator.registerFactory(() => RegistrationCubit(SignUp(this)));
        locator.registerFactory(
          () => ShelterDirectoryCubit(
            LoadShelterDirectory(
              directoryRepository ??
                  FakeShelterDirectoryRepository(() async => []),
            ),
          ),
        );
        locator.registerLazySingleton(
          () => LoadShelterInfo(_FakeShelterInfo(registrations)),
        );
        locator.registerFactory(
          () => ShelterRegistrationReadinessCubit(
            LoadShelterRegistrationReadiness(
              readinessRepository ?? registrations,
            ),
          ),
        );
        final identity =
            shelterIdentityRepository ?? FakeShelterIdentityRepository();
        locator.registerFactoryParam<ShelterIdentityCubit, String, String?>(
          (accountId, shelterId) => ShelterIdentityCubit(
            accountId,
            LoadShelterRegistrationReadiness(
              readinessRepository ?? registrations,
            ),
            VerifyShelterIdentity(identity),
            shelterId,
          ),
        );
        locator.registerFactoryParam<ShelterDataCubit, String, String?>(
          (accountId, shelterId) => ShelterDataCubit(
            accountId,
            LoadShelterRegistration(registrations),
            SaveShelterRegistration(registrations),
            ManageShelterRegistrationPhotos(registrations),
            LoadShelterRegistrationReadiness(
              readinessRepository ?? registrations,
            ),
            shelterId,
          ),
        );
        locator.registerFactoryParam<AddPetCubit, String, void>(
          (accountId, _) => AddPetCubit(
            createPet ?? CreatePetUseCase(petBackend, petBackend),
            accountId,
          ),
        );
        if (updatePet != null) {
          locator.registerFactoryParam<EditPetCubit, String, String>(
            (accountId, petId) => EditPetCubit(
              LoadShelterInventory(inventoryRepository!),
              updatePet,
              accountId,
              petId,
            ),
          );
        }
        locator.registerFactoryParam<ShelterCoverCubit, String, void>(
          (accountId, _) => ShelterCoverCubit(
            const LoadShelterCover(_EmptyShelterCover()),
            accountId,
          ),
        );
        final adoptions = adoptionRepository ?? FakeShelterAdoptionRepository();
        locator.registerFactoryParam<ShelterAdoptionListCubit, String, void>(
          (accountId, _) => ShelterAdoptionListCubit(
            LoadShelterAdoptions(adoptions),
            accountId,
          ),
        );
        locator
            .registerFactoryParam<ShelterAdoptionDetailCubit, String, String>(
              (accountId, requestId) => ShelterAdoptionDetailCubit(
                FindShelterAdoption(adoptions),
                DecideShelterAdoption(adoptions),
                accountId,
                requestId,
              ),
            );
        locator.registerFactoryParam<ShelterInventoryCubit, String, void>(
          (accountId, _) =>
              createInventoryCubit(accountId, repository: inventoryRepository),
        );
      },
    );
    addTearDown(getIt.popScope);
  }

  SessionCubit createSessionCubit() => SessionCubit(
    WatchAccount(this),
    RefreshSession(this),
    SignOut(this),
    LoadAccountAccess(this),
    EnsureProfile(this),
  );

  ShelterInventoryCubit createInventoryCubit(
    String accountId, {
    ShelterInventoryRepository? repository,
  }) => ShelterInventoryCubit(
    LoadShelterInventory(
      repository ?? FakeShelterInventoryRepository((_) async => null),
    ),
    accountId,
  );

  LoginCubit createLoginCubit() =>
      LoginCubit(SignIn(this), SignInWithGoogle(this));

  @override
  Stream<AuthAccount?> watchAccount() => Stream.multi((sink) {
    if (!deferInitialSession) sink.add(_account);
    final subscription = _changes.stream.listen(
      sink.add,
      onError: sink.addError,
      onDone: sink.close,
    );
    sink.onCancel = subscription.cancel;
  });

  @override
  Future<AuthAccount?> refreshSession() async => _account;

  @override
  Future<AccountAccess> loadAccountAccess() async =>
      checkAccess?.call(_account) ?? const AccountAccess(permissions: {});

  @override
  Future<void> ensureProfile(String accountId) async =>
      prepareProfile?.call(accountId);

  @override
  Future<SignUpOutcome> signUp({
    required String email,
    required String password,
  }) async {
    final account = await register?.call(email, password);
    if (account == null) return SignUpOutcome.emailConfirmationRequired;

    setAccount(account);
    return SignUpOutcome.sessionStarted;
  }

  @override
  Future<void> signIn({required String email, required String password}) async {
    final authenticate = this.authenticate;
    setAccount(
      authenticate == null
          ? AuthAccount(id: email, email: email)
          : await authenticate(email, password),
    );
  }

  @override
  Future<void> signInWithGoogle() async => openGoogle?.call();

  @override
  Stream<GoogleSignInIssue> watchGoogleSignInIssues() => _googleIssues.stream;

  void reportGoogleSignInIssue(GoogleSignInIssue issue) =>
      _googleIssues.add(issue);

  @override
  Future<void> signOut() async {
    signOutCalls++;
    if (signOutFailure case final failure?) throw failure;
    setAccount(null);
  }

  void setAccount(AuthAccount? account) {
    _account = account;
    _changes.add(account);
  }

  void failSessionRefresh() => _changes.addError(AuthFailure.connection);

  Future<void> dispose() async {
    await Future.wait([_changes.close(), _googleIssues.close()]);
  }
}

class FakeShelterInventoryRepository implements ShelterInventoryRepository {
  const FakeShelterInventoryRepository(this.loadFor);

  final Future<ShelterInventory?> Function(String) loadFor;

  @override
  Future<ShelterInventory?> load(String representativeId) =>
      loadFor(representativeId);
}

class FakeShelterDirectoryRepository implements ShelterDirectoryRepository {
  const FakeShelterDirectoryRepository(this.load);

  final Future<List<ShelterDirectoryEntry>> Function() load;

  @override
  Future<List<ShelterDirectoryEntry>> loadPage({
    required int page,
    required int pageSize,
  }) => load();
}

class FakeShelterRegistrationReadinessRepository
    implements ShelterRegistrationReadinessRepository {
  const FakeShelterRegistrationReadinessRepository(
    this.loadReadiness, {
    this.onLoad,
  });

  final Future<ShelterRegistrationReadiness> Function() loadReadiness;
  final void Function(String?)? onLoad;

  @override
  Future<ShelterRegistrationReadiness> load({
    String? shelterId,
    bool managedOnly = false,
  }) {
    onLoad?.call(shelterId);
    return loadReadiness();
  }
}

Future<GoRouter> pumpSignedInApp(
  WidgetTester tester, {
  required String initialLocation,
  FakeAuthRepository? auth,
  AdminShelterRepository? adminShelterRepository,
  AdopterAdoptionRepository? adopterAdoptionRepository,
  AdoptionIdentityRepository? adoptionIdentityRepository,
  PersonalProfileRepository? personalProfileRepository,
  PetCatalogRepository? catalogRepository,
  ShelterInventoryRepository? inventoryRepository,
  ShelterAdoptionRepository? adoptionRepository,
  ShelterDirectoryRepository? directoryRepository,
  ShelterRegistrationReadinessRepository? readinessRepository,
  ShelterIdentityRepository? shelterIdentityRepository,
  FakeShelterRegistrationRepository? shelterRegistrationRepository,
  CreatePetUseCase? createPet,
  UpdatePetProfile? updatePet,
  PetPhotoPicker? photoPicker,
  ThemeData? theme,
  ThemeMode themeMode = ThemeMode.light,
  TransitionBuilder? builder,
  bool settle = true,
}) async {
  final repository = auth ?? FakeAuthRepository.signedIn();
  repository.registerFeatureCubits(
    adminShelterRepository: adminShelterRepository,
    adopterAdoptionRepository: adopterAdoptionRepository,
    adoptionIdentityRepository: adoptionIdentityRepository,
    personalProfileRepository: personalProfileRepository,
    catalogRepository: catalogRepository,
    inventoryRepository: inventoryRepository,
    adoptionRepository: adoptionRepository,
    directoryRepository: directoryRepository,
    readinessRepository: readinessRepository,
    shelterIdentityRepository: shelterIdentityRepository,
    shelterRegistrationRepository: shelterRegistrationRepository,
    createPet: createPet,
    updatePet: updatePet,
    photoPicker: photoPicker,
  );
  final session = repository.createSessionCubit();
  final ready = session.stream.firstWhere(
    (state) => state is SessionSignedIn && state.access != null,
  );
  session.start();
  await ready;

  final favoriteActions = getIt<PetFavoriteActionsCubit>();
  void setFavoriteAccount(SessionState state) {
    favoriteActions.setAccount(switch (state) {
      SessionSignedIn(:final account, signingOut: false) => account.id,
      _ => null,
    });
  }

  setFavoriteAccount(session.state);

  final sessionState = ValueNotifier(session.state);
  final subscription = session.stream.listen((state) {
    setFavoriteAccount(state);
    sessionState.value = state;
  });
  final router = AppRouter.createRouter(
    initialLocation: initialLocation,
    sessionState: sessionState,
  );
  addTearDown(() async {
    await subscription.cancel();
    router.dispose();
    sessionState.dispose();
    await favoriteActions.close();
    await session.close();
    await repository.dispose();
  });
  await tester.pumpWidget(
    MultiBlocProvider(
      providers: [
        BlocProvider.value(value: session),
        BlocProvider.value(value: favoriteActions),
      ],
      child: MaterialApp.router(
        routerConfig: router,
        theme: theme ?? AppTheme.light,
        darkTheme: AppTheme.dark,
        themeMode: themeMode,
        builder: builder,
      ),
    ),
  );
  if (settle) await tester.pumpAndSettle();
  return router;
}

final class _EmptyShelterCover implements ShelterCoverRepository {
  const _EmptyShelterCover();

  @override
  Future<ShelterCover?> load(String representativeId) async => null;
}

class _FakeShelterInfo implements ShelterInfoRepository {
  _FakeShelterInfo(this.registrations);
  final FakeShelterRegistrationRepository registrations;
  @override
  Future<ShelterInfo?> load(String accountId) async {
    final registration = await registrations.loadRegistration(accountId);
    if (registration == null ||
        registration.status != ShelterRegistrationStatus.approved) {
      return null;
    }
    return (
      registration: registration,
      photos: await registrations.listPhotos(accountId, registration.id),
    );
  }
}
