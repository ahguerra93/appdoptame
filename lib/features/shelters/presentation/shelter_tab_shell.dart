import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../app_colors.dart';
import '../../../common/widgets/app_tab_bar.dart';
import '../../../common/widgets/profile_drawer.dart';
import '../../../config/routing/router.dart';
import '../../auth/domain/account_access.dart';
import '../../auth/presentation/cubit/session_cubit.dart';
import '../../auth/presentation/profile_drawer_header.dart';

class ShelterTabShell extends StatelessWidget {
  const ShelterTabShell({required this.navigationShell, super.key});

  final StatefulNavigationShell navigationShell;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final session = context.watch<SessionCubit>();
    final state = session.state;
    final access = state is SessionSignedIn ? state.access : null;
    final isAdmin = access?.allows(AccountPermission.admin) == true;
    final canManageShelters =
        access?.allows(AccountPermission.manageShelters) == true;

    return Scaffold(
      endDrawer: ProfileDrawer(
        header: state is SessionSignedIn
            ? ProfileDrawerHeader(
                key: ValueKey(state.account.id),
                accountId: state.account.id,
                showShelter: canManageShelters,
              )
            : null,
        switchLabel: 'Cambiar a la vista de adopción',
        switchIcon: Icons.pets_rounded,
        onSwitchMode: () => context.go(AppRoutes.home),
        onOpenAdmin: isAdmin ? () => context.go(AppRoutes.adminShelters) : null,
        onOpenShelterInfo: canManageShelters
            ? () => context.pushNamed(AppRoutes.shelterInfoName)
            : null,
        onLogout: session.signOut,
      ),
      endDrawerEnableOpenDragGesture: false,
      body: navigationShell,
      bottomNavigationBar: canManageShelters
          ? AppTabBar(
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
            )
          : null,
    );
  }
}
