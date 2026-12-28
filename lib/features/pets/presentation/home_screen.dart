import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart' show OverflowBoxFit;
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../app_colors.dart';
import '../../../app_text_styles.dart';
import '../../../common/app_dimens.dart';
import '../../../common/widgets/blue_section_header.dart';
import '../../../common/widgets/signed_pet_photo.dart';
import '../../../config/routing/router.dart';
import '../../../di/di.dart';
import '../../auth/presentation/cubit/session_cubit.dart';
import '../../shelters/presentation/cubit/shelter_directory_cubit.dart';
import '../domain/pet_catalog_repository.dart';
import 'cubit/recent_pets_cubit.dart';
import 'pet_attribute_labels.dart';
import 'preview_card.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final background = theme.brightness == Brightness.light
        ? AppColors.favoritesBackground
        : theme.scaffoldBackgroundColor;

    return ColoredBox(
      color: background,
      child: ListView(
        key: const PageStorageKey('homeFeed'),
        primary: false,
        padding: const EdgeInsets.only(bottom: AppDimens.space16),
        children: [
          BlueSectionHeader(
            contentBackground: background,
            child: const _HomeGreeting(),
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
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppDimens.space16,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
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
                                    child: Image.asset(
                                      'assets/images/cocker-spaniel.png',
                                    ),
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
                                    child: Image.asset(
                                      'assets/images/dogs.png',
                                    ),
                                    onTap: () => context.pushNamed(
                                      AppRoutes.shelterOverviewName,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: AppDimens.space32),
                    const _HomeRecentPets(),
                    const SizedBox(height: AppDimens.space24),
                    const _HomeShelters(),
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

class _HomeRecentPets extends StatelessWidget {
  const _HomeRecentPets();

  @override
  Widget build(BuildContext context) {
    final accountId = context.select(
      (SessionCubit cubit) => switch (cubit.state) {
        SessionSignedIn(:final account, signingOut: false) => account.id,
        _ => null,
      },
    );
    if (accountId == null) return const SizedBox.shrink();

    return BlocProvider(
      key: ValueKey(accountId),
      create: (_) => getIt<RecentPetsCubit>(param1: accountId)..refresh(),
      child: _HomeRecentPetsCarousel(
        key: PageStorageKey(accountId),
        accountId: accountId,
      ),
    );
  }
}

class _HomeRecentPetsCarousel extends StatelessWidget {
  const _HomeRecentPetsCarousel({required this.accountId, super.key});

  final String accountId;

  Future<void> _openPet(BuildContext context, String petId) async {
    final cubit = context.read<RecentPetsCubit>();
    await context.pushNamed(
      AppRoutes.petDetailName,
      pathParameters: {AppRoutes.petId: petId},
    );
    if (context.mounted) await cubit.refresh();
  }

  Widget? _status(BuildContext context, RecentPetsState state) =>
      switch (state) {
        RecentPetsLoading() => const CircularProgressIndicator(
          semanticsLabel: 'Cargando recién llegados',
        ),
        RecentPetsFailed(:final failure) => Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              failure == PetCatalogFailure.session
                  ? 'Tu sesión ha vencido. Vuelve a iniciar sesión.'
                  : 'No se pudieron cargar los recién llegados.',
            ),
            TextButton(
              onPressed: context.read<RecentPetsCubit>().refresh,
              child: const Text('Reintentar'),
            ),
          ],
        ),
        RecentPetsLoaded(:final pets) when pets.isEmpty => const Text(
          'No hay recién llegados disponibles.',
        ),
        RecentPetsLoaded() => null,
      };

  @override
  Widget build(BuildContext context) {
    final state = context.watch<RecentPetsCubit>().state;
    return _HomeCarousel(
      title: 'Recién llegados',
      scrollKey: const PageStorageKey('homeRecentPets'),
      cards: [
        for (final pet in state.pets)
          _HomePreviewCard(
            key: ValueKey(pet.id),
            title: pet.name,
            subtitle: petAgeLabels[pet.age]!,
            artwork: SignedPetPhoto(
              accountId: accountId,
              url: pet.cover?.url,
              expiresAt: pet.cover?.expiresAt,
            ),
            onTap: () => _openPet(context, pet.id),
          ),
      ],
      status: _status(context, state),
    );
  }
}

class _HomeShelters extends StatelessWidget {
  const _HomeShelters();

  @override
  Widget build(BuildContext context) {
    return BlocSelector<SessionCubit, SessionState, String?>(
      selector: (state) => state is SessionSignedIn ? state.account.id : null,
      builder: (context, accountId) {
        if (accountId == null) return const SizedBox.shrink();

        return BlocProvider(
          key: ValueKey(accountId),
          create: (_) => getIt<ShelterDirectoryCubit>()..load(),
          child: _HomeShelterCarousel(accountId: accountId),
        );
      },
    );
  }
}

class _HomeShelterCarousel extends StatelessWidget {
  const _HomeShelterCarousel({required this.accountId});

  final String accountId;

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ShelterDirectoryCubit, ShelterDirectoryState>(
      builder: (context, state) {
        final scheme = Theme.of(context).colorScheme;
        return _HomeCarousel(
          title: 'Refugios',
          scrollKey: const PageStorageKey('homeShelters'),
          cards: [
            if (state case ShelterDirectoryLoaded(:final shelters))
              for (final shelter in shelters)
                _HomePreviewCard(
                  key: ValueKey(shelter.id),
                  title: shelter.name,
                  shelterIdentityVerified: shelter.identityVerified,
                  subtitle: shelter.city,
                  artwork: SignedPetPhoto(
                    accountId: accountId,
                    url: shelter.cover?.url,
                    expiresAt: shelter.cover?.expiresAt,
                    placeholder: ColoredBox(
                      color: scheme.primaryContainer,
                      child: Center(
                        child: Icon(
                          Icons.home_rounded,
                          size: 64,
                          color: scheme.onPrimaryContainer,
                        ),
                      ),
                    ),
                  ),
                ),
          ],
          status: switch (state) {
            ShelterDirectoryLoading() => const Align(
              alignment: AlignmentDirectional.centerStart,
              child: CircularProgressIndicator(
                semanticsLabel: 'Cargando refugios',
              ),
            ),
            ShelterDirectoryFailure() => Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('No se pudieron cargar los refugios.'),
                TextButton(
                  onPressed: context.read<ShelterDirectoryCubit>().load,
                  child: const Text('Reintentar'),
                ),
              ],
            ),
            ShelterDirectoryLoaded(:final shelters) when shelters.isEmpty =>
              const Text('No hay refugios disponibles.'),
            ShelterDirectoryLoaded() => null,
          },
        );
      },
    );
  }
}

