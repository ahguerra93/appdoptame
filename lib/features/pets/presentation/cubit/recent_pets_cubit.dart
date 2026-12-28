import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/pet_catalog.dart';
import '../../domain/pet_catalog_repository.dart';
import '../../domain/pet_catalog_use_cases.dart';

sealed class RecentPetsState {
  const RecentPetsState([this.pets = const []]);

  final List<CatalogPet> pets;
}

final class RecentPetsLoading extends RecentPetsState {
  const RecentPetsLoading();
}

final class RecentPetsLoaded extends RecentPetsState {
  const RecentPetsLoaded(super.pets);
}

final class RecentPetsFailed extends RecentPetsState {
  const RecentPetsFailed(super.pets, this.failure);

  final PetCatalogFailure failure;
}

final class RecentPetsCubit extends Cubit<RecentPetsState> {
  RecentPetsCubit(this._loadRecentPets, this._accountId)
    : super(const RecentPetsLoading());

  final LoadRecentPets _loadRecentPets;
  final String _accountId;
  bool _loading = false;
  Timer? _coverExpiry;

  Future<void> refresh() async {
    if (isClosed || _loading) return;
    _loading = true;
    _coverExpiry?.cancel();
    final previous = state.pets;
    emit(
      previous.isEmpty ? const RecentPetsLoading() : RecentPetsLoaded(previous),
    );
    try {
      final pets = await _loadRecentPets(_accountId);
      if (isClosed) return;
      emit(RecentPetsLoaded(List.unmodifiable(pets)));
      _scheduleCoverRefresh(pets);
    } on PetCatalogFailure catch (failure) {
      if (!isClosed) {
        emit(
          RecentPetsFailed(
            failure == PetCatalogFailure.session ? const [] : previous,
            failure,
          ),
        );
      }
    } finally {
      _loading = false;
    }
  }

  void _scheduleCoverRefresh(List<CatalogPet> pets) {
    final now = DateTime.now();
    DateTime? nextExpiry;
    for (final pet in pets) {
      final expiry = pet.cover?.expiresAt;
      if (expiry != null &&
          expiry.isAfter(now) &&
          (nextExpiry == null || expiry.isBefore(nextExpiry))) {
        nextExpiry = expiry;
      }
    }
    if (nextExpiry != null) {
      _coverExpiry = Timer(
        nextExpiry.difference(now),
        () => unawaited(refresh()),
      );
    }
  }

  @override
  Future<void> close() {
    _coverExpiry?.cancel();
    return super.close();
  }
}
