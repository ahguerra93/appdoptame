import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../app_text_styles.dart';
import '../../../common/app_dimens.dart';
import '../../../common/widgets/app_wordmark.dart';
import '../../../common/widgets/onboarding_overview_screen.dart';
import '../../../common/widgets/onboarding_preview_field.dart';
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

class ShelterDataScreen extends StatelessWidget {
  const ShelterDataScreen({super.key});

  @override
  Widget build(BuildContext context) => _ShelterStepScreen(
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

class ShelterApprovalScreen extends StatelessWidget {
  const ShelterApprovalScreen({super.key});

  @override
  Widget build(BuildContext context) => _ShelterStepScreen(
    title: 'En espera de aprobación',
    description:
        'Vista previa del estado que verás mientras se revisa la '
        'solicitud de tu refugio.',
    children: [
      FilledButton(
        onPressed: () => context.go(AppRoutes.home),
        child: const Text('Volver a inicio'),
      ),
    ],
  );
}

class _ShelterStepScreen extends StatelessWidget {
  const _ShelterStepScreen({
    required this.title,
    required this.description,
    required this.children,
  });

  final String title;
  final String description;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return Scaffold(
      appBar: AppBar(
        backgroundColor: theme.scaffoldBackgroundColor,
        scrolledUnderElevation: 0,
        centerTitle: true,
        title: const FittedBox(
          fit: BoxFit.scaleDown,
          child: AppWordmark(fontSize: 20),
        ),
        leading: Padding(
          padding: const EdgeInsetsDirectional.only(start: AppDimens.space8),
          child: IconButton.filled(
            tooltip: 'Volver',
            style: IconButton.styleFrom(
              backgroundColor: scheme.surface,
              foregroundColor: scheme.onSurface,
            ),
            onPressed: () => context.pop(),
            icon: const BackButtonIcon(),
          ),
        ),
      ),
      body: SafeArea(
        top: false,
        child: Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 480),
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(
                horizontal: AppDimens.space24,
                vertical: AppDimens.space32,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: AppDimens.space24,
                children: [
                  Semantics(
                    header: true,
                    child: Text(
                      title,
                      style: AppTextStyles.greeting.copyWith(
                        color: scheme.onSurface,
                        fontSize: 40,
                      ),
                    ),
                  ),
                  Text(description, style: theme.textTheme.titleMedium),
                  ...children,
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
