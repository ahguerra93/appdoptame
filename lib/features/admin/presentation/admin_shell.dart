import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../common/widgets/profile_drawer.dart';
import '../../../config/routing/router.dart';
import '../../auth/presentation/cubit/session_cubit.dart';
import '../../auth/presentation/profile_drawer_header.dart';

class AdminShell extends StatelessWidget {
  const AdminShell({required this.child, super.key});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final state = context.watch<SessionCubit>().state;
    return Scaffold(
      endDrawer: ProfileDrawer(
        header: state is SessionSignedIn
            ? ProfileDrawerHeader(
                key: ValueKey(state.account.id),
                accountId: state.account.id,
              )
            : null,
        switchLabel: 'Cambiar a la vista de adopción',
        switchIcon: Icons.pets_rounded,
        onSwitchMode: () => context.go(AppRoutes.home),
        onLogout: context.read<SessionCubit>().signOut,
      ),
      endDrawerEnableOpenDragGesture: false,
      body: SafeArea(top: false, child: child),
    );
  }
}
