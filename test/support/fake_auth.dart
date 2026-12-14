import 'dart:async';

import 'package:appdoptame/app_theme.dart';
import 'package:appdoptame/config/routing/router.dart';
import 'package:appdoptame/di/di.dart';
import 'package:appdoptame/features/auth/domain/account_access.dart';
import 'package:appdoptame/features/auth/domain/auth_account.dart';
import 'package:appdoptame/features/auth/domain/auth_repository.dart';
import 'package:appdoptame/features/auth/domain/auth_use_cases.dart';
import 'package:appdoptame/features/auth/presentation/cubit/login_cubit.dart';
import 'package:appdoptame/features/auth/presentation/cubit/session_cubit.dart';
import 'package:appdoptame/features/shelters/domain/create_pet_use_case.dart';
import 'package:appdoptame/features/shelters/domain/load_shelter_directory.dart';
import 'package:appdoptame/features/shelters/domain/load_shelter_inventory.dart';
import 'package:appdoptame/features/shelters/domain/shelter_adoption_repository.dart';
import 'package:appdoptame/features/shelters/domain/shelter_adoption_use_cases.dart';
import 'package:appdoptame/features/shelters/domain/shelter_directory_entry.dart';
import 'package:appdoptame/features/shelters/domain/shelter_directory_repository.dart';
import 'package:appdoptame/features/shelters/domain/shelter_inventory.dart';
import 'package:appdoptame/features/shelters/domain/shelter_inventory_repository.dart';
import 'package:appdoptame/features/shelters/domain/update_pet_profile.dart';
import 'package:appdoptame/features/shelters/presentation/cubit/add_pet_cubit.dart';
import 'package:appdoptame/features/shelters/presentation/cubit/edit_pet_cubit.dart';
import 'package:appdoptame/features/shelters/presentation/cubit/shelter_adoption_detail_cubit.dart';
import 'package:appdoptame/features/shelters/presentation/cubit/shelter_adoption_list_cubit.dart';
import 'package:appdoptame/features/shelters/presentation/cubit/shelter_directory_cubit.dart';
import 'package:appdoptame/features/shelters/presentation/cubit/shelter_inventory_cubit.dart';
import 'package:appdoptame/features/shelters/presentation/pet_photo_picker.dart';
import 'package:appdoptame/main.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import 'fake_pet_creation.dart';
import 'fake_shelter_adoptions.dart';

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
  AuthAccount? _account;
  Future<AuthAccount> Function(String email, String password)? authenticate;
  Future<AccountAccess> Function(AuthAccount?)? checkAccess;
  AuthFailure? signOutFailure;
  int signOutCalls = 0;

  MyApp buildApp({
    ShelterInventoryRepository? inventoryRepository,
    ShelterAdoptionRepository? adoptionRepository,
  }) {
    registerFeatureCubits(
      inventoryRepository: inventoryRepository,
      adoptionRepository: adoptionRepository,
    );
    return MyApp(createSessionCubit: createSessionCubit);
  }

  void registerFeatureCubits({
    ShelterInventoryRepository? inventoryRepository,
    ShelterAdoptionRepository? adoptionRepository,
    ShelterDirectoryRepository? directoryRepository,
    CreatePetUseCase? createPet,
    UpdatePetProfile? updatePet,
    PetPhotoPicker? photoPicker,
  }) {
    getIt.pushNewScope(
      init: (locator) {
        final petBackend = FakePetBackend();
        locator.registerSingleton<PetPhotoPicker>(
          photoPicker ?? FakePetPhotoPicker(),
        );
        locator.registerFactory<LoginCubit>(createLoginCubit);
        locator.registerFactory(
          () => ShelterDirectoryCubit(
            LoadShelterDirectory(
              directoryRepository ??
                  FakeShelterDirectoryRepository(() async => []),
            ),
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

  LoginCubit createLoginCubit() => LoginCubit(SignIn(this));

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
  Future<void> signIn({required String email, required String password}) async {
    final authenticate = this.authenticate;
    setAccount(
      authenticate == null
          ? AuthAccount(id: email, email: email)
          : await authenticate(email, password),
    );
  }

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

  Future<void> dispose() => _changes.close();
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
    required int offset,
    required int pageSize,
  }) => load();
}

Future<GoRouter> pumpSignedInApp(
  WidgetTester tester, {
  required String initialLocation,
  FakeAuthRepository? auth,
  ShelterInventoryRepository? inventoryRepository,
  ShelterAdoptionRepository? adoptionRepository,
  ShelterDirectoryRepository? directoryRepository,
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
    inventoryRepository: inventoryRepository,
    adoptionRepository: adoptionRepository,
    directoryRepository: directoryRepository,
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

  final sessionState = ValueNotifier(session.state);
  final subscription = session.stream.listen(
    (state) => sessionState.value = state,
  );
  final router = AppRouter.createRouter(
    initialLocation: initialLocation,
    sessionState: sessionState,
  );
  addTearDown(() async {
    await subscription.cancel();
    router.dispose();
    sessionState.dispose();
    await session.close();
    await repository.dispose();
  });
  await tester.pumpWidget(
    BlocProvider.value(
      value: session,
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
