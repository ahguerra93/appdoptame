import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../app_text_styles.dart';
import '../../../common/app_dimens.dart';
import '../../../common/widgets/app_wordmark.dart';

class ShelterOnboardingStep extends StatelessWidget {
  const ShelterOnboardingStep({
    required this.title,
    required this.description,
    required this.children,
    this.canGoBack = true,
    super.key,
  });

  final String title;
  final String description;
  final List<Widget> children;
  final bool canGoBack;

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
            onPressed: canGoBack ? () => context.pop() : null,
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
