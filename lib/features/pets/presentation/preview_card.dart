import 'package:flutter/material.dart';

import '../../../app_text_styles.dart';
import '../../../common/app_dimens.dart';
import '../../../common/widgets/shelter_name.dart';

class PreviewCardSurface extends StatelessWidget {
  const PreviewCardSurface({required this.child, super.key});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    const radius = BorderRadius.all(Radius.circular(25));

    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: radius,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.09),
            blurRadius: 18,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Material(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: radius,
        clipBehavior: Clip.antiAlias,
        child: child,
      ),
    );
  }
}

class PreviewCardCaption extends StatelessWidget {
  const PreviewCardCaption({
    required this.title,
    required this.subtitle,
    this.shelterIdentityVerified = false,
    super.key,
  });

  final String title;
  final String subtitle;
  final bool shelterIdentityVerified;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 12, 12, 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ShelterName(
            title,
            verified: shelterIdentityVerified,
            style: AppTextStyles.greeting.copyWith(
              fontSize: 21,
              color: theme.colorScheme.onSurface,
            ),
          ),
          const SizedBox(height: AppDimens.space8),
          Text(
            subtitle,
            style: theme.textTheme.bodyMedium?.copyWith(
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
      ),
    );
  }
}
