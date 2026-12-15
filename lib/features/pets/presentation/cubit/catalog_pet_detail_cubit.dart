import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/pet_catalog.dart';
import '../../domain/pet_catalog_repository.dart';
import '../../domain/pet_catalog_use_cases.dart';
import 'pet_favorite_actions_cubit.dart';

sealed class CatalogPetDetailState {
  const CatalogPetDetailState();
}

final class CatalogPetDetailLoading extends CatalogPetDetailState {
  const CatalogPetDetailLoading();
}

final class CatalogPetDetailLoaded extends CatalogPetDetailState {
  const CatalogPetDetailLoaded(this.profile, {this.savingFavorite = false});

  final CatalogPetProfile profile;
  final bool savingFavorite;
}

final class CatalogPetDetailUnavailable extends CatalogPetDetailState {
  const CatalogPetDetailUnavailable();
}

final class CatalogPetDetailFailed extends CatalogPetDetailState {
  const CatalogPetDetailFailed(this.failure);

  final PetCatalogFailure failure;
}

final class CatalogPetDetailCubit extends Cubit<CatalogPetDetailState> {
  CatalogPetDetailCubit(
    this._findPet,
    this._favorites,
    this._petId,
    this._accountId,
  ) : _accountGeneration = _favorites.state.accountGeneration,
      _favoriteRevision = _favorites.state.revision,
      super(const CatalogPetDetailLoading()) {
    _favoriteChanges = _favorites.stream.listen((_) => _syncFavorites());
  }

  final FindCatalogPet _findPet;
  final PetFavoriteActionsCubit _favorites;
  final String _petId;
  final String _accountId;
  final int _accountGeneration;
  int _request = 0;
  late final StreamSubscription<PetFavoriteActionsState> _favoriteChanges;
  int _favoriteRevision;
  Timer? _galleryExpiry;

  Future<PetCatalogFailure?> toggleFavorite() async {
    final current = state;
    if (!_hasAccount || current is! CatalogPetDetailLoaded) return null;
    final result = await _favorites.toggle(
      accountId: _accountId,
      petId: _petId,
      wasFavorite: current.profile.pet.isFavorite,
    );
    _syncFavorites();
    return _hasAccount ? result?.failure : null;
  }

  void _syncFavorites() {
    final changes = _favorites.state;
    if (!_hasAccount) return;
    if (state case final CatalogPetDetailLoaded current) {
      final updated = _withFavorite(
        current.profile,
        changes,
        _favoriteRevision,
      );
      if (updated.profile != current.profile ||
          updated.savingFavorite != current.savingFavorite) {
        emit(updated);
      }
    }
    _favoriteRevision = changes.revision;
  }

  Future<void> refresh() async {
    if (!_hasAccount) return;
    _syncFavorites();
    final request = ++_request;
    final readRevision = _favorites.state.revision;
    _galleryExpiry?.cancel();
    if (state is CatalogPetDetailFailed) emit(const CatalogPetDetailLoading());
    try {
      final profile = await _findPet(_petId);
      if (!_isCurrent(request)) return;
      emit(
        profile == null
            ? const CatalogPetDetailUnavailable()
            : _withFavorite(profile, _favorites.state, readRevision),
      );
      if (profile != null) _scheduleGalleryRefresh(profile.gallery);
    } on PetCatalogFailure catch (failure) {
      if (_isCurrent(request)) emit(CatalogPetDetailFailed(failure));
    }
  }

  bool get _hasAccount =>
      !isClosed && _favorites.state.belongsTo(_accountId, _accountGeneration);

  bool _isCurrent(int request) => _hasAccount && request == _request;

  CatalogPetDetailLoaded _withFavorite(
    CatalogPetProfile profile,
    PetFavoriteActionsState changes,
    int readRevision,
  ) => CatalogPetDetailLoaded(
    profile.copyWith(
      pet: profile.pet.copyWith(
        isFavorite: changes.resolve(
          _petId,
          profile.pet.isFavorite,
          readRevision,
        ),
      ),
    ),
    savingFavorite: changes.pending.containsKey(_petId),
  );

  void _scheduleGalleryRefresh(List<CatalogPetPhoto> photos) {
    final now = DateTime.now();
    final expirations = photos
        .map((photo) => photo.expiresAt)
        .where((expiration) => expiration.isAfter(now));
    if (expirations.isEmpty) return;
    final next = expirations.reduce((a, b) => a.isBefore(b) ? a : b);
    _galleryExpiry = Timer(next.difference(now), () => unawaited(refresh()));
  }

  @override
  Future<void> close() {
    _galleryExpiry?.cancel();
    unawaited(_favoriteChanges.cancel());
    return super.close();
  }
}
