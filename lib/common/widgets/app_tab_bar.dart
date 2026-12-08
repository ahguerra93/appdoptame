import 'package:flutter/material.dart';

import '../../app_colors.dart';

typedef AppTabDestination = ({
  String label,
  IconData icon,
  Color color,
  Color foreground,
});

class AppTabBar extends StatelessWidget {
  const AppTabBar({
    required this.tabs,
    required this.selectedIndex,
    required this.onSelected,
    super.key,
  });

  final List<AppTabDestination> tabs;
  final int selectedIndex;
  final ValueChanged<int> onSelected;

  @override
  Widget build(BuildContext context) {
    final navSurface = Theme.of(context)
        .extension<AppSemanticColors>()!
        .navSurface;
    return SafeArea(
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
                        onTap: () => onSelected(index),
                      ),
                    ),
                ],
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
