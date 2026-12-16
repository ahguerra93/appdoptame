import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../config/routing/router.dart';
import 'shelter_onboarding_step.dart';

class ShelterApprovalScreen extends StatelessWidget {
  const ShelterApprovalScreen({super.key});

  @override
  Widget build(BuildContext context) => ShelterOnboardingStep(
    title: 'En espera de aprobación',
    description:
        'Ya recibimos tus documentos. Por ahora, solo queda esperar '
        'el resultado de la revisión.',
    children: [
      FilledButton(
        onPressed: () => context.go(AppRoutes.home),
        child: const Text('Volver a inicio'),
      ),
    ],
  );
}
