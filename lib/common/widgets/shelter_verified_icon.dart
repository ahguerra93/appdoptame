import 'package:flutter/material.dart';

class ShelterVerifiedIcon extends StatelessWidget {
  const ShelterVerifiedIcon({super.key});

  @override
  Widget build(BuildContext context) => Icon(
    Icons.verified_rounded,
    size: 18,
    color: Theme.of(context).colorScheme.primary,
    semanticLabel: 'Refugio verificado',
  );
}
