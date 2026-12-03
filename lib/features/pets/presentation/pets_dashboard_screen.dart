import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../common/widgets/app_wordmark.dart';
import '../../../config/routing/router.dart';
import 'bimba_preview.dart';
import 'pet_attribute_chip.dart';
import 'pet_filters_screen.dart';

class PetsDashboardScreen extends StatefulWidget {
  const PetsDashboardScreen({super.key});

  @override
  State<PetsDashboardScreen> createState() => _PetsDashboardScreenState();
}

class _PetsDashboardScreenState extends State<PetsDashboardScreen> {
  PetFilterSelection _filters = const PetFilterSelection();

  Future<void> _openFilters() async {
    final selection = await context.pushNamed<PetFilterSelection>(AppRoutes.petFiltersName, extra: _filters);
    if (mounted && selection != null) _filters = selection;
  }

  void _logout() async {
    context.go(AppRoutes.login);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final imageHeight = (MediaQuery.sizeOf(context).width * 0.87).clamp(270.0, 370.0);

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 18, 20, 18),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  _HeaderIcon(icon: Icons.tune_rounded, tooltip: 'Filtros', onTap: _openFilters),
                  const SizedBox(width: 8),
                  const Expanded(
                    child: FittedBox(fit: BoxFit.scaleDown, child: AppWordmark(fontSize: 24)),
                  ),
                  const SizedBox(width: 8),
                  _HeaderIcon(icon: Icons.notifications_none_rounded, onTap: _logout),
                ],
              ),
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(20, 6, 20, 28),
                children: [
                  Text(
                    'Encuentra a tu mejor amigo',
                    style: theme.textTheme.headlineLarge?.copyWith(color: scheme.onSurface),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Conoce a quien está esperando por ti.',
                    style: theme.textTheme.bodyLarge?.copyWith(color: scheme.onSurfaceVariant),
                  ),
                  const SizedBox(height: 24),
                  _PetCard(imageHeight: imageHeight),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _HeaderIcon extends StatelessWidget {
  const _HeaderIcon({required this.icon, this.tooltip, this.onTap});

  final IconData icon;
  final String? tooltip;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final button = Container(
      width: 46,
      height: 46,
      decoration: BoxDecoration(
        color: scheme.surface,
        shape: BoxShape.circle,
        border: Border.all(color: scheme.outline.withValues(alpha: 0.5)),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(46),
          onTap: onTap ?? () {},
          child: Icon(icon, color: scheme.onSurface, size: 24),
        ),
      ),
    );
    return tooltip == null ? button : Tooltip(message: tooltip, child: button);
  }
}

class _PetCard extends StatelessWidget {
  const _PetCard({required this.imageHeight});

  final double imageHeight;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(32),
        boxShadow: [
          BoxShadow(color: Colors.black.withValues(alpha: 0.09), blurRadius: 26, offset: const Offset(0, 10)),
        ],
      ),
      child: Material(
        color: scheme.surface,
        borderRadius: BorderRadius.circular(32),
        clipBehavior: Clip.antiAlias,
        child: Semantics(
          button: true,
          label: 'Ver detalles de ${BimbaPreview.name}',
          child: InkWell(
            onTap: () => context.pushNamed(AppRoutes.petDetailName),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Ink.image(
                  image: const AssetImage(BimbaPreview.imageAsset),
                  key: const Key('featuredPetImage'),
                  height: imageHeight,
                  fit: BoxFit.cover,
                  alignment: const Alignment(0, -0.25),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(24, 20, 24, 28),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        BimbaPreview.name,
                        style: theme.textTheme.displayLarge?.copyWith(
                          fontSize: 42,
                          fontWeight: FontWeight.w800,
                          height: 1.05,
                          color: scheme.onSurface,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        BimbaPreview.age,
                        style: theme.textTheme.titleLarge?.copyWith(
                          color: scheme.onSurface,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 20),
                      const BimbaSummaryChips(),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
