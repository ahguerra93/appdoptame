import 'package:flutter/material.dart';
import 'package:flutter_card_swiper/flutter_card_swiper.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../common/widgets/app_wordmark.dart';
import '../../../common/widgets/signed_pet_photo.dart';
import '../../../config/routing/router.dart';
import '../../../di/di.dart';
import '../../auth/presentation/cubit/session_cubit.dart';
import '../domain/pet_catalog.dart';
import '../domain/pet_catalog_filters.dart';
import 'cubit/pet_catalog_cubit.dart';
import 'cubit/pet_favorite_actions_cubit.dart';
import 'pet_attribute_chip.dart';
import 'pet_attribute_labels.dart';
import 'pet_catalog_failure_message.dart';
import 'pet_favorite_button.dart';

class PetsDashboardScreen extends StatelessWidget {
  const PetsDashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final accountId = context.select(
      (SessionCubit cubit) => switch (cubit.state) {
        SessionSignedIn(:final account, signingOut: false) => account.id,
        _ => null,
      },
    );
    if (accountId == null) return const SizedBox.shrink();
    final accountGeneration = context.select(
      (PetFavoriteActionsCubit cubit) => cubit.state.accountGeneration,
    );

    return BlocProvider(
      key: ValueKey((accountId, accountGeneration)),
      create: (context) => getIt<PetCatalogCubit>(
        param1: accountId,
        param2: context.read<PetFavoriteActionsCubit>(),
      )..reset(),
      child: ScaffoldMessenger(child: _PetsDashboard(accountId: accountId)),
    );
  }
}

class _PetsDashboard extends StatelessWidget {
  const _PetsDashboard({required this.accountId});

  final String accountId;

  Future<void> _openFilters(BuildContext context) async {
    final cubit = context.read<PetCatalogCubit>();
    final selection = await context.pushNamed<PetFilterSelection>(
      AppRoutes.petFiltersName,
      extra: cubit.filters,
    );
    if (context.mounted && selection != null) await cubit.reset(selection);
  }

  void _onOpen(BuildContext context, String petId) {
    context.pushNamed(
      AppRoutes.petDetailName,
      pathParameters: {AppRoutes.petId: petId},
    );
  }

