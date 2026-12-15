import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../common/widgets/onboarding_overview_screen.dart';
import '../../../config/routing/router.dart';

class AdoptionOverviewScreen extends StatelessWidget {
  const AdoptionOverviewScreen({super.key, required this.petId});

  final String petId;

  static const _steps = [
    'Completa tus datos 👀',
    'Sube tus documentos y verifica tu identidad ✍️',
    'Espera a que tu solicitud se apruebe ✅',
    'Periodo de prueba 🐶❤️',
  ];

  @override
  Widget build(BuildContext context) => OnboardingOverviewScreen(
    title: '¡Felicidades!',
    description: 'Sigue estos pasos para pronto estar con tu huellita.',
    steps: _steps,
    onStart: () => context.pushNamed(
      AppRoutes.completeProfileName,
      pathParameters: {AppRoutes.petId: petId},
    ),
  );
}
