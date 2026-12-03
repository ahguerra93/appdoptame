import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../app_colors.dart';
import '../../../app_text_styles.dart';
import '../../../common/app_dimens.dart';
import '../../../config/routing/router.dart';
import 'preview_card.dart';
import 'preview_pets.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final accents = theme.extension<AppSemanticColors>()!;
    final background = theme.brightness == Brightness.light
        ? AppColors.favoritesBackground
        : theme.scaffoldBackgroundColor;
    final previewShelters = [
      (name: 'Casa Huellitas', location: 'La Paz', icon: Icons.home_rounded, color: scheme.primaryContainer),
      (name: 'Patitas Unidas', location: 'El Alto', icon: Icons.volunteer_activism_rounded, color: accents.chipGreen),
      (name: 'Hogar Peludo', location: 'Cochabamba', icon: Icons.cottage_rounded, color: accents.chipGold),
    ];

    return ColoredBox(
      color: background,
      child: ListView(
        key: const PageStorageKey('homeFeed'),
        primary: false,
        padding: const EdgeInsets.only(bottom: AppDimens.space16),
        children: [
          ColoredBox(
            color: AppColors.primaryDark,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SafeArea(
                  bottom: false,
                  child: Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 620),
                      child: Padding(padding: const EdgeInsets.fromLTRB(16, 24, 16, 24), child: const _HomeGreeting()),
                    ),
                  ),
                ),
                Container(
                  height: AppDimens.space24,
                  decoration: BoxDecoration(
                    color: background,
                    borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
                  ),
                ),
              ],
            ),
          ),
          SafeArea(
            top: false,
            bottom: false,
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 620),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: AppDimens.space16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          // Wrap(
                          //   spacing: AppDimens.space8,
                          //   runSpacing: AppDimens.space8,
                          //   children: [
                          //     _CategoryChip(label: 'Cuidado', icon: Icons.favorite_rounded, tint: accents.chipOrange),
                          //     _CategoryChip(label: 'Salud', icon: Icons.add_rounded, tint: scheme.primaryContainer),
                          //     _CategoryChip(
                          //       label: 'Alimentación',
                          //       icon: Icons.restaurant_rounded,
                          //       tint: accents.chipGold,
                          //     ),
                          //   ],
                          // ),
                          // const SizedBox(height: AppDimens.space24),
                          IntrinsicHeight(
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                Expanded(
                                  child: _HomeTile(
                                    key: const Key('homeAdoptionTile'),
                                    label: '¡Adopta aquí!',
                                    actionLabel: 'Quiero adoptar',
                                    icon: Icons.pets_rounded,
                                    background: Color.fromRGBO(221, 36, 49, 1),
                                    foreground: Colors.white,
                                    child: Image.asset('assets/images/cocker-spaniel.png'),
                                    onTap: () => context.go(AppRoutes.pets),
                                  ),
                                ),
                                const SizedBox(width: AppDimens.space16),
                                Expanded(
                                  child: _HomeTile(
                                    key: const Key('homeShelterTile'),
                                    label: '¿Eres un refugio?',
                                    icon: Icons.volunteer_activism_rounded,
                                    background: Theme.of(context).primaryColor,
                                    foreground: Colors.white,
                                    child: Image.asset('assets/images/dogs.png'),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: AppDimens.space32),
                    _HomeCarousel(
                      title: 'Recién llegados',
                      scrollKey: const PageStorageKey('homeRecentPets'),
                      cards: [
                        for (final pet in previewPets)
                          _HomePreviewCard(
                            title: pet.name,
                            subtitle: pet.age,
                            artwork: Image.asset(
                              pet.imageAsset,
                              fit: BoxFit.cover,
                              alignment: const Alignment(0, -0.5),
                              excludeFromSemantics: true,
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: AppDimens.space24),
                    _HomeCarousel(
                      title: 'Refugios',
                      scrollKey: const PageStorageKey('homeShelters'),
                      cards: [
                        for (final shelter in previewShelters)
                          _HomePreviewCard(
                            title: shelter.name,
                            subtitle: shelter.location,
                            artwork: ColoredBox(
                              color: shelter.color,
                              child: Center(child: Icon(shelter.icon, size: 64, color: scheme.onSurface)),
                            ),
                          ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _HomeGreeting extends StatelessWidget {
  const _HomeGreeting();

  @override
  Widget build(BuildContext context) {
    final greeting = Text(
      '¡Hola, user!',
      style: Theme.of(context).textTheme.titleLarge?.copyWith(color: Colors.white, fontWeight: FontWeight.w800),
    );
    final headline = Semantics(
      header: true,
      child: Text('¡Qué alegría verte!', style: AppTextStyles.greeting.copyWith(color: Colors.white, fontSize: 32)),
    );
    const icons = [
      (icon: Icons.person_rounded, label: 'Perfil'),
      (icon: Icons.notifications_rounded, label: 'Notificaciones'),
    ];

    return LayoutBuilder(
      builder: (context, constraints) {
        final stackHeadline = constraints.maxWidth < 320 || MediaQuery.textScalerOf(context).scale(32) > 40;

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: AppDimens.space4,
          children: [
            Row(
              spacing: AppDimens.space8,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    spacing: AppDimens.space4,
                    children: [greeting, if (!stackHeadline) headline],
                  ),
                ),
                for (final icon in icons)
                  Semantics(
                    container: true,
                    label: icon.label,
                    child: CircleAvatar(
                      radius: 22,
                      backgroundColor: Colors.white10,
                      foregroundColor: Colors.white,
                      child: Icon(icon.icon),
                    ),
                  ),
              ],
            ),
            if (stackHeadline) headline,
          ],
        );
      },
    );
  }
}

class _CategoryChip extends StatelessWidget {
  const _CategoryChip({required this.label, required this.icon, required this.tint});

  final String label;
  final IconData icon;
  final Color tint;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Material(
      shape: const StadiumBorder(),
      color: theme.colorScheme.surface,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(6, 6, 10, 6),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            CircleAvatar(
              radius: 14,
              backgroundColor: tint,
              foregroundColor: theme.colorScheme.onSurface,
              child: Icon(icon, size: 17),
            ),
            const SizedBox(width: 6),
            Flexible(
              child: Text(label, style: theme.textTheme.labelLarge?.copyWith(fontWeight: FontWeight.w800)),
            ),
          ],
        ),
      ),
    );
  }
}

