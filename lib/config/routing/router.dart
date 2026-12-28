import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';

import '../../features/admin/presentation/admin_identity_review_screen.dart';
import '../../features/admin/presentation/admin_request_detail_screen.dart';
import '../../features/admin/presentation/admin_review_screens.dart';
import '../../features/admin/presentation/admin_shell.dart';
import '../../features/auth/domain/account_access.dart';
import '../../features/auth/presentation/cubit/session_cubit.dart';
import '../../features/auth/presentation/login_screen.dart';
import '../../features/auth/presentation/registration_screen.dart';
import '../../features/auth/presentation/session_screen.dart';
import '../../features/pets/domain/pet_catalog_filters.dart';
import '../../features/pets/presentation/adoption_overview_screen.dart';
import '../../features/pets/presentation/catalog_pet_detail_screen.dart';
import '../../features/pets/presentation/complete_profile_screen.dart';
import '../../features/pets/presentation/favorite_pets_screen.dart';
import '../../features/pets/presentation/home_screen.dart';
import '../../features/pets/presentation/id_verification_screen.dart';
import '../../features/pets/presentation/pet_detail_screen.dart';
import '../../features/pets/presentation/pet_filters_screen.dart';
import '../../features/pets/presentation/pets_dashboard_screen.dart';
import '../../features/pets/presentation/pets_tab_shell.dart';
import '../../features/shelters/presentation/shelter_add_dog_screen.dart';
import '../../features/shelters/presentation/adopter_identity_review_screen.dart';
import '../../features/shelters/presentation/shelter_adoption_detail_screen.dart';
import '../../features/shelters/presentation/shelter_approval_screen.dart';
import '../../features/shelters/presentation/shelter_data_screen.dart';
import '../../features/shelters/presentation/shelter_photos_screen.dart';
import '../../features/shelters/presentation/shelter_info_screen.dart';
import '../../features/shelters/presentation/shelter_dog_detail_screen.dart';
import '../../features/shelters/presentation/shelter_dogs_screen.dart';
import '../../features/shelters/presentation/shelter_edit_dog_screen.dart';
import '../../features/shelters/presentation/shelter_identity_screen.dart';
import '../../features/shelters/presentation/shelter_overview_screen.dart';
import '../../features/shelters/presentation/shelter_requests_screen.dart';
import '../../features/shelters/presentation/shelter_tab_shell.dart';

abstract final class AppRoutes {
  static const session = '/sesion';
  static const login = '/login';
  static const _registrationSegment = 'registro';
  static const registration = '$login/$_registrationSegment';
  static const home = '/inicio';
  static const pets = '/pets';
  static const favorites = '/favoritos';
  static const petFiltersName = 'pet-filters';
  static const petFilters = 'filtros';
  static const petDetailName = 'pet-detail';
  static const petId = 'petId';
  static const petDetail = ':$petId';
  static const bimba = 'bimba';
  static const adoptionOverviewName = 'adoption-overview';
  static const adoption = 'adopcion';
  static const completeProfileName = 'complete-profile';
  static const completeProfile = 'completar-perfil';
  static const idVerificationName = 'id-verification';
  static const idVerification = 'verificar-identidad';
  static const adoptionRequestId = 'requestId';
  static const shelter = 'refugio';
  static const shelterOverviewName = 'shelter-overview';
  static const shelterProfileName = 'shelter-profile';
  static const shelterData = 'datos-del-refugio';
  static const shelterDataName = 'shelter-data';
  static const shelterPhotosName = 'shelter-photos';
  static const shelterPhotos = 'fotos';
  static const shelterVerificationName = 'shelter-verification';
  static const managedShelterVerificationName = 'managed-shelter-verification';
  static const shelterRegistrationId = 'shelterId';
  static const shelterApproval = 'aprobacion';
  static const shelterApprovalName = 'shelter-approval';
  static const shelterRequests = '/refugio/solicitudes';
  static const shelterInfoName = 'shelter-info';
  static const shelterInfo = 'informacion';
  static const shelterDogs = '/refugio/perros';
  static const shelterAddDog = 'nuevo';
  static const shelterAddDogName = 'shelter-add-dog';
  static const shelterPetId = 'petId';
  static const shelterDogDetail = 'ficha/:$shelterPetId';
  static const shelterDogDetailName = 'shelter-dog-detail';
  static const shelterEditDog = 'editar';
  static const shelterEditDogName = 'shelter-edit-dog';
  static const shelterAdoptionId = 'adoptionId';
  static const shelterAdoptionDetail = ':$shelterAdoptionId';
  static const shelterAdopterIdentity = 'identidad';
  static const shelterRequestDetailName = 'shelter-request-detail';
  static const shelterInProgressDetailName = 'shelter-in-progress-detail';
  static const _admin = 'administracion';
  static const adminShelters = '/$_admin/refugios';
  static const _legacyAdminAdoptions = '/$_admin/adopciones';
  static const adminRequestId = 'requestId';
  static const adminRequestDetail = ':$adminRequestId';
  static const adminShelterDetailName = 'admin-shelter-detail';
  static const adminIdentityReview = 'identidad';
  static const adminIdentityReviewName = 'admin-identity-review';
}

