import 'package:flutter/material.dart';

import '../app_dimens.dart';
import 'shelter_verified_icon.dart';

class ShelterName extends StatelessWidget {
  const ShelterName(this.name, {super.key, required this.verified, this.style});

  final String name;
  final bool verified;
  final TextStyle? style;

  @override
  Widget build(BuildContext context) {
    final label = Text(name, style: style);
    if (!verified) return label;
    return Row(
      mainAxisSize: MainAxisSize.min,
      spacing: AppDimens.space4,
      children: [
        Flexible(child: label),
        const ShelterVerifiedIcon(),
      ],
    );
  }
}
