import 'package:flutter/material.dart';

import '../app_dimens.dart';
import 'pet_option_heading.dart';

class PetSegmentedOptions<T> extends StatelessWidget {
  const PetSegmentedOptions({
    super.key,
    required this.title,
    required this.options,
    required this.selection,
    required this.color,
    required this.onChanged,
  });

  final String title;
  final Map<T, String> options;
  final Set<T> selection;
  final Color color;
  final ValueChanged<T>? onChanged;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final selectedForeground = theme.brightness == Brightness.dark
        ? scheme.onPrimary
        : Colors.white;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        PetOptionHeading(title),
        const SizedBox(height: AppDimens.space8),
        LayoutBuilder(
          builder: (context, constraints) {
            final horizontal =
                constraints.maxWidth >=
                MediaQuery.textScalerOf(context).scale(14) *
                    (options.length > 3 ? 26 : 19);
            return SegmentedButton<T>(
              expandedInsets: horizontal ? EdgeInsets.zero : null,
              direction: horizontal ? Axis.horizontal : Axis.vertical,
              segments: [
                for (final option in options.entries)
                  ButtonSegment(
                    value: option.key,
                    label: ConstrainedBox(
                      constraints: BoxConstraints(
                        maxWidth: (constraints.maxWidth - 64).clamp(
                          0.0,
                          double.infinity,
                        ),
                      ),
                      child: Text(option.value, textAlign: TextAlign.center),
                    ),
                  ),
              ],
              selected: selection,
              emptySelectionAllowed: selection.isEmpty,
              selectedIcon: const Icon(Icons.check_rounded, size: 16),
              onSelectionChanged: onChanged == null
                  ? null
                  : (values) => onChanged!(values.single),
              style: SegmentedButton.styleFrom(
                foregroundColor: scheme.onSurface,
                selectedBackgroundColor: color,
                selectedForegroundColor: selectedForeground,
                minimumSize: const Size(0, 48),
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 8),
                textStyle: theme.textTheme.labelLarge?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
                side: BorderSide(color: scheme.outline),
              ),
            );
          },
        ),
      ],
    );
  }
}
