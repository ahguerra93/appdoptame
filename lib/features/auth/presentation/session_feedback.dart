import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'cubit/session_cubit.dart';

class SessionFeedback extends StatelessWidget {
  const SessionFeedback({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return BlocListener<SessionCubit, SessionState>(
      listenWhen: (_, current) =>
          current is SessionSignedIn && current.signOutFailed,
      listener: (context, _) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('No pudimos cerrar sesión. Inténtalo de nuevo.'),
          ),
        );
      },
      child: child,
    );
  }
}