  Future<void> _toggleFavorite(BuildContext context, String petId) async {
    final result = await context.read<PetCatalogCubit>().toggleFavorite(petId);
    if (result == null || !context.mounted) return;
    final session = context.read<SessionCubit>().state;
    if (session is! SessionSignedIn ||
        session.signingOut ||
        session.account.id != accountId) {
      return;
    }

    final (:isFavorite, :failure) = result;
    final message = failure == null
        ? (isFavorite ? 'Agregado a favoritos.' : 'Eliminado de favoritos.')
        : petCatalogFailureMessage(
            failure,
            isFavorite
                ? 'No pudimos agregar este perro a favoritos. Inténtalo de nuevo.'
                : 'No pudimos quitar este perro de favoritos. Inténtalo de nuevo.',
          );
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  Widget _buildCatalog(BuildContext context, PetCatalogState state) {
    final cubit = context.read<PetCatalogCubit>();
    switch (state) {
      case PetCatalogLoading():
        return const Center(
          child: CircularProgressIndicator(semanticsLabel: 'Cargando perros'),
        );
      case PetCatalogFailed(:final failure):
        return _CatalogMessage(
          message: petCatalogFailureMessage(
            failure,
            'No pudimos cargar los perros.',
          ),
          action: 'Reintentar',
          onAction: cubit.reset,
        );
      case PetCatalogLoaded(:final cards):
        final trailingCard = _buildTrailingCard(context, state);
        if (cards.isEmpty) return trailingCard;
        return _CatalogSwiper(
          key: ValueKey(state.deckId),
          state: state,
          accountId: accountId,
          trailingCard: trailingCard,
          onOpen: (petId) => _onOpen(context, petId),
          onToggleFavorite: (petId) => _toggleFavorite(context, petId),
        );
    }
  }

  Widget _buildTrailingCard(BuildContext context, PetCatalogLoaded state) {
    final cubit = context.read<PetCatalogCubit>();
    if (state.pageFailure case final failure?) {
      return _CatalogMessage(
        message: petCatalogFailureMessage(
          failure,
          'No pudimos cargar más perros.',
        ),
        action: 'Reintentar',
        onAction: cubit.loadNextPage,
      );
    }
    if (state.hasMore) {
      return const Center(
        child: CircularProgressIndicator(semanticsLabel: 'Cargando más perros'),
      );
    }
    if (state.cards.isEmpty) {
      return _CatalogMessage(
        message: 'No encontramos perros con esta selección.',
        action: 'Filtros',
        onAction: () => _openFilters(context),
      );
    }
    return _CatalogMessage(
      message: 'Ya viste a todos los perros',
      action: 'Volver a ver',
      onAction: cubit.reset,
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final imageHeight = (MediaQuery.sizeOf(context).width * 0.87).clamp(
      270.0,
      370.0,
    );
    final textScaler = MediaQuery.textScalerOf(context);
    final captionHeight =
        220.0 + (textScaler.scale(100) - 100).clamp(0.0, double.infinity);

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
                  _HeaderIcon(
                    icon: Icons.tune_rounded,
                    tooltip: 'Filtros',
                    onTap: () => _openFilters(context),
                  ),
                  const SizedBox(width: 8),
                  const Expanded(
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: AppWordmark(fontSize: 24),
                    ),
                  ),
                  const SizedBox(width: 8),
                  _HeaderIcon(
                    icon: Icons.notifications_none_rounded,
                    onTap: () {},
                  ),
                ],
              ),
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(20, 6, 20, 28),
                children: [
                  Text(
                    'Encuentra a tu mejor amigo',
                    style: theme.textTheme.headlineLarge?.copyWith(
                      color: scheme.onSurface,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Conoce a quien está esperando por ti.',
                    style: theme.textTheme.bodyLarge?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 24),
                  SizedBox(
                    height: imageHeight + captionHeight + 16,
                    child: _buildCatalog(
                      context,
                      context.watch<PetCatalogCubit>().state,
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

class _CatalogSwiper extends StatefulWidget {
  const _CatalogSwiper({
    super.key,
    required this.state,
    required this.accountId,
    required this.trailingCard,
    required this.onOpen,
    required this.onToggleFavorite,
  });

  final PetCatalogLoaded state;
  final String accountId;
  final Widget trailingCard;
  final ValueChanged<String> onOpen;
  final ValueChanged<String> onToggleFavorite;

  @override
  State<_CatalogSwiper> createState() => _CatalogSwiperState();
}

class _CatalogSwiperState extends State<_CatalogSwiper> {
  int _swiperRevision = 0;

  bool _onSwipe(int index, int? _, CardSwiperDirection direction) {
    final cubit = context.read<PetCatalogCubit>();
    final deckId = widget.state.deckId;
    if (direction == CardSwiperDirection.left) {
      // CardSwiper advances internally for either direction. Rebuild it at the
      // previous position and cancel its own index change.
      if (cubit.goBack(deckId, index)) setState(() => _swiperRevision++);
      return false;
    }
    return direction == CardSwiperDirection.right &&
        cubit.advance(deckId, index);
  }

  Widget _buildCard(BuildContext context, int index, int _, int _) {
    final state = widget.state;
    final isFront = index == state.position;
    if (index == state.cards.length) {
      return isFront
          ? ColoredBox(color: Colors.transparent, child: widget.trailingCard)
          : const SizedBox.shrink();
    }

    final pet = state.cards[index].pet;
    return IgnorePointer(
      ignoring: !isFront,
      child: ExcludeSemantics(
        excluding: !isFront,
        child: _PetCard(
          key: ValueKey(pet.id),
          pet: pet,
          accountId: widget.accountId,
          onLike: isFront && !state.pendingFavoriteIds.contains(pet.id)
              ? () => widget.onToggleFavorite(pet.id)
              : null,
          onOpen: isFront ? () => widget.onOpen(pet.id) : null,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = widget.state;
    final hasCurrentPet = state.position < state.cards.length;
    final canGoBack = state.position > 0;
    final failure = state.pageFailure;
    return Column(
      children: [
        if (hasCurrentPet && failure != null)
          _CatalogMessage(
            message: petCatalogFailureMessage(
              failure,
              'No pudimos cargar más perros.',
            ),
            action: 'Reintentar',
            onAction: context.read<PetCatalogCubit>().loadNextPage,
            compact: true,
          ),
        Expanded(
          child: CardSwiper(
            // CardSwiper captures allowed directions when it creates its animation.
            key: ValueKey((_swiperRevision, canGoBack, hasCurrentPet)),
            cardsCount: state.cards.length + 1,
            initialIndex: state.position,
            isLoop: false,
            allowedSwipeDirection: AllowedSwipeDirection.only(
              left: canGoBack,
              right: hasCurrentPet,
            ),
            showBackCardOnUndo: true,
            undoDirection: UndoDirection.left,
            padding: const EdgeInsets.only(bottom: 16),
            scale: 0.96,
            backCardOffset: const Offset(0, 16),
            onSwipe: _onSwipe,
            cardBuilder: _buildCard,
          ),
        ),
      ],
    );
  }
}

class _CatalogMessage extends StatelessWidget {
  const _CatalogMessage({
    required this.message,
    required this.action,
    required this.onAction,
    this.compact = false,
  });

  final String message;
  final String action;
  final VoidCallback onAction;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    if (compact) {
      return Wrap(
        alignment: WrapAlignment.center,
        crossAxisAlignment: WrapCrossAlignment.center,
        spacing: 8,
        children: [
          Text(message, textAlign: TextAlign.center),
          TextButton(onPressed: onAction, child: Text(action)),
        ],
      );
    }
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        spacing: 16,
        children: [
          Text(
            message,
            style: Theme.of(context).textTheme.titleLarge,
            textAlign: TextAlign.center,
          ),
          FilledButton(onPressed: onAction, child: Text(action)),
        ],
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
  const _PetCard({
    super.key,
    required this.pet,
    required this.accountId,
    required this.onLike,
    this.onOpen,
  });

  final CatalogPet pet;
  final String accountId;
  final VoidCallback? onLike;
  final VoidCallback? onOpen;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(32),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.09),
            blurRadius: 26,
            offset: const Offset(0, 10),
          ),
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
                  SignedPetPhoto(
                    accountId: accountId,
                    url: pet.cover?.url,
                    expiresAt: pet.cover?.expiresAt,
                    semanticLabel: 'Foto de ${pet.name}',
                  ),
                  Material(
                    type: MaterialType.transparency,
                    child: InkWell(
                      onTap: onOpen,
                      excludeFromSemantics: true,
                      canRequestFocus: false,
                    ),
                  ),
                  if (onOpen != null)
                    PositionedDirectional(
                      end: 16,
                      bottom: 16,
                      child: PetFavoriteButton(
                        petName: pet.name,
                        isFavorite: pet.isFavorite,
                        onPressed: onLike,
                      ),
                    ),
                ],
              ),
            ),
            Semantics(
              button: onOpen != null,
              label: onOpen == null ? null : 'Ver detalles de ${pet.name}',
              child: InkWell(
                onTap: onOpen,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(24, 20, 24, 28),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        pet.name,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.displayLarge?.copyWith(
                          fontSize: 42,
                          fontWeight: FontWeight.w800,
                          height: 1.05,
                          color: scheme.onSurface,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        petAgeLabels[pet.age]!,
                        style: theme.textTheme.titleLarge?.copyWith(
                          color: scheme.onSurface,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      if (petSexLabels[pet.sex] != null ||
                          catalogPetSizeLabels[pet.size] != null) ...[
                        const SizedBox(height: 16),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: [
                            if (petSexLabels[pet.sex] case final sex?)
                              PetAttributeChip(
                                icon: Icons.pets_rounded,
                                label: sex,
                                tone: PetAttributeTone.gold,
                              ),
                            if (catalogPetSizeLabels[pet.size] case final size?)
                              PetAttributeChip(
                                icon: Icons.straighten_rounded,
                                label: size,
                                tone: PetAttributeTone.orange,
                              ),
                          ],
                        ),
                      ],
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