abstract final class AppRouter {
  static GoRouter createRouter({
    required ValueListenable<SessionState> sessionState,
    String initialLocation = AppRoutes.login,
  }) {
    final rootNavigatorKey = GlobalKey<NavigatorState>();
    return GoRouter(
      navigatorKey: rootNavigatorKey,
      initialLocation: initialLocation,
      refreshListenable: sessionState,
      redirect: (_, state) => _sessionRedirect(sessionState.value, state.uri),
      routes: <RouteBase>[
        GoRoute(
          path: AppRoutes.session,
          builder: (_, _) => const SessionScreen(),
        ),
        GoRoute(
          path: AppRoutes.login,
          builder: (_, _) => const LoginScreen(),
          routes: [
            GoRoute(
              path: AppRoutes._registrationSegment,
              builder: (_, _) => const RegistrationScreen(),
            ),
          ],
        ),
        StatefulShellRoute.indexedStack(
          builder: (_, _, navigationShell) => navigationShell,
          branches: [
            _adopterMode(rootNavigatorKey),
            _shelterMode(rootNavigatorKey),
            _adminMode(),
          ],
        ),
      ],
    );
  }

  static String? _sessionRedirect(SessionState session, Uri uri) {
    final path = uri.path;
    final mode = uri.pathSegments.firstOrNull?.toLowerCase();
    final isAuthEntry =
        path == AppRoutes.login || path == AppRoutes.registration;
    final isLandingEntry = isAuthEntry || path == AppRoutes.session;
    return switch (session) {
      SessionRestoring() ||
      SessionUnavailable() ||
      SessionPreparingProfile() ||
      SessionProfileUnavailable() =>
        path == AppRoutes.session ? null : AppRoutes.session,
      SessionSignedOut() => isAuthEntry ? null : AppRoutes.login,
      SessionSignedIn(:final access, :final accessCheckFailed)
          when isLandingEntry =>
        access == null && !accessCheckFailed
            ? (path == AppRoutes.session ? null : AppRoutes.session)
            : _landingLocation(access),
      SessionSignedIn(:final access) when mode == AppRoutes.shelter =>
        _shelterRedirect(access),
      SessionSignedIn(:final access) =>
        mode == AppRoutes._admin &&
                access?.allows(AccountPermission.admin) != true
            ? AppRoutes.home
            : null,
    };
  }

  static String? _shelterRedirect(AccountAccess? access) {
    if (access?.allows(AccountPermission.manageShelters) == true) return null;
    final shelterId = access?.incompleteShelterId;
    if (shelterId == null) return AppRoutes.home;
    return Uri(
      path: '${AppRoutes.home}/${AppRoutes.shelter}',
      queryParameters: {AppRoutes.shelterRegistrationId: shelterId},
    ).toString();
  }

  static String _landingLocation(AccountAccess? access) {
    if (access?.allows(AccountPermission.admin) == true) {
      return AppRoutes.adminShelters;
    }
    if (access?.allows(AccountPermission.manageShelters) == true) {
      return AppRoutes.shelterRequests;
    }
    return AppRoutes.home;
  }

