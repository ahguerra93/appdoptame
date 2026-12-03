import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../features/auth/presentation/login_screen.dart';
import '../../features/pets/presentation/adoption_overview_screen.dart';
import '../../features/pets/presentation/complete_profile_screen.dart';
import '../../features/pets/presentation/favorite_pets_screen.dart';
import '../../features/pets/presentation/home_screen.dart';
import '../../features/pets/presentation/id_verification_screen.dart';
import '../../features/pets/presentation/pet_detail_screen.dart';
import '../../features/pets/presentation/pet_filters_screen.dart';
import '../../features/pets/presentation/pets_dashboard_screen.dart';
import '../../features/pets/presentation/pets_tab_shell.dart';
import '../../features/shelters/presentation/shelter_onboarding_screens.dart';

abstract final class AppRoutes {
  static const login = '/login';
  static const home = '/inicio';
  static const pets = '/pets';
  static const favorites = '/favoritos';
  static const petFiltersName = 'pet-filters';
  static const petFilters = 'filtros';
  static const petDetailName = 'pet-detail';
  static const bimba = 'bimba';
  static const adoptionOverviewName = 'adoption-overview';
  static const adoption = 'adopcion';
  static const completeProfileName = 'complete-profile';
  static const completeProfile = 'completar-perfil';
  static const idVerificationName = 'id-verification';
  static const idVerification = 'verificar-identidad';
  static const shelter = 'refugio';
  static const shelterOverviewName = 'shelter-overview';
  static const shelterProfileName = 'shelter-profile';
  static const shelterData = 'datos-del-refugio';
  static const shelterDataName = 'shelter-data';
  static const shelterVerificationName = 'shelter-verification';
  static const shelterApproval = 'aprobacion';
  static const shelterApprovalName = 'shelter-approval';
}

abstract final class AppRouter {
  static final GoRouter router = createRouter();

  static GoRouter createRouter({String initialLocation = AppRoutes.login}) {
    final rootNavigatorKey = GlobalKey<NavigatorState>();
    return GoRouter(
      navigatorKey: rootNavigatorKey,
      initialLocation: initialLocation,
      routes: <RouteBase>[
        GoRoute(
          path: AppRoutes.login,
          builder: (BuildContext context, GoRouterState state) =>
              const LoginScreen(),
        ),
        StatefulShellRoute.indexedStack(
          builder: (context, state, navigationShell) =>
              PetsTabShell(navigationShell: navigationShell),
          branches: [
            StatefulShellBranch(
              routes: [
                GoRoute(
                  path: AppRoutes.home,
                  builder: (context, state) => const HomeScreen(),
                  routes: [
                    GoRoute(
                      parentNavigatorKey: rootNavigatorKey,
                      path: AppRoutes.shelter,
                      name: AppRoutes.shelterOverviewName,
                      builder: (context, state) =>
                          const ShelterOverviewScreen(),
                      routes: [
                        GoRoute(
                          parentNavigatorKey: rootNavigatorKey,
                          path: AppRoutes.completeProfile,
                          name: AppRoutes.shelterProfileName,
                          builder: (context, state) =>
                              CompleteProfileScreen.shelter(
                                onContinue: () => context.pushNamed(
                                  AppRoutes.shelterDataName,
                                ),
                              ),
                          routes: [
                            GoRoute(
                              parentNavigatorKey: rootNavigatorKey,
                              path: AppRoutes.shelterData,
                              name: AppRoutes.shelterDataName,
                              builder: (context, state) =>
                                  const ShelterDataScreen(),
                              routes: [
                                GoRoute(
                                  parentNavigatorKey: rootNavigatorKey,
                                  path: AppRoutes.idVerification,
                                  name: AppRoutes.shelterVerificationName,
                                  builder: (context, state) =>
                                      IdVerificationScreen.shelter(
                                        onContinue: () => context.pushNamed(
                                          AppRoutes.shelterApprovalName,
                                        ),
                                      ),
                                  routes: [
                                    GoRoute(
                                      parentNavigatorKey: rootNavigatorKey,
                                      path: AppRoutes.shelterApproval,
                                      name: AppRoutes.shelterApprovalName,
                                      builder: (context, state) =>
                                          const ShelterApprovalScreen(),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ],
                        ),
                      ],
                    ),
                  ],
                ),
              ],
            ),
            StatefulShellBranch(
              routes: [
                GoRoute(
                  path: AppRoutes.pets,
                  builder: (context, state) => const PetsDashboardScreen(),
                  routes: [
                    GoRoute(
                      parentNavigatorKey: rootNavigatorKey,
                      path: AppRoutes.petFilters,
                      name: AppRoutes.petFiltersName,
                      builder: (context, state) => PetFiltersScreen(
                        initialSelection: state.extra is PetFilterSelection
                            ? state.extra as PetFilterSelection
                            : const PetFilterSelection(),
                      ),
                    ),
                    GoRoute(
                      parentNavigatorKey: rootNavigatorKey,
                      path: AppRoutes.bimba,
                      name: AppRoutes.petDetailName,
                      builder: (context, state) => const PetDetailScreen(),
                      routes: [
                        GoRoute(
                          parentNavigatorKey: rootNavigatorKey,
                          path: AppRoutes.adoption,
                          name: AppRoutes.adoptionOverviewName,
                          builder: (context, state) =>
                              const AdoptionOverviewScreen(),
                          routes: [
                            GoRoute(
                              parentNavigatorKey: rootNavigatorKey,
                              path: AppRoutes.completeProfile,
                              name: AppRoutes.completeProfileName,
                              builder: (context, state) =>
                                  const CompleteProfileScreen(),
                              routes: [
                                GoRoute(
                                  parentNavigatorKey: rootNavigatorKey,
                                  path: AppRoutes.idVerification,
                                  name: AppRoutes.idVerificationName,
                                  builder: (context, state) =>
                                      const IdVerificationScreen(),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ],
                    ),
                  ],
                ),
              ],
            ),
            StatefulShellBranch(
              routes: [
                GoRoute(
                  path: AppRoutes.favorites,
                  builder: (context, state) => const FavoritePetsScreen(),
                ),
              ],
            ),
          ],
        ),
      ],
    );
  }
}
