import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../app_colors.dart';
import '../../../app_text_styles.dart';
import '../../../common/app_dimens.dart';
import '../../../config/routing/router.dart';
import 'adoption_preview.dart';

import 'preview_card.dart';
import 'preview_pets.dart';

enum _FavoritesTab {
  favorites('Favoritos'),
  inProgress('En proceso');

  const _FavoritesTab(this.label);
  final String label;
}

class FavoritePetsScreen extends StatefulWidget {
  const FavoritePetsScreen({super.key});

  @override
  State<FavoritePetsScreen> createState() => _FavoritePetsScreenState();
}

class _FavoritePetsScreenState extends State<FavoritePetsScreen> {
  final _favorites = [...previewPets];
  _FavoritesTab _tab = _FavoritesTab.favorites;

  @override
  Widget build(BuildContext context) =>
      ScaffoldMessenger(child: Builder(builder: _buildScreen));

  Widget _buildScreen(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final blue = theme.brightness == Brightness.light
        ? AppColors.favoritesBlue
        : scheme.primary;
    final isInProgress = _tab == _FavoritesTab.inProgress;

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: SafeArea(
        bottom: false,
        child: Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 620),
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(16, 24, 16, 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Semantics(
                          header: true,
                          child: Text(
                            'Tus huellitas preferidas',
                            style: AppTextStyles.greeting.copyWith(
                              fontSize: 36,
                              height: 1.13,
                              color: scheme.onSurface,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: AppDimens.space8),
                      Tooltip(
                        message: 'Notificaciones',
                        child: CircleAvatar(
                          radius: 24,
                          backgroundColor: scheme.surface,
                          foregroundColor: scheme.onSurface,
                          child: const Icon(Icons.notifications_rounded),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppDimens.space24),
                  Material(
                    color: scheme.surface,
                    shape: const StadiumBorder(),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 9,
                        vertical: 6,
                      ),
                      child: Row(
                        children: [
                          for (final tab in _FavoritesTab.values)
                            Expanded(
                              child: Semantics(
                                selected: _tab == tab,
                                child: OutlinedButton(
                                  style: OutlinedButton.styleFrom(
                                    foregroundColor: blue,
                                    tapTargetSize:
                                        MaterialTapTargetSize.shrinkWrap,
                                    minimumSize: const Size(0, 48),
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 8,
                                      vertical: 8,
                                    ),
                                    side: BorderSide(
                                      color: _tab == tab
                                          ? blue
                                          : Colors.transparent,
                                    ),
                                    textStyle: theme.textTheme.titleMedium
                                        ?.copyWith(fontWeight: FontWeight.w800),
                                  ),
                                  onPressed: () => setState(() => _tab = tab),
                                  child: Text(
                                    tab.label,
                                    textAlign: TextAlign.center,
                                  ),
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: AppDimens.space24),
                  if (isInProgress || _favorites.isEmpty)
                    Padding(
                      padding: const EdgeInsets.symmetric(
                        vertical: AppDimens.space24,
                      ),
                      child: Text(
                        isInProgress
                            ? 'No tienes adopciones en proceso.'
                            : 'Aún no tienes mascotas favoritas.',
                        style: theme.textTheme.bodyLarge,
                        textAlign: TextAlign.center,
                      ),
                    )
                  else
                    Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppDimens.space16,
                      ),
                      child: LayoutBuilder(
                        builder: (context, constraints) {
                          const gap = AppDimens.space16;
                          final scaledNameSize = MediaQuery.textScalerOf(
                            context,
                          ).scale(21);
                          final twoColumns =
                              constraints.maxWidth >= 256 &&
                              scaledNameSize <= 30;
                          final cardWidth = twoColumns
                              ? (constraints.maxWidth - gap) / 2
                              : constraints.maxWidth;

                          return Wrap(
                            spacing: gap,
                            runSpacing: gap,
                            children: [
                              for (final pet in _favorites)
                                SizedBox(
                                  key: ValueKey(pet.name),
                                  width: cardWidth,
                                  child: _FavoritePetCard(
                                    pet: pet,
                                    buttonColor: blue,
                                    imageHeight: (cardWidth * 1.14).clamp(
                                      0,
                                      280,
                                    ),
                                    onRemove: () => setState(() {
                                      _favorites.remove(pet);
                                    }),
                                  ),
                                ),
                            ],
                          );
                        },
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

class _FavoritePetCard extends StatelessWidget {
  const _FavoritePetCard({
    required this.pet,
    required this.buttonColor,
    required this.imageHeight,
    required this.onRemove,
  });

  final PreviewPet pet;
  final Color buttonColor;
  final double imageHeight;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    void openDetails() => context.pushNamed(AppRoutes.petDetailName);

    return PreviewCardSurface(
      child: Stack(
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Semantics(
                button: true,
                label: 'Ver detalles de ${pet.name}',
                child: InkWell(
                  onTap: openDetails,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Ink.image(
                        image: AssetImage(pet.imageAsset),
                        height: imageHeight,
                        fit: BoxFit.cover,
                        alignment: const Alignment(0, -0.5),
                      ),
                      PreviewCardCaption(title: pet.name, subtitle: pet.age),
                    ],
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(12, 0, 12, 4),
                child: FilledButton(
                  style: FilledButton.styleFrom(
                    backgroundColor: buttonColor,
                    minimumSize: const Size(0, 36),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 6,
                    ),
                    textStyle: theme.textTheme.bodyLarge?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  onPressed: () => showAdoptionPreview(context),
                  child: const Text('Adoptar', textAlign: TextAlign.center),
                ),
              ),
            ],
          ),
          PositionedDirectional(
            top: AppDimens.space8,
            end: AppDimens.space8,
            child: IconButton(
              tooltip: 'Quitar a ${pet.name} de favoritos',
              padding: EdgeInsets.zero,
              constraints: const BoxConstraints.tightFor(width: 48, height: 48),
              onPressed: onRemove,
              icon: const CircleAvatar(
                radius: 18,
                backgroundColor: AppColors.favoriteAccent,
                foregroundColor: Colors.white,
                child: Icon(Icons.favorite_rounded, size: 20),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
