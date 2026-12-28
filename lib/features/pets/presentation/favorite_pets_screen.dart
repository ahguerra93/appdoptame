import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../app_colors.dart';
import '../../../app_text_styles.dart';
import '../../../common/app_dimens.dart';
import '../../../config/routing/router.dart';
import '../../../di/di.dart';
import '../../auth/presentation/cubit/session_cubit.dart';
import 'adopter_adoptions_content.dart';
import 'adoption_preview.dart';
import 'cubit/adopter_adoptions_cubit.dart';
import 'cubit/favorite_pets_cubit.dart';
import 'cubit/pet_favorite_actions_cubit.dart';
import 'pet_catalog_failure_message.dart';
import 'saved_favorite_pets_content.dart';

enum _FavoritesTab {
  favorites('Favoritos'),
  inProgress('En proceso');

  const _FavoritesTab(this.label);
  final String label;
}

class FavoritePetsScreen extends StatelessWidget {
  const FavoritePetsScreen({super.key});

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

    return MultiBlocProvider(
      key: ValueKey((accountId, accountGeneration)),
      providers: [
        BlocProvider(
          create: (context) => getIt<FavoritePetsCubit>(
            param1: accountId,
            param2: context.read<PetFavoriteActionsCubit>(),
          ),
        ),
        BlocProvider(
          create: (_) => getIt<AdopterAdoptionsCubit>(param1: accountId),
        ),
      ],
      child: ScaffoldMessenger(child: _FavoritePets(accountId: accountId)),
    );
  }
}

class _FavoritePets extends StatefulWidget {
  const _FavoritePets({required this.accountId});

  final String accountId;

  @override
  State<_FavoritePets> createState() => _FavoritePetsState();
}

class _FavoritePetsState extends State<_FavoritePets> {
  _FavoritesTab _tab = _FavoritesTab.favorites;
  bool _branchActive = false;

  bool get _isFavorites => _tab == _FavoritesTab.favorites;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // The indexed shell keeps inactive branches mounted with tickers disabled.
    _branchActive = TickerMode.valuesOf(context).enabled;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _updateActivity();
    });
  }

  void _updateActivity() {
    unawaited(
      context.read<FavoritePetsCubit>().setActive(
        _branchActive && _isFavorites,
      ),
    );
    unawaited(
      context.read<AdopterAdoptionsCubit>().setActive(
        _branchActive && !_isFavorites,
      ),
    );
  }

  void _selectTab(_FavoritesTab tab) {
    if (_tab == tab) return;
    setState(() => _tab = tab);
    _updateActivity();
  }

  Future<void> _refreshSelectedTab() => _isFavorites
      ? context.read<FavoritePetsCubit>().refresh()
      : context.read<AdopterAdoptionsCubit>().refresh();

  void _openPet(String petId) {
    context.pushNamed(
      AppRoutes.petDetailName,
      pathParameters: {AppRoutes.petId: petId},
    );
  }

  void _previewAdoption() => showAdoptionPreview(context);

  Future<void> _removePet(String petId) async {
    final result = await context.read<PetFavoriteActionsCubit>().toggle(
      accountId: widget.accountId,
      petId: petId,
      wasFavorite: true,
    );
    final failure = result?.failure;
    if (!mounted || failure == null) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          petCatalogFailureMessage(
            failure,
            'No pudimos quitar este perro de favoritos. Inténtalo de nuevo.',
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final blue = theme.brightness == Brightness.light
        ? AppColors.favoritesBlue
        : scheme.primary;

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: SafeArea(
        bottom: false,
        child: Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 620),
            child: RefreshIndicator(
              onRefresh: _refreshSelectedTab,
              child: SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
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
                                          ?.copyWith(
                                            fontWeight: FontWeight.w800,
                                          ),
                                    ),
                                    onPressed: () => _selectTab(tab),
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
                    if (_isFavorites)
                      BlocBuilder<FavoritePetsCubit, FavoritePetsState>(
                        builder: _buildFavorites,
                      )
                    else
                      BlocBuilder<AdopterAdoptionsCubit, AdopterAdoptionsState>(
                        builder: _buildAdoptions,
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

  Widget _buildFavorites(BuildContext context, FavoritePetsState state) {
    final cubit = context.read<FavoritePetsCubit>();
    final pending = context.select(
      (PetFavoriteActionsCubit actions) => actions.state.pending,
    );
    final theme = Theme.of(context);
    return SavedFavoritePetsContent(
      state: state,
      pending: pending,
      accountId: widget.accountId,
      buttonColor: theme.brightness == Brightness.light
          ? AppColors.favoritesBlue
          : theme.colorScheme.primary,
      onOpenPet: _openPet,
      onAdopt: _previewAdoption,
      onRemovePet: _removePet,
      onRetry: cubit.refresh,
      onLoadMore: cubit.loadNextPage,
    );
  }

  Widget _buildAdoptions(BuildContext context, AdopterAdoptionsState state) {
    final cubit = context.read<AdopterAdoptionsCubit>();
    return AdopterAdoptionsContent(
      accountId: widget.accountId,
      state: state,
      onRetry: cubit.refresh,
      onLoadMore: cubit.loadNextPage,
    );
  }
}
