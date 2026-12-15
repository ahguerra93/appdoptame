import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

import '../../domain/pet_catalog.dart';
import '../../domain/pet_catalog_filters.dart';
import '../../domain/pet_catalog_repository.dart';
import '../../domain/pet_catalog_use_cases.dart';
import 'pet_favorite_actions_cubit.dart';

part 'pet_catalog_cubit.freezed.dart';

sealed class PetCatalogState {
  const PetCatalogState();
}

final class PetCatalogLoading extends PetCatalogState {
  const PetCatalogLoading();
}

final class PetCatalogFailed extends PetCatalogState {
  const PetCatalogFailed(this.failure);

  final PetCatalogFailure failure;
}

@freezed
abstract class PetCatalogLoaded extends PetCatalogState
    with _$PetCatalogLoaded {
  const PetCatalogLoaded._();

  const factory PetCatalogLoaded({
    required List<({CatalogPet pet, int page})> cards,
    required int deckId,
    required int nextPage,
    required bool hasMore,
    @Default(0) int position,
    @Default(false) bool loadingMore,
    PetCatalogFailure? pageFailure,
    @Default(<String>{}) Set<String> pendingFavoriteIds,
  }) = _PetCatalogLoaded;
}

final class PetCatalogCubit extends Cubit<PetCatalogState> {
  PetCatalogCubit(
    this._loadCatalog,
    this._favorites,
    this._accountId, {
    DateTime Function()? now,
  }) : _now = now ?? DateTime.now,
       _accountGeneration = _favorites.state.accountGeneration,
       _favoriteRevision = _favorites.state.revision,
       super(const PetCatalogLoading()) {
    _favoriteChanges = _favorites.stream.listen((_) => _syncFavorites());
  }

  final LoadPetCatalog _loadCatalog;
  final PetFavoriteActionsCubit _favorites;
  final String _accountId;
  final int _accountGeneration;
  final DateTime Function() _now;
  PetFilterSelection _filters = const PetFilterSelection();
  int _generation = 0;
  final Set<int> _renewingPages = {};
  late final StreamSubscription<PetFavoriteActionsState> _favoriteChanges;
  int _favoriteRevision;
  Timer? _coverExpiry;

  PetFilterSelection get filters => _filters;

  Future<void> reset([PetFilterSelection? filters]) async {
    if (!_hasAccount) return;
    _filters = filters ?? _filters;
    final generation = ++_generation;
    _coverExpiry?.cancel();
    _renewingPages.clear();
    emit(const PetCatalogLoading());
    _syncFavorites();
    final favoriteRevision = _favorites.state.revision;
    try {
      final page = await _loadCatalog(page: 0, filters: _filters);
      if (!_isCurrent(generation)) return;
      emit(
        PetCatalogLoaded(
          cards: _appendCards(const [], page.pets, 0, favoriteRevision),
          deckId: generation,
          nextPage: 1,
          hasMore: page.hasMore,
          pendingFavoriteIds: _favorites.state.pending.keys.toSet(),
        ),
      );
      _onPositionChanged();
    } on PetCatalogFailure catch (failure) {
      if (_isCurrent(generation)) emit(PetCatalogFailed(failure));
    }
  }

  Future<FavoriteWriteResult?> toggleFavorite(String petId) async {
    final current = state;
    if (!_hasAccount ||
        current is! PetCatalogLoaded ||
        current.position >= current.cards.length) {
      return null;
    }
    final pet = current.cards[current.position].pet;
    if (pet.id != petId) return null;
    final result = await _favorites.toggle(
      accountId: _accountId,
      petId: petId,
      wasFavorite: pet.isFavorite,
    );
    _syncFavorites();
    return _hasAccount ? result : null;
  }

  void _syncFavorites() {
    final changes = _favorites.state;
    if (!_hasAccount) return;
    if (state case final PetCatalogLoaded current) {
      emit(
        current.copyWith(
          pendingFavoriteIds: changes.pending.keys.toSet(),
          cards: changes.revision == _favoriteRevision
              ? current.cards
              : [
                  for (final card in current.cards)
                    (
                      page: card.page,
                      pet: card.pet.copyWith(
                        isFavorite: changes.resolve(
                          card.pet.id,
                          card.pet.isFavorite,
                          _favoriteRevision,
                        ),
                      ),
                    ),
                ],
        ),
      );
    }
    _favoriteRevision = changes.revision;
  }

  bool advance(int deckId, int position) =>
      _move(deckId, position, position + 1);

  bool goBack(int deckId, int position) =>
      _move(deckId, position, position - 1);