  static StatefulShellBranch _adopterMode(
    GlobalKey<NavigatorState> rootNavigatorKey,
  ) {
    return StatefulShellBranch(
      routes: [
        StatefulShellRoute.indexedStack(
          builder: (_, _, navigationShell) =>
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
                      builder: (context, state) => ShelterOverviewScreen(
                        shelterId: state
                            .uri
                            .queryParameters[AppRoutes.shelterRegistrationId],
                      ),
                      routes: [
                        GoRoute(
                          parentNavigatorKey: rootNavigatorKey,
                          path: AppRoutes.completeProfile,
                          name: AppRoutes.shelterProfileName,
                          builder: (context, state) {
                            final shelterId =
                                state.uri.queryParameters[AppRoutes
                                    .shelterRegistrationId];
                            return CompleteProfileScreen.shelter(
                              shelterId: shelterId,
                              onContinue: () => context.pushNamed(
                                shelterId == null
                                    ? AppRoutes.shelterDataName
                                    : AppRoutes.shelterApprovalName,
                                extra: shelterId == null
                                    ? null
                                    : ShelterApprovalOrigin
                                          .registrationCompleted,
                                queryParameters: {
                                  AppRoutes.shelterRegistrationId: ?shelterId,
                                },
                              ),
                            );
                          },
                          routes: [
                            GoRoute(
                              parentNavigatorKey: rootNavigatorKey,
                              path: AppRoutes.shelterData,
                              name: AppRoutes.shelterDataName,
                              builder: (context, state) => ShelterDataScreen(
                                shelterId:
                                    state.uri.queryParameters[AppRoutes
                                        .shelterRegistrationId],
                              ),
                            ),
                            GoRoute(
                              parentNavigatorKey: rootNavigatorKey,
                              path:
                                  '${AppRoutes.shelterData}/${AppRoutes.shelterPhotos}',
                              name: AppRoutes.shelterPhotosName,
                              builder: (context, state) => ShelterPhotosScreen(
                                shelterId:
                                    state.uri.queryParameters[AppRoutes
                                        .shelterRegistrationId],
                              ),
                            ),
                            // Preserve the verification URL with profile as its Back destination.
                            GoRoute(
                              parentNavigatorKey: rootNavigatorKey,
                              path:
                                  '${AppRoutes.shelterData}/${AppRoutes.idVerification}',
                              name: AppRoutes.shelterVerificationName,
                              builder: (context, state) =>
                                  ShelterIdentityScreen(
                                    shelterId:
                                        state.uri.queryParameters[AppRoutes
                                            .shelterRegistrationId],
                                  ),
                            ),
                            GoRoute(
                              parentNavigatorKey: rootNavigatorKey,
                              path:
                                  '${AppRoutes.shelterData}/${AppRoutes.idVerification}/${AppRoutes.shelterApproval}',
                              name: AppRoutes.shelterApprovalName,
                              builder: (context, state) =>
                                  ShelterApprovalScreen(
                                    justCompletedRegistration:
                                        state.extra ==
                                        ShelterApprovalOrigin
                                            .registrationCompleted,
                                    shelterId:
                                        state.uri.queryParameters[AppRoutes
                                            .shelterRegistrationId],
                                  ),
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
                      path: AppRoutes.petDetail,
                      name: AppRoutes.petDetailName,
                      builder: (_, state) {
                        final petId = state.pathParameters[AppRoutes.petId]!;
                        return petId == AppRoutes.bimba
                            ? const PetDetailScreen()
                            : CatalogPetDetailScreen(petId: petId);
                      },
                      routes: [
                        GoRoute(
                          parentNavigatorKey: rootNavigatorKey,
                          path: AppRoutes.adoption,
                          name: AppRoutes.adoptionOverviewName,
                          redirect: (context, state) =>
                              state.pathParameters[AppRoutes.petId] ==
                                  AppRoutes.bimba
                              ? state.namedLocation(
                                  AppRoutes.petDetailName,
                                  pathParameters: {
                                    AppRoutes.petId: AppRoutes.bimba,
                                  },
                                )
                              : null,
                          builder: (context, state) => AdoptionOverviewScreen(
                            petId: state.pathParameters[AppRoutes.petId]!,
                          ),
                          routes: [
                            GoRoute(
                              parentNavigatorKey: rootNavigatorKey,
                              path: AppRoutes.completeProfile,
                              name: AppRoutes.completeProfileName,
                              builder: (context, state) =>
                                  CompleteProfileScreen(
                                    petId:
                                        state.pathParameters[AppRoutes.petId]!,
                                  ),
                              routes: [
                                GoRoute(
                                  parentNavigatorKey: rootNavigatorKey,
                                  path: AppRoutes.idVerification,
                                  name: AppRoutes.idVerificationName,
                                  redirect: (context, state) {
                                    final requestId =
                                        state.uri.queryParameters[AppRoutes
                                            .adoptionRequestId];
                                    if (requestId?.trim().isNotEmpty == true) {
                                      return null;
                                    }
                                    return state.namedLocation(
                                      AppRoutes.completeProfileName,
                                      pathParameters: state.pathParameters,
                                    );
                                  },
                                  builder: (context, state) =>
                                      IdVerificationScreen(
                                        petId: state
                                            .pathParameters[AppRoutes.petId]!,
                                        requestId:
                                            state.uri.queryParameters[AppRoutes
                                                .adoptionRequestId]!,
                                      ),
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

  static StatefulShellBranch _shelterMode(
    GlobalKey<NavigatorState> rootNavigatorKey,
  ) => StatefulShellBranch(
    routes: [
      StatefulShellRoute.indexedStack(
        builder: (_, _, navigationShell) =>
            ShelterTabShell(navigationShell: navigationShell),
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.shelterRequests,
                builder: (context, state) => ShelterRequestsScreen(
                  justCompletedRegistration:
                      state.extra ==
                      ShelterApprovalOrigin.registrationCompleted,
                ),
                routes: [
                  GoRoute(
                    parentNavigatorKey: rootNavigatorKey,
                    path: AppRoutes.shelterInfo,
                    name: AppRoutes.shelterInfoName,
                    builder: (_, _) => const ShelterInfoScreen(),
                  ),
                  GoRoute(
                    parentNavigatorKey: rootNavigatorKey,
                    path: AppRoutes.idVerification,
                    name: AppRoutes.managedShelterVerificationName,
                    redirect: (_, state) {
                      final id = state
                          .uri
                          .queryParameters[AppRoutes.shelterRegistrationId];
                      return id == null || id.trim().isEmpty
                          ? AppRoutes.shelterRequests
                          : null;
                    },
                    builder: (_, state) => ShelterIdentityScreen(
                      shelterId: state
                          .uri
                          .queryParameters[AppRoutes.shelterRegistrationId],
                      fromManagement: true,
                    ),
                  ),
                  _adoptionDetailRoute(AppRoutes.shelterRequestDetailName),
                ],
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.shelterDogs,
                builder: (_, _) => const ShelterDogsPage(),
                routes: [
                  GoRoute(
                    parentNavigatorKey: rootNavigatorKey,
                    path: AppRoutes.shelterAddDog,
                    name: AppRoutes.shelterAddDogName,
                    builder: (context, state) => const ShelterAddDogScreen(),
                  ),
                  GoRoute(
                    parentNavigatorKey: rootNavigatorKey,
                    path: AppRoutes.shelterDogDetail,
                    name: AppRoutes.shelterDogDetailName,
                    builder: (context, state) => ShelterDogDetailScreen(
                      key: switch (state.extra) {
                        final UniqueKey key => key,
                        _ => null,
                      },
                      petId: state.pathParameters[AppRoutes.shelterPetId]!,
                      preview: switch (state.extra) {
                        final ShelterDogDetailPreview preview => preview,
                        _ => null,
                      },
                    ),
                    routes: [
                      GoRoute(
                        parentNavigatorKey: rootNavigatorKey,
                        path: AppRoutes.shelterEditDog,
                        name: AppRoutes.shelterEditDogName,
                        builder: (_, state) => ShelterEditDogScreen(
                          petId: state.pathParameters[AppRoutes.shelterPetId]!,
                        ),
                      ),
                    ],
                  ),
                  _adoptionDetailRoute(AppRoutes.shelterInProgressDetailName),
                ],
              ),
            ],
          ),
        ],
      ),
    ],
  );

  static GoRoute _adoptionDetailRoute(String name) => GoRoute(
    path: AppRoutes.shelterAdoptionDetail,
    name: name,
    builder: (context, state) => ShelterAdoptionDetailScreen(
      adoptionId: state.pathParameters[AppRoutes.shelterAdoptionId]!,
    ),
    routes: [
      GoRoute(
        path: AppRoutes.shelterAdopterIdentity,
        builder: (_, state) => AdopterIdentityReviewScreen(
          requestId: state.pathParameters[AppRoutes.shelterAdoptionId]!,
        ),
      ),
    ],
  );

  static StatefulShellBranch _adminMode() => StatefulShellBranch(
    routes: [
      ShellRoute(
        builder: (_, _, child) => AdminShell(child: child),
        routes: [
          GoRoute(
            path: AppRoutes.adminShelters,
            builder: (_, _) => const AdminRequestsScreen(),
            routes: [
              GoRoute(
                path: AppRoutes.adminRequestDetail,
                name: AppRoutes.adminShelterDetailName,
                builder: (_, state) => AdminRequestDetailScreen(
                  requestId: state.pathParameters[AppRoutes.adminRequestId]!,
                ),
                routes: [
                  GoRoute(
                    path: AppRoutes.adminIdentityReview,
                    name: AppRoutes.adminIdentityReviewName,
                    builder: (_, state) => AdminIdentityReviewScreen(
                      requestId:
                          state.pathParameters[AppRoutes.adminRequestId]!,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
      GoRoute(
        path: AppRoutes._legacyAdminAdoptions,
        redirect: (_, _) => AppRoutes.adminShelters,
        routes: [
          GoRoute(
            path: AppRoutes.adminRequestDetail,
            redirect: (_, _) => AppRoutes.adminShelters,
          ),
        ],
      ),
    ],
  );
}
