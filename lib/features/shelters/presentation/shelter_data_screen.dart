import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../common/widgets/onboarding_preview_field.dart';
import '../../../config/routing/router.dart';
import 'shelter_onboarding_step.dart';

class ShelterDataScreen extends StatelessWidget {
  const ShelterDataScreen({super.key});

  @override
  Widget build(BuildContext context) => ShelterOnboardingStep(
    title: 'Datos del refugio',
    description: 'Agrega los datos de contacto y la dirección de tu refugio.',
    children: [
      const OnboardingPreviewField(
        label: 'Nombre del refugio',
        placeholder: 'Ingresa el nombre del refugio',
        icon: Icons.home_rounded,
      ),
      const OnboardingPreviewField(
        label: 'Correo de contacto',
        placeholder: 'Ingresa el correo del refugio',
        icon: Icons.email_outlined,
      ),
      const OnboardingPreviewField(
        label: 'Teléfono',
        placeholder: 'Ingresa el teléfono del refugio',
        icon: Icons.phone_outlined,
      ),
      const OnboardingPreviewField(
        label: 'Dirección',
        placeholder: 'Ingresa la dirección del refugio',
        icon: Icons.location_on_outlined,
      ),
      const OnboardingPreviewField(placeholder: 'Código postal'),
      const OnboardingPreviewField(placeholder: 'Ciudad'),
      FilledButton(
        onPressed: () => context.pushNamed(AppRoutes.shelterVerificationName),
        child: const Text('Continuar'),
      ),
    ],
  );
}
