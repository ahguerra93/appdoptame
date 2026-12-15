import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/pet_catalog_repository.dart';
import '../../domain/pet_catalog_use_cases.dart';

typedef FavoriteChange = ({bool isFavorite, int revision});
typedef FavoriteWriteResult = ({bool isFavorite, PetCatalogFailure? failure});

final class PetFavoriteActionsState {
  const PetFavoriteActionsState({
    this.accountId,
    this.accountGeneration = 0,
    this.revision = 0,
    this.pending = const {},
    this.confirmed = const {},
  });

  final String? accountId;
  final int accountGeneration;
  final int revision;
  final Map<String, bool> pending;
  final Map<String, FavoriteChange> confirmed;

  bool belongsTo(String id, int generation) =>
      accountId == id && accountGeneration == generation;

  bool resolve(String petId, bool serverValue, int readRevision) {
    if (pending[petId] case final previous?) return previous;
    return switch (confirmed[petId]) {
      final change? when change.revision > readRevision => change.isFavorite,
      _ => serverValue,
    };
  }
}

final class PetFavoriteActionsCubit extends Cubit<PetFavoriteActionsState> {
  PetFavoriteActionsCubit(this._setFavorite)
    : super(const PetFavoriteActionsState());

  final SetPetFavorite _setFavorite;

  void setAccount(String? accountId) {
    if (state.accountId == accountId) return;
    emit(
      PetFavoriteActionsState(
        accountId: accountId,
        accountGeneration: state.accountGeneration + 1,
      ),
    );
  }

  Future<FavoriteWriteResult?> toggle({
    required String accountId,
    required String petId,
    required bool wasFavorite,
  }) async {
    if (isClosed ||
        state.accountId != accountId ||
        state.pending.containsKey(petId)) {
      return null;
    }
    final generation = state.accountGeneration;
    final isFavorite = !wasFavorite;
    emit(
      PetFavoriteActionsState(
        accountId: accountId,
        accountGeneration: generation,
        revision: state.revision,
        pending: Map.unmodifiable({...state.pending, petId: wasFavorite}),
        confirmed: state.confirmed,
      ),
    );

    PetCatalogFailure? failure;
    try {
      await _setFavorite(
        accountId: accountId,
        petId: petId,
        isFavorite: isFavorite,
      );
    } on PetCatalogFailure catch (error) {
      failure = error;
    }
    if (isClosed || generation != state.accountGeneration) return null;

    final revision = state.revision + (failure == null ? 1 : 0);
    emit(
      PetFavoriteActionsState(
        accountId: accountId,
        accountGeneration: generation,
        revision: revision,
        pending: Map.unmodifiable({...state.pending}..remove(petId)),
        confirmed: failure == null
            ? Map.unmodifiable({
                ...state.confirmed,
                petId: (isFavorite: isFavorite, revision: revision),
              })
            : state.confirmed,
      ),
    );
    return (isFavorite: isFavorite, failure: failure);
  }
}
