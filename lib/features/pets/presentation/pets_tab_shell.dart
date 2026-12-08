import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../app_colors.dart';
import '../../../common/widgets/app_tab_bar.dart';
import '../../../common/widgets/profile_drawer.dart';
import '../../../config/routing/router.dart';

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
      endDrawer: selectedIndex == 0
          ? ProfileDrawer(
              switchLabel: 'Cambiar a la vista de refugio',
              switchIcon: Icons.home_work_rounded,
              onSwitchMode: () => context.go(AppRoutes.shelterRequests),
              onOpenAdmin: () => context.go(AppRoutes.adminShelters),
              onLogout: () => context.go(AppRoutes.login),
            )
          : null,
      endDrawerEnableOpenDragGesture: false,
      bottomNavigationBar: AppTabBar(
        tabs: tabs,
        selectedIndex: selectedIndex,
        onSelected: navigationShell.goBranch,
      ),
    );
  }
}
