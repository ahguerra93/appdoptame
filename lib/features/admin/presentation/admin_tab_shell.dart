import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../app_colors.dart';
import '../../../common/widgets/app_tab_bar.dart';
import '../../../common/widgets/profile_drawer.dart';
import '../../../config/routing/router.dart';

class AdminTabShell extends StatelessWidget {
  const AdminTabShell({required this.navigationShell, super.key});

  final StatefulNavigationShell navigationShell;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Scaffold(
      endDrawer: ProfileDrawer(
        switchLabel: 'Cambiar a la vista de adopción',
        switchIcon: Icons.pets_rounded,
        onSwitchMode: () => context.go(AppRoutes.home),
        onLogout: () => context.go(AppRoutes.login),
      ),
      endDrawerEnableOpenDragGesture: false,
      body: navigationShell,
      bottomNavigationBar: AppTabBar(
        selectedIndex: navigationShell.currentIndex,
        onSelected: navigationShell.goBranch,
        tabs: [
          (
            label: 'Refugios',
            icon: Icons.home_work_rounded,
            color: AppColors.primaryDark,
            foreground: Colors.white,
          ),
          (
            label: 'Adopciones',
            icon: Icons.pets_rounded,
            color: scheme.primary,
            foreground: scheme.onPrimary,
          ),
        ],
      ),
    );
  }
}
