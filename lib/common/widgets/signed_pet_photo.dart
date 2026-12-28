import 'package:flutter/material.dart';

import 'account_signed_image.dart';

class SignedPetPhoto extends StatelessWidget {
  const SignedPetPhoto({
    super.key,
    required this.accountId,
    this.url,
    this.expiresAt,
    this.semanticLabel,
    this.placeholder,
  });

  final String accountId;
  final Uri? url;
  final DateTime? expiresAt;
  final String? semanticLabel;
  final Widget? placeholder;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final fallback =
        placeholder ??
        ColoredBox(
          color: colors.surfaceContainerHighest,
          child: Center(
            child: Icon(Icons.pets, color: colors.onSurfaceVariant),
          ),
        );
    final imageUrl = url;
    if (imageUrl == null || expiresAt?.isAfter(DateTime.now()) != true) {
      return fallback;
    }

    return Image(
      image: AccountSignedImage(imageUrl, accountId: accountId),
      fit: BoxFit.cover,
      semanticLabel: semanticLabel,
      frameBuilder: (_, image, frame, synchronous) =>
          synchronous || frame != null ? image : fallback,
      errorBuilder: (_, _, _) => fallback,
    );
  }
}
