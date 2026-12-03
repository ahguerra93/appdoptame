import 'package:flutter/material.dart';

import '../app_dimens.dart';

class OnboardingPreviewField extends StatelessWidget {
  const OnboardingPreviewField({
    super.key,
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
