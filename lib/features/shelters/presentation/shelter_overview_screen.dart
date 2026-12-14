import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../common/widgets/onboarding_overview_screen.dart';
import '../../../config/routing/router.dart';

class ShelterOverviewScreen extends StatelessWidget {
  const ShelterOverviewScreen({super.key});

  @override
  Widget build(BuildContext context) => OnboardingOverviewScreen(
    title: 'Registra tu refugio',
    description: 'Sigue estos pasos para registrar tu refugio en Appdóptame.',
    steps: const [
      'Completa tu perfil',
      'Completa los datos del refugio',
      'Verifica tu identidad',
      'Espera la aprobación',
    ],
    onStart: () => context.pushNamed(AppRoutes.shelterProfileName),
  );
}
