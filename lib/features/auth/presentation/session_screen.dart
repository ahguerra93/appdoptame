import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'cubit/session_cubit.dart';

class SessionScreen extends StatelessWidget {
  const SessionScreen({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
    body: SafeArea(
      child: Center(
        child: BlocBuilder<SessionCubit, SessionState>(
          builder: (context, state) => switch (state) {
            SessionUnavailable() => Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                spacing: 16,
                children: [
                  const Text(
                    'No pudimos recuperar tu sesión.',
                    textAlign: TextAlign.center,
                  ),
                  FilledButton(
                    onPressed: context.read<SessionCubit>().retry,
                    child: const Text('Reintentar'),
                  ),
                ],
              ),
            ),
            _ => const CircularProgressIndicator(
              semanticsLabel: 'Recuperando sesión',
            ),
          },
        ),
      ),
    ),
  );
}
