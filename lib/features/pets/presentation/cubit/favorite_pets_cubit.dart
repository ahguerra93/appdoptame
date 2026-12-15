import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

import '../../domain/pet_catalog.dart';
import '../../domain/pet_catalog_repository.dart';
import '../../domain/pet_catalog_use_cases.dart';
import 'pet_favorite_actions_cubit.dart';

part 'favorite_pets_cubit.freezed.dart';

sealed class FavoritePetsState {
  const FavoritePetsState();
}

final class FavoritePetsLoading extends FavoritePetsState {
  const FavoritePetsLoading();
}

final class FavoritePetsFailed extends FavoritePetsState {
  const FavoritePetsFailed(this.failure);

  final PetCatalogFailure failure;
}

@freezed
abstract class FavoritePetsLoaded extends FavoritePetsState
    with _$FavoritePetsLoaded {
  const FavoritePetsLoaded._();

  const factory FavoritePetsLoaded({
    required List<FavoritePet> entries,
    required bool hasMore,
    @Default(false) bool refreshing,
    @Default(false) bool loadingMore,
    PetCatalogFailure? refreshFailure,
    PetCatalogFailure? pageFailure,
  }) = _FavoritePetsLoaded;
}

final class FavoritePetsCubit extends Cubit<FavoritePetsState> {
  FavoritePetsCubit(this._load, this._actions, this._accountId)
    : _accountGeneration = _actions.state.accountGeneration,
      _favoriteRevision = _actions.state.revision,
      super(const FavoritePetsLoading()) {
    _changes = _actions.stream.listen((_) => _syncFavorites());
  }

  final LoadFavoritePets _load;
  final PetFavoriteActionsCubit _actions;
  final String _accountId;
  final int _accountGeneration;
  late final StreamSubscription<PetFavoriteActionsState> _changes;
  int _favoriteRevision;
  int _generation = 0;
  int _nextPage = 0;
  bool _active = false;
  bool _refreshing = false;

  Future<void> setActive(bool active) async {
    if (isClosed || _active == active) return;
    _active = active;
    if (active) await refresh();
  }

  Future<void> refresh() => _refresh();

  Future<void> _refresh({bool restart = false}) async {
    if (!_hasAccount || (_refreshing && !restart)) {
      return;
    }
    final generation = ++_generation;
    final previous = state;
    _refreshing = true;
    emit(
      previous is FavoritePetsLoaded
          ? previous.copyWith(
              refreshing: true,
              loadingMore: false,
              refreshFailure: null,
              pageFailure: null,
            )
          : const FavoritePetsLoading(),
    );
    try {
      final response = await _load(accountId: _accountId, page: 0);
      if (!_isCurrent(generation)) return;
      _nextPage = 1;
      emit(
        FavoritePetsLoaded(
          entries: response.entries,
          hasMore: response.hasMore,
        ),
      );
    } on PetCatalogFailure catch (failure) {
      if (!_isCurrent(generation)) return;
      final latest = state;
      emit(
        latest is FavoritePetsLoaded
            ? latest.copyWith(refreshing: false, refreshFailure: failure)
            : FavoritePetsFailed(failure),
      );
    } finally {
      if (generation == _generation) _refreshing = false;
    }
  }

  Future<void> loadNextPage() async {
    final current = state;
    if (!_hasAccount ||
        current is! FavoritePetsLoaded ||
        !current.hasMore ||
        current.refreshing ||
        current.loadingMore ||
        current.refreshFailure != null) {
      return;
    }
    final generation = _generation;
    final page = _nextPage;
    emit(current.copyWith(loadingMore: true, pageFailure: null));
    try {
      final response = await _load(accountId: _accountId, page: page);
      if (!_isCurrent(generation)) return;
      final seen = {for (final entry in current.entries) entry.petId};
      _nextPage++;
      emit(
        current.copyWith(
          entries: [
            ...current.entries,
            for (final entry in response.entries)
              if (seen.add(entry.petId)) entry,
          ],
          hasMore: response.hasMore,
          loadingMore: false,
          pageFailure: null,
        ),
      );
    } on PetCatalogFailure catch (failure) {
      if (!_isCurrent(generation)) return;
      emit(current.copyWith(loadingMore: false, pageFailure: failure));
    }
  }

  void _syncFavorites() {
    final changes = _actions.state;
    if (!_hasAccount || changes.revision <= _favoriteRevision) {
      return;
    }
    final removedIds = {
      for (final entry in changes.confirmed.entries)
        if (entry.value.revision > _favoriteRevision && !entry.value.isFavorite)
          entry.key,
    };
    _favoriteRevision = changes.revision;
    if (state case final FavoritePetsLoaded current) {
      emit(
        current.copyWith(
          entries: [
            for (final entry in current.entries)
              if (!removedIds.contains(entry.petId)) entry,
          ],
          loadingMore: false,
          refreshing: false,
        ),
      );
    }
    if (_active) {
      unawaited(_refresh(restart: true));
    } else {
      _generation++;
      _refreshing = false;
    }
  }

  bool get _hasAccount =>
      !isClosed && _actions.state.belongsTo(_accountId, _accountGeneration);

  bool _isCurrent(int generation) =>
      _hasAccount &&
      generation == _generation &&
      _favoriteRevision == _actions.state.revision;

  @override
  Future<void> close() {
    unawaited(_changes.cancel());
    return super.close();
  }
}
