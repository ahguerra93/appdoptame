import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../app_colors.dart';
import '../../../common/widgets/app_tab_bar.dart';
import '../../../common/widgets/profile_drawer.dart';
import '../../../config/routing/router.dart';
import '../../auth/domain/account_access.dart';
import '../../auth/presentation/cubit/session_cubit.dart';

class ShelterTabShell extends StatelessWidget {
  const ShelterTabShell({required this.navigationShell, super.key});

  final StatefulNavigationShell navigationShell;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final session = context.watch<SessionCubit>();
    final state = session.state;
    final isAdmin =
        state is SessionSignedIn &&
        state.access?.allows(AccountPermission.admin) == true;

    return Scaffold(
      endDrawer: ProfileDrawer(
        switchLabel: 'Cambiar a la vista de adopción',
        switchIcon: Icons.pets_rounded,
        onSwitchMode: () => context.go(AppRoutes.home),
        onOpenAdmin: isAdmin ? () => context.go(AppRoutes.adminShelters) : null,
        onLogout: session.signOut,
      ),
      endDrawerEnableOpenDragGesture: false,
      body: navigationShell,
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
