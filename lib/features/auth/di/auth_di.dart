import 'package:get_it/get_it.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../data/supabase_auth_repository.dart';
import '../domain/auth_repository.dart';
import '../domain/auth_use_cases.dart';
import '../presentation/cubit/login_cubit.dart';
import '../presentation/cubit/session_cubit.dart';

void registerAuth(GetIt locator) {
  locator.registerLazySingleton<AuthRepository>(
    () => SupabaseAuthRepository(locator<SupabaseClient>()),
  );
  locator.registerLazySingleton(() => WatchAccount(locator<AuthRepository>()));
  locator.registerLazySingleton(() => SignIn(locator<AuthRepository>()));
  locator.registerLazySingleton(() => SignOut(locator<AuthRepository>()));
  locator.registerLazySingleton(
    () => RefreshSession(locator<AuthRepository>()),
  );
  locator.registerLazySingleton(
    () => LoadAccountAccess(locator<AuthRepository>()),
  );
  locator.registerFactory(() => LoginCubit(locator<SignIn>()));
  locator.registerFactory(
    () => SessionCubit(
      locator<WatchAccount>(),
      locator<RefreshSession>(),
      locator<SignOut>(),
      locator<LoadAccountAccess>(),
    ),
  );
}