class _HomeGreeting extends StatelessWidget {
  const _HomeGreeting();

  @override
  Widget build(BuildContext context) {
    final greeting = Text(
      '¡Hola, user!',
      style: Theme.of(context).textTheme.titleLarge
          ?.copyWith(color: Colors.white, fontWeight: FontWeight.w800),
    );
    final headline = Semantics(
      header: true,
      child: Text(
        '¡Qué alegría verte!',
        style: AppTextStyles.greeting.copyWith(
          color: Colors.white,
          fontSize: 32,
        ),
      ),
    );
    return LayoutBuilder(
      builder: (context, constraints) {
        final stackHeadline =
            constraints.maxWidth < 320 ||
            MediaQuery.textScalerOf(context).scale(32) > 40;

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
                Tooltip(
                  message: 'Perfil',
                  excludeFromSemantics: true,
                  child: IconButton(
                    style: IconButton.styleFrom(
                      backgroundColor: Colors.white10,
                      foregroundColor: Colors.white,
                      minimumSize: const Size.square(44),
                    ),
                    onPressed: () => Scaffold.of(context).openEndDrawer(),
                    icon: const Icon(
                      Icons.person_rounded,
                      semanticLabel: 'Perfil',
                    ),
                  ),
                ),
                Semantics(
                  container: true,
                  label: 'Notificaciones',
                  child: const CircleAvatar(
                    radius: 22,
                    backgroundColor: Colors.white10,
                    foregroundColor: Colors.white,
                    child: Icon(Icons.notifications_rounded),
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
    final pawSize = MediaQuery.sizeOf(context).width * 0.5;

    return Material(
      color: background,
      borderRadius: BorderRadius.circular(24),
      clipBehavior: Clip.antiAlias,
      child: Semantics(
        button: true,
        child: InkWell(
          onTap: onTap,
          child: Stack(
            fit: StackFit.passthrough,
            children: [
              Positioned(
                // Keep only the lower-left quarter of the image in view.
                right: -pawSize * 0.3,
                top: -pawSize * 0.1,
                width: pawSize,
                height: pawSize,
                child: RotatedBox(
                  quarterTurns: 2,
                  child: Opacity(
                    opacity: 0.1,
                    child: Image.asset(
                      'assets/images/dog-paw.png',
                      color: Colors.white,
                      excludeFromSemantics: true,
                    ),
                  ),
                ),
              ),
              ConstrainedBox(
                constraints: const BoxConstraints(maxHeight: 175),
                // Keep the artwork at its natural scale and crop it at the tile edge.
                child: OverflowBox(
                  alignment: AlignmentDirectional.topStart,
                  fit: OverflowBoxFit.deferToChild,
                  maxHeight: double.infinity,
                  child: Padding(
                    padding: const EdgeInsets.all(AppDimens.space16),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      spacing: AppDimens.space8,
                      children: [
                        Text(
                          label,
                          style: AppTextStyles.greeting.copyWith(
                            fontSize: 22,
                            color: foreground,
                          ),
                        ),
                        ?child,
                      ],
                    ),
                  ),
                ),
              ),
              PositionedDirectional(
                bottom: AppDimens.space8,
                start: AppDimens.space16,
                end: AppDimens.space16,
                child: DecoratedBox(
                  decoration: const ShapeDecoration(
                    color: Colors.white,
                    shape: StadiumBorder(),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      vertical: AppDimens.space4,
                    ),
                    child: OverflowBox(
                      fit: OverflowBoxFit.deferToChild,
                      minWidth: 0,
                      maxWidth: double.infinity,
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        spacing: 5,
                        children: [
                          Text(
                            actionLabel ?? 'Ver Más',
                            style: Theme.of(context).textTheme.titleMedium
                                ?.copyWith(
                                  color: background,
                                  fontWeight: FontWeight.w700,
                                ),
                          ),
                          Icon(
                            Icons.arrow_forward_ios_rounded,
                            color: background,
                            size: 16,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _HomeCarousel extends StatelessWidget {
  const _HomeCarousel({
    required this.title,
    required this.scrollKey,
    required this.cards,
    this.status,
  });

  final String title;
  final Key scrollKey;
  final List<Widget> cards;
  final Widget? status;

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
              style: AppTextStyles.greeting.copyWith(
                fontSize: 26,
                color: theme.colorScheme.onSurface,
              ),
            ),
          ),
        ),
        const SizedBox(height: AppDimens.space8),
        if (cards.isNotEmpty)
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
                    children: [
                      for (final card in cards)
                        SizedBox(width: cardWidth, child: card),
                    ],
                  ),
                ),
              );
            },
          ),
        if (status case final status?)
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
            child: status,
          ),
      ],
    );
  }
}

class _HomePreviewCard extends StatelessWidget {
  const _HomePreviewCard({
    required this.title,
    required this.subtitle,
    required this.artwork,
    this.onTap,
    this.shelterIdentityVerified = false,
    super.key,
  });

  final String title;
  final String subtitle;
  final Widget artwork;
  final bool shelterIdentityVerified;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final content = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AspectRatio(aspectRatio: 1.2, child: artwork),
        PreviewCardCaption(
          title: title,
          subtitle: subtitle,
          shelterIdentityVerified: shelterIdentityVerified,
        ),
      ],
    );
    return PreviewCardSurface(
      child: onTap == null ? content : InkWell(onTap: onTap, child: content),
    );
  }
}
