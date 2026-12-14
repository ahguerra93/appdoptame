import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../app_colors.dart';
import '../../../common/widgets/app_tab_bar.dart';
import '../../../common/widgets/profile_drawer.dart';
import '../../../config/routing/router.dart';
import '../../auth/domain/account_access.dart';
import '../../auth/presentation/cubit/session_cubit.dart';

class PetsTabShell extends StatelessWidget {
  const PetsTabShell({required this.navigationShell, super.key});

  final StatefulNavigationShell navigationShell;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final selectedIndex = navigationShell.currentIndex;
    final isFavorites = selectedIndex == 2;
    final tabs = <AppTabDestination>[
      (
        label: 'Inicio',
        icon: Icons.home_rounded,
        color: AppColors.primaryDark,
        foreground: Colors.white,
      ),
      (
        label: 'Adopta',
        icon: Icons.pets_rounded,
        color: scheme.primary,
        foreground: scheme.onPrimary,
      ),
      (
        label: 'Favoritos',
        icon: Icons.favorite_rounded,
        color: AppColors.favoriteAccent,
        foreground: Colors.white,
      ),
    ];

    return Scaffold(
      backgroundColor: isFavorites && theme.brightness == Brightness.light
          ? AppColors.favoritesBackground
          : theme.scaffoldBackgroundColor,
      body: navigationShell,
      endDrawer: selectedIndex == 0 ? const _AdopterProfileDrawer() : null,
      endDrawerEnableOpenDragGesture: false,
      bottomNavigationBar: AppTabBar(
        tabs: tabs,
        selectedIndex: selectedIndex,
        onSelected: navigationShell.goBranch,
      ),
    );
  }
}

class _AdopterProfileDrawer extends StatelessWidget {
  const _AdopterProfileDrawer();

  @override
  Widget build(BuildContext context) {
    final session = context.watch<SessionCubit>();
    final state = session.state;
    final signedIn = state is SessionSignedIn ? state : null;
    final access = signedIn?.access;
    final canManageShelters =
        access?.allows(AccountPermission.manageShelters) == true;

    return ProfileDrawer(
      switchLabel: canManageShelters ? 'Cambiar a la vista de refugio' : null,
      switchIcon: Icons.home_work_rounded,
      onSwitchMode: canManageShelters
          ? () => context.go(AppRoutes.shelterRequests)
          : null,
      onOpenAdmin: access?.allows(AccountPermission.admin) == true
          ? () => context.go(AppRoutes.adminShelters)
          : null,
      onLogout: session.signOut,
      onRetryAccess: signedIn?.accessCheckFailed == true
          ? session.refreshAccess
          : null,
    );
  }
}
