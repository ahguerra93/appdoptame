import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../app_colors.dart';
import '../../../common/widgets/app_tab_bar.dart';
import '../../../common/widgets/profile_drawer.dart';
import '../../../config/routing/router.dart';
import 'shelter_adoption_session.dart';

class ShelterTabShell extends StatefulWidget {
  const ShelterTabShell({required this.navigationShell, super.key});

  final StatefulNavigationShell navigationShell;

  @override
  State<ShelterTabShell> createState() => _ShelterTabShellState();
}

class _ShelterTabShellState extends State<ShelterTabShell> {
  final _session = ShelterAdoptionSession();

  @override
  void dispose() {
    _session.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final navigationShell = widget.navigationShell;
    final scheme = Theme.of(context).colorScheme;

    return Scaffold(
      endDrawer: ProfileDrawer(
        switchLabel: 'Cambiar a la vista de adopción',
        switchIcon: Icons.pets_rounded,
        onSwitchMode: () => context.go(AppRoutes.home),
        onOpenAdmin: () => context.go(AppRoutes.adminShelters),
        onLogout: () => context.go(AppRoutes.login),
      ),
      endDrawerEnableOpenDragGesture: false,
      body: ShelterAdoptionScope(session: _session, child: navigationShell),
      bottomNavigationBar: AppTabBar(
        selectedIndex: navigationShell.currentIndex,
        onSelected: navigationShell.goBranch,
        tabs: [
          (
            label: 'Solicitudes',
            icon: Icons.assignment_rounded,
            color: AppColors.primaryDark,
            foreground: Colors.white,
          ),
          (
            label: 'Perros',
            icon: Icons.pets_rounded,
            color: scheme.primary,
            foreground: scheme.onPrimary,
          ),
        ],
      ),
    );
  }
}
