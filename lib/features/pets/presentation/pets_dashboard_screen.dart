import 'package:flutter/material.dart';
import 'package:flutter_card_swiper/flutter_card_swiper.dart';
import 'package:go_router/go_router.dart';

import '../../../common/widgets/app_wordmark.dart';
import '../../../config/routing/router.dart';
import 'bimba_preview.dart';
import 'pet_attribute_chip.dart';
import 'pet_filters_screen.dart';
import 'preview_pets.dart';

const _dashboardPets = <PreviewPet>[
  (name: BimbaPreview.name, age: BimbaPreview.age, imageAsset: BimbaPreview.imageAsset),
  ...previewPets,
];

class PetsDashboardScreen extends StatefulWidget {
  const PetsDashboardScreen({super.key});

  @override
  State<PetsDashboardScreen> createState() => _PetsDashboardScreenState();
}

class _PetsDashboardScreenState extends State<PetsDashboardScreen> {
  PetFilterSelection _filters = const PetFilterSelection();
  int? _frontCardIndex = 0;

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
    final textScaler = MediaQuery.textScalerOf(context);
    final captionHeight = 220.0 + (textScaler.scale(100) - 100).clamp(0.0, double.infinity);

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
                  _HeaderIcon(icon: Icons.notifications_none_rounded, onTap: () {}),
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
                  SizedBox(
                    height: imageHeight + captionHeight + 16,
                    child: _frontCardIndex == null
                        ? Center(
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  'Ya viste a todos los perros',
                                  style: theme.textTheme.titleLarge,
                                  textAlign: TextAlign.center,
                                ),
                                const SizedBox(height: 16),
                                FilledButton(
                                  onPressed: () => setState(() => _frontCardIndex = 0),
                                  child: const Text('Volver a ver'),
                                ),
                              ],
                            ),
                          )
                        : CardSwiper(
                            cardsCount: _dashboardPets.length,
                            numberOfCardsDisplayed: 2,
                            isLoop: false,
                            allowedSwipeDirection: const AllowedSwipeDirection.symmetric(horizontal: true),
                            padding: const EdgeInsets.only(bottom: 16),
                            scale: 0.96,
                            backCardOffset: const Offset(0, 16),
                            onSwipe: (_, nextIndex, _) {
                              setState(() => _frontCardIndex = nextIndex);
                              return true;
                            },
                            cardBuilder: (context, index, _, _) {
                              final pet = _dashboardPets[index];
                              final isFront = index == _frontCardIndex;
                              return IgnorePointer(
                                ignoring: !isFront,
                                child: ExcludeSemantics(
                                  excluding: !isFront,
                                  child: _PetCard(key: ValueKey(pet.imageAsset), pet: pet, isFront: isFront),
                                ),
                              );
                            },
                          ),
                  ),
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
  const _PetCard({super.key, required this.pet, required this.isFront});

  final PreviewPet pet;
  final bool isFront;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final isBimba = pet.imageAsset == BimbaPreview.imageAsset;
    final VoidCallback? openDetails = isBimba && isFront ? () => context.pushNamed(AppRoutes.petDetailName) : null;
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
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
              child: Stack(
                fit: StackFit.expand,
                children: [
                  Ink.image(
                    image: AssetImage(pet.imageAsset),
                    key: isBimba ? const Key('featuredPetImage') : null,
                    fit: BoxFit.cover,
                    alignment: const Alignment(0, -0.25),
                    child: InkWell(onTap: openDetails, excludeFromSemantics: true, canRequestFocus: false),
                  ),
                  if (isFront) PositionedDirectional(end: 16, bottom: 16, child: _LikeButton(petName: pet.name)),
                ],
              ),
            ),
            Semantics(
              button: openDetails != null,
              label: openDetails == null ? null : 'Ver detalles de ${pet.name}',
              child: InkWell(
                onTap: openDetails,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(24, 20, 24, 28),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        pet.name,
                        style: theme.textTheme.displayLarge?.copyWith(
                          fontSize: 42,
                          fontWeight: FontWeight.w800,
                          height: 1.05,
                          color: scheme.onSurface,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        pet.age,
                        style: theme.textTheme.titleLarge?.copyWith(
                          color: scheme.onSurface,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      if (isBimba) ...[const SizedBox(height: 20), const BimbaSummaryChips()],
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _LikeButton extends StatefulWidget {
  const _LikeButton({required this.petName});

  final String petName;

  @override
  State<_LikeButton> createState() => _LikeButtonState();
}

class _LikeButtonState extends State<_LikeButton> {
  bool _isLiked = false;

  @override
  Widget build(BuildContext context) {
    return IconButton.filled(
      style: IconButton.styleFrom(minimumSize: const Size.square(64)),
      iconSize: 30,
      tooltip: _isLiked ? 'Quitar Me gusta a ${widget.petName}' : 'Me gusta ${widget.petName}',
      isSelected: _isLiked,
      onPressed: () => setState(() => _isLiked = !_isLiked),
      icon: const Icon(Icons.favorite_border_rounded),
      selectedIcon: const Icon(Icons.favorite_rounded),
    );
  }
}
