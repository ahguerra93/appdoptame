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
            SessionUnavailable() => _RetrySession(
              message: 'No pudimos recuperar tu sesión.',
              onRetry: context.read<SessionCubit>().retry,
            ),
            SessionProfileUnavailable() => _RetrySession(
              message: 'No pudimos preparar tu perfil.',
              onRetry: context.read<SessionCubit>().retryProfile,
            ),
            SessionPreparingProfile() => const CircularProgressIndicator(
              semanticsLabel: 'Preparando tu perfil',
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

class _RetrySession extends StatelessWidget {
  const _RetrySession({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.all(24),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      spacing: 16,
      children: [
        Text(message, textAlign: TextAlign.center),
        FilledButton(onPressed: onRetry, child: const Text('Reintentar')),
      ],
    ),
  );
}
