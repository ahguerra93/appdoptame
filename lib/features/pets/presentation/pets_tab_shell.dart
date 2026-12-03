import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../app_colors.dart';

class PetsTabShell extends StatelessWidget {
  const PetsTabShell({required this.navigationShell, super.key});

  final StatefulNavigationShell navigationShell;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final selectedIndex = navigationShell.currentIndex;
    final isFavorites = selectedIndex == 2;
    final navSurface = theme.extension<AppSemanticColors>()!.navSurface;
    final tabs = [
      (
        label: 'Inicio',
        icon: Icons.home_rounded,
        color: AppColors.primaryDark,
        foreground: Colors.white,
      ),
      (
        label: 'Adopta',
        icon: Icons.pets_rounded,
        color: scheme.primary,
        foreground: scheme.onPrimary,
      ),
      (
        label: 'Favoritos',
        icon: Icons.favorite_rounded,
        color: AppColors.favoriteAccent,
        foreground: Colors.white,
      ),
    ];

    return Scaffold(
      backgroundColor: isFavorites && theme.brightness == Brightness.light
          ? AppColors.favoritesBackground
          : theme.scaffoldBackgroundColor,
      body: navigationShell,
      bottomNavigationBar: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
          child: DecoratedBox(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(40),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.16),
                  blurRadius: 18,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Material(
              color: navSurface,
              borderRadius: BorderRadius.circular(40),
              child: Padding(
                padding: const EdgeInsets.all(9),
                child: Row(
                  children: [
                    for (final (index, tab) in tabs.indexed)
                      Expanded(
                        flex: selectedIndex == index ? 3 : 1,
                        child: _TabButton(
                          label: tab.label,
                          icon: tab.icon,
                          selected: selectedIndex == index,
                          color: tab.color,
                          foreground: tab.foreground,
                          onTap: () => navigationShell.goBranch(index),
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _TabButton extends StatelessWidget {
  const _TabButton({
    required this.label,
    required this.icon,
    required this.selected,
    required this.color,
    required this.foreground,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final bool selected;
  final Color color;
  final Color foreground;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final iconColor = selected ? foreground : theme.colorScheme.onSurface;

    return Semantics(
      label: label,
      selected: selected,
      button: true,
      child: Material(
        color: selected ? color : Colors.transparent,
        shape: const StadiumBorder(),
        child: InkWell(
          customBorder: const StadiumBorder(),
          onTap: onTap,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 48),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
              child: ExcludeSemantics(
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(icon, size: 26, color: iconColor),
                    if (selected) ...[
                      const SizedBox(width: 8),
                      Flexible(
                        child: Text(
                          label,
                          style: theme.textTheme.titleMedium?.copyWith(
                            color: foreground,
                            fontSize: 19,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
