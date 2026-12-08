import 'package:flutter/material.dart';

import '../../app_colors.dart';
import '../app_dimens.dart';

class BlueSectionHeader extends StatelessWidget {
  const BlueSectionHeader({
    required this.contentBackground,
    required this.child,
    super.key,
  });

  final Color contentBackground;
  final Widget child;

  @override
  Widget build(BuildContext context) => ColoredBox(
    color: AppColors.primaryDark,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SafeArea(
          bottom: false,
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 620),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 24, 16, 24),
                child: child,
              ),
            ),
          ),
        ),
        Container(
          height: AppDimens.space24,
          decoration: BoxDecoration(
            color: contentBackground,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
          ),
        ),
      ],
    ),
  );
}