class _HomeTile extends StatelessWidget {
  const _HomeTile({
    required this.label,
    required this.icon,
    required this.background,
    required this.foreground,
    this.actionLabel,
    this.child,
    this.onTap,
    super.key,
  });

  final String label;
  final String? actionLabel;
  final IconData icon;
  final Color background;
  final Color foreground;
  final Widget? child;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    // final contents = Container(
    //   constraints: const BoxConstraints(minHeight: 175),
    //   padding: const EdgeInsets.all(AppDimens.space16),
    //   child: Column(
    //     crossAxisAlignment: CrossAxisAlignment.start,
    //     mainAxisAlignment: MainAxisAlignment.spaceBetween,
    //     children: [
    //       Text(label, style: AppTextStyles.greeting.copyWith(fontSize: 22, color: foreground)),
    //       const SizedBox(height: AppDimens.space8),
    //       Row(
    //         mainAxisAlignment: MainAxisAlignment.spaceBetween,
    //         children: [if (onTap != null) Icon(Icons.arrow_forward_rounded, color: foreground)],
    //       ),
    //     ],
    //   ),
    // );
    final pawSize = MediaQuery.sizeOf(context).width * 0.5;

    return Material(
      color: background,
      borderRadius: BorderRadius.circular(24),
      clipBehavior: Clip.antiAlias,
      child: Stack(
        children: [
          Positioned(
            // Keep only the lower-left quarter of the image in view.
            right: -pawSize * (0.3),
            top: -pawSize * (0.1),
            width: pawSize,
            height: pawSize,
            child: RotatedBox(
              quarterTurns: 2,
              child: Opacity(
                opacity: 0.1,
                child: Image.asset(
                  'assets/images/dog-paw.png',
                  color: Colors.white,
                  // color: Color.fromRGBO(227, 6, 20, 1),
                  // Theme.of(context).primaryColor
                ),
              ),
            ),
          ),

          Semantics(
            button: true,
            child: InkWell(
              onTap: onTap,
              child: Container(
                constraints: const BoxConstraints(maxHeight: 175),
                padding: const EdgeInsets.all(AppDimens.space16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(label, style: AppTextStyles.greeting.copyWith(fontSize: 22, color: foreground)),
                    const SizedBox(height: AppDimens.space8),
                    ?child,
                    Stack(children: [
                   
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
          Positioned(
            bottom: AppDimens.space8,
            right: AppDimens.space16,
            left: AppDimens.space16,
            child: Container(
              decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(50)),
              width: double.maxFinite,
              padding: EdgeInsets.symmetric(vertical: 4),
              child: Center(
                child: Row(
                  spacing: 5.0,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      actionLabel ?? 'Ver Más',
                      style: Theme.of(context).textTheme.titleMedium
                          ?.copyWith(color: background, fontWeight: FontWeight.w700),
                    ),
                    Icon(Icons.arrow_forward_ios_rounded, color: background, size: 16),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _HomeCarousel extends StatelessWidget {
  const _HomeCarousel({required this.title, required this.scrollKey, required this.cards});

  final String title;
  final Key scrollKey;
  final List<Widget> cards;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppDimens.space16),
          child: Semantics(
            header: true,
            child: Text(
              title,
              style: AppTextStyles.greeting.copyWith(fontSize: 26, color: theme.colorScheme.onSurface),
            ),
          ),
        ),
        const SizedBox(height: AppDimens.space8),
        LayoutBuilder(
          builder: (context, constraints) {
            final cardWidth = (constraints.maxWidth * 0.53).clamp(0.0, 220.0);

            return SingleChildScrollView(
              key: scrollKey,
              primary: false,
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
              child: IntrinsicHeight(
                child: Row(
                  spacing: AppDimens.space16,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [for (final card in cards) SizedBox(width: cardWidth, child: card)],
                ),
              ),
            );
          },
        ),
      ],
    );
  }
}

class _HomePreviewCard extends StatelessWidget {
  const _HomePreviewCard({required this.title, required this.subtitle, required this.artwork});

  final String title;
  final String subtitle;
  final Widget artwork;

  @override
  Widget build(BuildContext context) => PreviewCardSurface(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AspectRatio(aspectRatio: 1.2, child: artwork),
        PreviewCardCaption(title: title, subtitle: subtitle),
      ],
    ),
  );
}
