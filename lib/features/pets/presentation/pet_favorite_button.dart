import 'package:flutter/material.dart';

class PetFavoriteButton extends StatelessWidget {
  const PetFavoriteButton({
    super.key,
    required this.isFavorite,
    required this.onPressed,
    this.petName,
  });

  final bool isFavorite;
  final VoidCallback? onPressed;
  final String? petName;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return IconButton.filled(
      key: const Key('petFavoriteButton'),
      tooltip: switch ((petName, isFavorite)) {
        (final name?, true) => 'Quitar Me gusta a $name',
        (final name?, false) => 'Me gusta $name',
        (null, true) => 'Quitar de favoritos',
        (null, false) => 'Agregar a favoritos',
      },
      style: IconButton.styleFrom(
        minimumSize: const Size.square(64),
        backgroundColor: scheme.primary,
        foregroundColor: theme.brightness == Brightness.light
            ? scheme.onSurface
            : scheme.onPrimary,
      ),
      iconSize: 30,
      isSelected: isFavorite,
      onPressed: onPressed,
      icon: const Icon(Icons.favorite_border_rounded),
      selectedIcon: const Icon(Icons.favorite_rounded),
    );
  }
}
