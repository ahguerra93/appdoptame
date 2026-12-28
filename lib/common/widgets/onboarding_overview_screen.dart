import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../app_colors.dart';
import '../../app_text_styles.dart';
import '../app_dimens.dart';
import 'app_wordmark.dart';

class OnboardingOverviewScreen extends StatelessWidget {
  const OnboardingOverviewScreen({
    super.key,
    required this.title,
    required this.description,
    required this.steps,
    required this.onStart,
    this.actionLabel = 'Comenzar',
    this.currentStepIndex = 0,
    this.completedStepIndexes = const {},
    this.checklistPlaceholder,
  });

  final String title;
  final String description;
  final List<String> steps;
  final VoidCallback? onStart;
  final String actionLabel;
  final int? currentStepIndex;
  final Set<int> completedStepIndexes;
  final Widget? checklistPlaceholder;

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
                                title,
                                style: AppTextStyles.greeting.copyWith(
                                  fontSize: 40,
                                  color: scheme.onSurface,
                                ),
                              ),
                            ),
                            const SizedBox(height: AppDimens.space16),
                            Text(
                              description,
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
                          child:
                              checklistPlaceholder ??
                              Column(
                                children: [
                                  for (
                                    var index = 0;
                                    index < steps.length;
                                    index++
                                  )
                                    _OnboardingStep(
                                      number: index + 1,
                                      label: steps[index],
                                      hasNext: index + 1 < steps.length,
                                      isCurrent: index == currentStepIndex,
                                      isCompleted: completedStepIndexes
                                          .contains(index),
                                    ),
                                ],
                              ),
                        ),
                        if (onStart == null)
                          const SizedBox.shrink()
                        else
                          FilledButton(
                            style: FilledButton.styleFrom(
                              foregroundColor:
                                  theme.brightness == Brightness.light
                                  ? scheme.onSurface
                                  : scheme.onPrimary,
                            ),
                            onPressed: onStart,
                            child: Text(actionLabel),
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

class _OnboardingStep extends StatelessWidget {
  const _OnboardingStep({
    required this.number,
    required this.label,
    required this.hasNext,
    required this.isCurrent,
    required this.isCompleted,
  });

  final int number;
  final String label;
  final bool hasNext;
  final bool isCurrent;
  final bool isCompleted;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final isHighlighted = isCurrent || isCompleted;
    final green = theme.brightness == Brightness.dark
        ? const Color(0xFFACE39F)
        : const Color(0xFF34702A);
    final semantic = theme.extension<AppSemanticColors>();

    return MergeSemantics(
      child: Semantics(
        selected: isCurrent ? true : null,
        label: isCompleted ? 'Completado' : null,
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
                      color: isHighlighted
                          ? semantic?.chipGreen ?? scheme.surface
                          : scheme.surfaceContainerHighest,
                      border: isHighlighted ? Border.all(color: green) : null,
                    ),
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: isCompleted
                          ? Icon(Icons.check, color: green)
                          : Text(
                              '$number',
                              style: theme.textTheme.labelLarge?.copyWith(
                                fontWeight: FontWeight.w800,
                                color: isCurrent
                                    ? green
                                    : scheme.onSurfaceVariant,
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