  bool _move(int deckId, int position, int target) {
    final current = state;
    if (current is! PetCatalogLoaded ||
        current.deckId != deckId ||
        current.position != position ||
        target < 0 ||
        target > current.cards.length) {
      return false;
    }
    emit(current.copyWith(position: target));
    _onPositionChanged();
    return true;
  }

  Future<void> loadNextPage() async {
    if (!_hasAccount) return;
    _syncFavorites();
    final current = state;
    if (current is! PetCatalogLoaded ||
        !current.hasMore ||
        current.loadingMore) {
      return;
    }

    final generation = _generation;
    final index = current.nextPage;
    emit(current.copyWith(loadingMore: true, pageFailure: null));
    final favoriteRevision = _favorites.state.revision;
    try {
      final page = await _loadCatalog(page: index, filters: _filters);
      if (!_isCurrent(generation)) return;
      final latest = state as PetCatalogLoaded;
      final cards = _appendCards(
        latest.cards,
        page.pets,
        index,
        favoriteRevision,
      );
      emit(
        latest.copyWith(
          cards: cards,
          nextPage: index + 1,
          hasMore: page.hasMore,
          loadingMore: false,
        ),
      );
      // An offset page can contain only already-seen IDs if listings shifted.
      _onPositionChanged();
    } on PetCatalogFailure catch (failure) {
      if (!_isCurrent(generation)) return;
      final latest = state as PetCatalogLoaded;
      emit(latest.copyWith(loadingMore: false, pageFailure: failure));
    }
  }

  void _onPositionChanged() {
    _scheduleCoverExpiry();
    _prefetch();
  }

  void _prefetch() {
    final current = state;
    if (current is PetCatalogLoaded &&
        current.cards.length - current.position <= 2 &&
        current.pageFailure == null) {
      unawaited(loadNextPage());
    }
  }

  void _scheduleCoverExpiry() {
    _coverExpiry?.cancel();
    final current = state;
    if (current is! PetCatalogLoaded ||
        current.position >= current.cards.length) {
      return;
    }
    final (:pet, :page) = current.cards[current.position];
    final cover = pet.cover;
    if (cover == null || _renewingPages.contains(page)) return;
    _coverExpiry = Timer(
      cover.expiresAt.difference(_now()),
      () => unawaited(_renewCovers(page)),
    );
  }

  Future<void> _renewCovers(int page) async {
    final generation = _generation;
    if (!_hasAccount || !_renewingPages.add(page)) return;
    var covers = <String, CatalogPetPhoto?>{};
    try {
      final response = await _loadCatalog(page: page, filters: _filters);
      covers = {for (final pet in response.pets) pet.id: pet.cover};
    } on PetCatalogFailure {
      // A missing replacement leaves a placeholder until the deck is reloaded.
    }
    if (!_isCurrent(generation)) return;

    _renewingPages.remove(page);
    final current = state as PetCatalogLoaded;
    final now = _now();
    emit(
      current.copyWith(
        cards: [
          for (final card in current.cards)
            if (card.page == page &&
                (covers.containsKey(card.pet.id) ||
                    card.pet.cover?.expiresAt.isAfter(now) == false))
              (
                pet: card.pet.copyWith(
                  cover: switch (covers[card.pet.id]) {
                    final photo? when photo.expiresAt.isAfter(now) => photo,
                    _ => null,
                  },
                ),
                page: page,
              )
            else
              card,
        ],
      ),
    );
    _scheduleCoverExpiry();
  }

  List<({CatalogPet pet, int page})> _appendCards(
    List<({CatalogPet pet, int page})> existing,
    List<CatalogPet> pets,
    int page,
    int favoriteRevision,
  ) {
    final seen = {for (final card in existing) card.pet.id};
    return [
      ...existing,
      for (final pet in pets)
        if (seen.add(pet.id))
          (pet: _reconcileFavorite(pet, favoriteRevision), page: page),
    ];
  }

  CatalogPet _reconcileFavorite(CatalogPet pet, int readRevision) =>
      pet.copyWith(
        isFavorite: _favorites.state.resolve(
          pet.id,
          pet.isFavorite,
          readRevision,
        ),
      );

  bool get _hasAccount =>
      !isClosed && _favorites.state.belongsTo(_accountId, _accountGeneration);

  bool _isCurrent(int generation) => _hasAccount && _generation == generation;

  @override
  Future<void> close() {
    _coverExpiry?.cancel();
    unawaited(_favoriteChanges.cancel());
    return super.close();
  }
}
