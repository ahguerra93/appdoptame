import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../app_text_styles.dart';
import '../../../common/app_dimens.dart';
import '../../../config/routing/router.dart';
import 'bimba_preview.dart';
import 'pet_attribute_chip.dart';

class PetDetailScreen extends StatefulWidget {
  const PetDetailScreen({super.key});

  @override
  State<PetDetailScreen> createState() => _PetDetailScreenState();
}

class _PetDetailScreenState extends State<PetDetailScreen> {
  bool _isFavorite = false;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final onAccent = theme.brightness == Brightness.light
        ? scheme.onSurface
        : scheme.onPrimary;
    final heroHeight = (MediaQuery.sizeOf(context).width * 1.08).clamp(
      300.0,
      480.0,
    );

    return Scaffold(
      body: Stack(
        children: [
          CustomScrollView(
            slivers: [
              SliverAppBar(
                pinned: true,
                primary: false,
                automaticallyImplyLeading: false,
                expandedHeight: heroHeight,
                leadingWidth: 68,
                backgroundColor: theme.scaffoldBackgroundColor,
                surfaceTintColor: Colors.transparent,
                flexibleSpace: LayoutBuilder(
                  builder: (context, constraints) {
                    if (constraints.maxHeight <= kToolbarHeight) {
                      return const SizedBox.shrink();
                    }

                    return ClipRRect(
                      borderRadius: const BorderRadius.vertical(
                        bottom: Radius.circular(44),
                      ),
                      child: Stack(
                        fit: StackFit.expand,
                        children: [
                          Image.asset(
                            BimbaPreview.imageAsset,
                            fit: BoxFit.cover,
                            alignment: const Alignment(0, -0.25),
                            semanticLabel: 'Foto de ${BimbaPreview.name}',
                          ),
                          if (constraints.maxHeight >= 144)
                            PositionedDirectional(
                              end: AppDimens.space24,
                              bottom: AppDimens.space24,
                              child: IconButton.filled(
                                key: const Key('petFavoriteButton'),
                                tooltip: _isFavorite
                                    ? 'Quitar de favoritos'
                                    : 'Agregar a favoritos',
                                style: IconButton.styleFrom(
                                  minimumSize: const Size.square(64),
                                  backgroundColor: scheme.primary,
                                  foregroundColor: onAccent,
                                ),
                                iconSize: 30,
                                isSelected: _isFavorite,
                                onPressed: () =>
                                    setState(() => _isFavorite = !_isFavorite),
                                icon: const Icon(Icons.favorite_border_rounded),
                                selectedIcon: const Icon(
                                  Icons.favorite_rounded,
                                ),
                              ),
                            ),
                        ],
                      ),
                    );
                  },
                ),
              ),
              SliverSafeArea(
                top: false,
                minimum: const EdgeInsets.all(AppDimens.space16),
                sliver: SliverList.list(
                  children: [
                    const SizedBox(height: AppDimens.space8),
                    Semantics(
                      header: true,
                      child: Text(
                        BimbaPreview.name,
                        style: AppTextStyles.greeting.copyWith(
                          fontSize: 52,
                          color: scheme.onSurface,
                        ),
                      ),
                    ),
                    const SizedBox(height: AppDimens.space24),
                    const BimbaSummaryChips(),
                    const SizedBox(height: AppDimens.space24),
                    _DetailCard(
                      child: Text(
                        BimbaPreview.bio,
                        style: theme.textTheme.bodyLarge?.copyWith(height: 1.5),
                      ),
                    ),
                    const SizedBox(height: AppDimens.space24),
                    const _DetailCard(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _ProfileGroup(
                            title: 'Personalidad',
                            chips: [
                              PetAttributeChip(
                                icon: Icons.sentiment_satisfied_rounded,
                                label: BimbaPreview.sociable,
                                tone: PetAttributeTone.gold,
                                outlined: true,
                              ),
                              PetAttributeChip(
                                icon: Icons.pets_rounded,
                                label: BimbaPreview.goodWithPets,
                                tone: PetAttributeTone.gold,
                                outlined: true,
                              ),
                            ],
                          ),
                          SizedBox(height: AppDimens.space24),
                          _ProfileGroup(
                            title: 'Estado de salud',
                            chips: [
                              PetAttributeChip(
                                icon: Icons.medical_services_outlined,
                                label: BimbaPreview.sterilized,
                                tone: PetAttributeTone.green,
                                outlined: true,
                              ),
                              PetAttributeChip(
                                icon: Icons.medication_outlined,
                                label: BimbaPreview.dewormed,
                                tone: PetAttributeTone.green,
                                outlined: true,
                              ),
                            ],
                          ),
                          SizedBox(height: AppDimens.space24),
                          _ProfileGroup(
                            title: 'Nivel de energía',
                            chips: [
                              PetAttributeChip(
                                icon: Icons.bolt_rounded,
                                label: BimbaPreview.energy,
                                tone: PetAttributeTone.orange,
                                outlined: true,
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: AppDimens.space24),
                    _DetailCard(
                      child: Row(
                        children: [
                          Icon(Icons.home_rounded, color: scheme.onSurface),
                          const SizedBox(width: AppDimens.space8),
                          Expanded(
                            child: Text.rich(
                              TextSpan(
                                children: [
                                  TextSpan(
                                    text: 'Vive en: ',
                                    style: theme.textTheme.titleMedium,
                                  ),
                                  const TextSpan(text: BimbaPreview.shelter),
                                ],
                              ),
                              style: theme.textTheme.bodyLarge,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: AppDimens.space24),
                    FilledButton(
                      style: FilledButton.styleFrom(foregroundColor: onAccent),
                      onPressed: () =>
                          context.pushNamed(AppRoutes.adoptionOverviewName),
                      child: const Text('Adoptar'),
                    ),
                    const SizedBox(height: AppDimens.space16),
                  ],
                ),
              ),
            ],
          ),
          Positioned(
            left: AppDimens.space16,

            child: SafeArea(
              child: Center(
                child: IconButton.filled(
                  tooltip: 'Volver',
                  style: IconButton.styleFrom(
                    minimumSize: const Size.square(48),
                    backgroundColor: scheme.surface,
                    foregroundColor: scheme.onSurface,
                  ),
                  onPressed: () => Navigator.of(context).pop(),
                  icon: const BackButtonIcon(),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _DetailCard extends StatelessWidget {
  const _DetailCard({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: scheme.surface,
        border: Border.all(color: scheme.outline.withValues(alpha: 0.45)),
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.07),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(AppDimens.space16),
        child: child,
      ),
    );
  }
}

class _ProfileGroup extends StatelessWidget {
  const _ProfileGroup({required this.title, required this.chips});

  final String title;
  final List<Widget> chips;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Semantics(
        header: true,
        child: Text(title, style: Theme.of(context).textTheme.titleLarge),
      ),
      const SizedBox(height: AppDimens.space8),
      Wrap(
        spacing: AppDimens.space8,
        runSpacing: AppDimens.space8,
        children: chips,
      ),
    ],
  );
}
