import 'package:flutter/material.dart';

import '../domain/shelter_inventory.dart';
import 'shelter_cover_image.dart';

class ShelterPetCover extends StatelessWidget {
  const ShelterPetCover({
    super.key,
    required this.accountId,
    required this.photo,
    this.semanticLabel,
  });

  final String accountId;
  final ShelterPetCoverPhoto? photo;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final photo = this.photo;
    final colors = Theme.of(context).colorScheme;
    final placeholder = ColoredBox(
      color: colors.surfaceContainerHighest,
      child: Center(child: Icon(Icons.pets, color: colors.onSurfaceVariant)),
    );
    if (photo == null || !photo.expiresAt.isAfter(DateTime.now())) {
      return placeholder;
    }

    return Image(
      image: ShelterCoverImage(photo.url, accountId: accountId),
      fit: BoxFit.cover,
      semanticLabel: semanticLabel,
      frameBuilder: (_, image, frame, synchronous) =>
          synchronous || frame != null ? image : placeholder,
      errorBuilder: (_, _, _) => placeholder,
    );
  }
}
