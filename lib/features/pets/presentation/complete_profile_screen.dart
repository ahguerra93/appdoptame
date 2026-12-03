import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../app_colors.dart';
import '../../../app_text_styles.dart';
import '../../../common/app_dimens.dart';
import '../../../common/widgets/app_wordmark.dart';
import '../../../config/routing/router.dart';

class CompleteProfileScreen extends StatelessWidget {
  const CompleteProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final legalStyle = TextStyle(
      color: theme.brightness == Brightness.dark
          ? scheme.primary
          : AppColors.favoritesBlue,
      decoration: TextDecoration.underline,
      fontWeight: FontWeight.w700,
    );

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
              padding: const EdgeInsets.fromLTRB(
                AppDimens.space24,
                AppDimens.space32,
                AppDimens.space24,
                AppDimens.space32,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: AppDimens.space24,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    spacing: AppDimens.space16,
                    children: [
                      Semantics(
                        header: true,
                        child: Text(
                          'Completa tus datos',
                          style: AppTextStyles.greeting.copyWith(
                            fontSize: 40,
                            color: scheme.onSurface,
                          ),
                        ),
                      ),
                      Text(
                        'Ingresa la información para estar más cerca de tu huellita.',
                        style: theme.textTheme.titleMedium,
                      ),
                    ],
                  ),
                  const _ProfileField(
                    label: 'Nombre',
                    placeholder: 'Tu nombre',
                    icon: Icons.person_rounded,
                  ),
                  const _ProfileField(
                    label: 'Primer apellido',
                    placeholder: 'Tu primer apellido',
                    icon: Icons.person_rounded,
                  ),
                  const _ProfileField(
                    label: 'Segundo apellido',
                    placeholder: 'Tu segundo apellido',
                    icon: Icons.person_rounded,
                  ),
                  const _ProfileField(
                    label: 'Número celular',
                    placeholder: 'Ingresa 10 dígitos',
                    icon: Icons.phone_android_rounded,
                    example: 'Ej: 55 0000 0000',
                  ),
                  const _ProfileField(
                    label: 'Fecha de nacimiento',
                    placeholder: 'DD/MM/AAAA',
                    icon: Icons.cake_rounded,
                  ),
                  const _ProfileField(
                    label: 'Dirección',
                    placeholder: 'Ingresa tu dirección',
                    icon: Icons.location_on_rounded,
                  ),
                  LayoutBuilder(
                    builder: (context, constraints) {
                      const postalCode = _ProfileField(
                        placeholder: 'Código postal',
                      );
                      const city = _ProfileField(placeholder: 'Ciudad');
                      final scaledFontSize = MediaQuery.textScalerOf(context)
                          .scale(theme.textTheme.bodyLarge!.fontSize!);
                      if (constraints.maxWidth < scaledFontSize * 22) {
                        return const Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          spacing: AppDimens.space8,
                          children: [postalCode, city],
                        );
                      }
                      return const Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        spacing: AppDimens.space8,
                        children: [
                          Expanded(child: postalCode),
                          Expanded(child: city),
                        ],
                      );
                    },
                  ),
                  const _ProfileConsent(
                    text: TextSpan(
                      text:
                          'Estoy de acuerdo con que el refugio visite mi '
                          'domicilio para confirmar mi información.',
                    ),
                  ),
                  _ProfileConsent(
                    text: TextSpan(
                      text: 'Acepto la ',
                      children: [
                        TextSpan(
                          text: 'Política de privacidad',
                          style: legalStyle,
                        ),
                        const TextSpan(text: ' y '),
                        TextSpan(text: 'Condiciones', style: legalStyle),
                        const TextSpan(text: ' de Appdóptame.'),
                      ],
                    ),
                  ),
                  FilledButton(
                    onPressed: () =>
                        context.pushNamed(AppRoutes.idVerificationName),
                    child: const Text('Guardar'),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _ProfileField extends StatelessWidget {
  const _ProfileField({
    required this.placeholder,
    this.label,
    this.icon,
    this.example,
  });

  final String placeholder;
  final String? label;
  final IconData? icon;
  final String? example;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final mutedColor = theme.inputDecorationTheme.hintStyle?.color;

    return MergeSemantics(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppDimens.space8,
        children: [
          if (label case final text?)
            Padding(
              padding: const EdgeInsetsDirectional.only(
                start: AppDimens.space16,
              ),
              child: Text(text, style: theme.textTheme.titleMedium),
            ),
          InputDecorator(
            decoration: InputDecoration(
              prefixIcon: icon == null ? null : Icon(icon),
            ),
            child: Text(
              placeholder,
              style: theme.textTheme.bodyLarge?.copyWith(color: mutedColor),
            ),
          ),
          if (example case final text?)
            Padding(
              padding: const EdgeInsetsDirectional.only(
                start: AppDimens.space16,
              ),
              child: Text(
                text,
                style: theme.textTheme.bodySmall?.copyWith(color: mutedColor),
              ),
            ),
        ],
      ),
    );
  }
}

class _ProfileConsent extends StatelessWidget {
  const _ProfileConsent({required this.text});

  final TextSpan text;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return MergeSemantics(
      child: Semantics(
        checked: false,
        enabled: false,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: AppDimens.space8,
          children: [
            Icon(
              Icons.radio_button_unchecked,
              color: theme.colorScheme.onSurfaceVariant,
            ),
            Expanded(child: Text.rich(text, style: theme.textTheme.bodyLarge)),
          ],
        ),
      ),
    );
  }
}
