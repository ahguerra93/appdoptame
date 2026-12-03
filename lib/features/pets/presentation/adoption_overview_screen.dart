import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../app_colors.dart';
import '../../../app_text_styles.dart';
import '../../../common/app_dimens.dart';
import '../../../common/widgets/app_wordmark.dart';
import '../../../config/routing/router.dart';

class AdoptionOverviewScreen extends StatelessWidget {
  const AdoptionOverviewScreen({super.key});

  static const _steps = [
    'Completa tus datos 👀',
    'Sube tus documentos y verifica tu identidad ✍️',
    'Espera a que tu solicitud se apruebe ✅',
    'Periodo de prueba 🐶❤️',
  ];

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return Scaffold(
      appBar: AppBar(
        backgroundColor: theme.scaffoldBackgroundColor,
        scrolledUnderElevation: 0,
        centerTitle: true,
        title: const AppWordmark(fontSize: 20),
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
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 480),
            child: LayoutBuilder(
              builder: (context, constraints) => SingleChildScrollView(
                child: ConstrainedBox(
                  constraints: BoxConstraints(minHeight: constraints.maxHeight),
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(
                      AppDimens.space24,
                      AppDimens.space32,
                      AppDimens.space24,
                      AppDimens.space32,
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Semantics(
                              header: true,
                              child: Text(
                                '¡Felicidades!',
                                style: AppTextStyles.greeting.copyWith(
                                  fontSize: 40,
                                  color: scheme.onSurface,
                                ),
                              ),
                            ),
                            const SizedBox(height: AppDimens.space16),
                            Text(
                              'Sigue estos pasos para pronto estar con tu huellita.',
                              style: theme.textTheme.titleMedium?.copyWith(
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                        ),
                        Padding(
                          padding: const EdgeInsets.symmetric(
                            vertical: AppDimens.space32,
                          ),
                          child: Column(
                            children: [
                              for (
                                var index = 0;
                                index < _steps.length;
                                index++
                              )
                                _AdoptionStep(
                                  number: index + 1,
                                  label: _steps[index],
                                  hasNext: index + 1 < _steps.length,
                                ),
                            ],
                          ),
                        ),
                        FilledButton(
                          style: FilledButton.styleFrom(
                            foregroundColor:
                                theme.brightness == Brightness.light
                                ? scheme.onSurface
                                : scheme.onPrimary,
                          ),
                          onPressed: () =>
                              context.pushNamed(AppRoutes.completeProfileName),
                          child: const Text('Comenzar'),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _AdoptionStep extends StatelessWidget {
  const _AdoptionStep({
    required this.number,
    required this.label,
    required this.hasNext,
  });

  final int number;
  final String label;
  final bool hasNext;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final isCurrent = number == 1;
    final green = theme.brightness == Brightness.dark
        ? const Color(0xFFACE39F)
        : const Color(0xFF34702A);
    final semantic = theme.extension<AppSemanticColors>();

    return MergeSemantics(
      child: Semantics(
        selected: isCurrent ? true : null,
        child: IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Column(
                children: [
                  Container(
                    width: 36,
                    height: 36,
                    padding: const EdgeInsets.all(AppDimens.space4),
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: isCurrent
                          ? semantic?.chipGreen ?? scheme.surface
                          : scheme.surfaceContainerHighest,
                      border: isCurrent ? Border.all(color: green) : null,
                    ),
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        '$number',
                        style: theme.textTheme.labelLarge?.copyWith(
                          fontWeight: FontWeight.w800,
                          color: isCurrent ? green : scheme.onSurfaceVariant,
                        ),
                      ),
                    ),
                  ),
                  if (hasNext)
                    Expanded(
                      child: SizedBox(
                        width: 1,
                        child: ColoredBox(color: scheme.outline),
                      ),
                    ),
                ],
              ),
              const SizedBox(width: AppDimens.space16),
              Expanded(
                child: Padding(
                  padding: EdgeInsets.only(
                    top: AppDimens.space8,
                    bottom: hasNext ? AppDimens.space24 : 0,
                  ),
                  child: Text(
                    label,
                    style: theme.textTheme.titleLarge?.copyWith(
                      fontWeight: isCurrent ? FontWeight.w800 : FontWeight.w500,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
