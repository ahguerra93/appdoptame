import 'package:flutter/material.dart';

import '../../app_colors.dart';
import '../app_dimens.dart';
import 'pet_option_heading.dart';

class PetOptionChips<T> extends StatelessWidget {
  const PetOptionChips({
    super.key,
    required this.title,
    required this.color,
    required this.options,
    required this.labelOf,
    required this.iconOf,
    required this.selection,
    required this.onSelected,
    this.isSubheading = false,
  });

  final String title;
  final Color color;
  final Iterable<T> options;
  final String Function(T) labelOf;
  final IconData Function(T) iconOf;
  final Set<T> selection;
  final void Function(T, bool)? onSelected;
  final bool isSubheading;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final onColor =
        ThemeData.estimateBrightnessForColor(color) == Brightness.dark
        ? Colors.white
        : AppColors.darkBackground;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        PetOptionHeading(title, isSubheading: isSubheading),
        const SizedBox(height: AppDimens.space8),
        Wrap(
          spacing: AppDimens.space8,
          runSpacing: AppDimens.space4,
          children: [
            for (final option in options)
              FilterChip(
                label: Text(labelOf(option)),
                labelStyle: theme.textTheme.labelLarge?.copyWith(
                  color: selection.contains(option)
                      ? onColor
                      : scheme.onSurface,
                  fontWeight: FontWeight.w800,
                ),
                avatar: CircleAvatar(
                  backgroundColor: selection.contains(option) ? onColor : color,
                  foregroundColor: selection.contains(option) ? color : onColor,
                  child: Icon(iconOf(option), size: 16),
                ),
                showCheckmark: false,
                backgroundColor: scheme.surface,
                selectedColor: color,
                selected: selection.contains(option),
                shape: const StadiumBorder(),
                side: BorderSide.none,
                elevation: 2,
                shadowColor: Colors.black26,
                surfaceTintColor: Colors.transparent,
                onSelected: onSelected == null
                    ? null
                    : (selected) => onSelected!(option, selected),
              ),
          ],
        ),
      ],
    );
  }
}
