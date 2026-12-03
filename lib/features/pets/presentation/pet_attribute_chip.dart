import 'package:flutter/material.dart';

import '../../../app_colors.dart';
import '../../../common/app_dimens.dart';
import 'bimba_preview.dart';

enum PetAttributeTone { gold, orange, green }

class BimbaSummaryChips extends StatelessWidget {
  const BimbaSummaryChips({super.key});

  @override
  Widget build(BuildContext context) => const Wrap(
    spacing: AppDimens.space8,
    runSpacing: AppDimens.space8,
    children: [
      PetAttributeChip(
        icon: Icons.female_rounded,
        label: BimbaPreview.sex,
        tone: PetAttributeTone.gold,
      ),
      PetAttributeChip(
        icon: Icons.pets_rounded,
        label: BimbaPreview.size,
        tone: PetAttributeTone.orange,
      ),
      PetAttributeChip(
        icon: Icons.medical_services_outlined,
        label: BimbaPreview.sterilized,
        tone: PetAttributeTone.green,
      ),
    ],
  );
}

class PetAttributeChip extends StatelessWidget {
  const PetAttributeChip({
    super.key,
    required this.icon,
    required this.label,
    required this.tone,
    this.outlined = false,
  });

  final IconData icon;
  final String label;
  final PetAttributeTone tone;
  final bool outlined;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final semantic = theme.extension<AppSemanticColors>()!;
    final dark = theme.brightness == Brightness.dark;
    final (background, foreground) = switch (tone) {
      PetAttributeTone.gold => (
        semantic.chipGold,
        dark ? const Color(0xFFFFD184) : const Color(0xFF8B5900),
      ),
      PetAttributeTone.orange => (
        semantic.chipOrange,
        dark ? const Color(0xFFFFB88C) : const Color(0xFFA34600),
      ),
      PetAttributeTone.green => (
        semantic.chipGreen,
        dark ? const Color(0xFFACE39F) : const Color(0xFF34702A),
      ),
    };

    return Container(
      padding: const EdgeInsets.fromLTRB(9, 7, 12, 7),
      decoration: ShapeDecoration(
        color: outlined ? null : background,
        shape: StadiumBorder(
          side: outlined ? BorderSide(color: scheme.outline) : BorderSide.none,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16, color: foreground),
          const SizedBox(width: AppDimens.space4),
          Flexible(
            child: Text(
              label,
              style: theme.textTheme.labelSmall?.copyWith(
                color: foreground,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
