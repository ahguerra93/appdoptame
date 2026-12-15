import 'package:flutter/material.dart';

import '../../../common/app_dimens.dart';

class PetCardGrid<T> extends StatelessWidget {
  const PetCardGrid({
    required this.pets,
    required this.petId,
    required this.buildCard,
    super.key,
  });

  final Iterable<T> pets;
  final String Function(T pet) petId;
  final Widget Function(T pet, double imageHeight) buildCard;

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
                  key: ValueKey(petId(pet)),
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
