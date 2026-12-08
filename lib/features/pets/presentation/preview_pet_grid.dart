import 'package:flutter/material.dart';

import '../../../common/app_dimens.dart';
import 'preview_pets.dart';

class PreviewPetGrid extends StatelessWidget {
  const PreviewPetGrid({
    required this.pets,
    required this.buildCard,
    super.key,
  });

  final Iterable<PreviewPet> pets;
  final Widget Function(PreviewPet pet, double imageHeight) buildCard;

  @override
  Widget build(BuildContext context) {
    const gap = AppDimens.space16;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: gap),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final scaledNameSize = MediaQuery.textScalerOf(context).scale(21);
          final twoColumns =
              constraints.maxWidth >= 256 && scaledNameSize <= 30;
          final cardWidth = twoColumns
              ? (constraints.maxWidth - gap) / 2
              : constraints.maxWidth;

          return Wrap(
            spacing: gap,
            runSpacing: gap,
            children: [
              for (final pet in pets)
                SizedBox(
                  key: ValueKey(pet.name),
                  width: cardWidth,
                  child: buildCard(pet, (cardWidth * 1.14).clamp(0, 280)),
                ),
            ],
          );
        },
      ),
    );
  }
}
