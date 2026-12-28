import 'dart:async';

import 'package:appdoptame/features/pets/domain/pet_catalog.dart';
import 'package:appdoptame/features/pets/domain/pet_catalog_use_cases.dart';
import 'package:appdoptame/features/pets/presentation/cubit/favorite_pets_cubit.dart';
import 'package:appdoptame/features/pets/presentation/cubit/pet_favorite_actions_cubit.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/fake_pet_catalog.dart';

void main() {
  const accountId = 'test-user';

  test(
    'blocks overlapping writes and ignores completion after an account switch',
    () async {
      final pending = Completer<void>();
      final repository = FakePetCatalogRepository(
        onSetFavorite: (_, _, _) => pending.future,
      );
      final actions = PetFavoriteActionsCubit(SetPetFavorite(repository))
        ..setAccount(accountId);
      addTearDown(actions.close);

      Future<FavoriteWriteResult?> save() => actions.toggle(
        accountId: accountId,
        petId: catalogBimba.id,
        wasFavorite: false,
      );
      final write = save();
      expect(actions.state.pending, {catalogBimba.id: false});
      expect(await save(), isNull);
      expect(repository.favoriteWrites, hasLength(1));

      actions.setAccount('another-user');
      actions.setAccount(accountId);
      pending.complete();
      expect(await write, isNull);
      expect(actions.state.pending, isEmpty);
      expect(actions.state.confirmed, isEmpty);
    },
  );

  test(
    'a page started before a removal cannot restore the saved row',
    () async {
      final stalePage = Completer<FavoritePetsPage>();
      final refreshed = Completer<FavoritePetsPage>();
      final entry = FavoritePet(
        petId: catalogBimba.id,
        savedAt: DateTime.utc(2026, 12, 14),
        pet: catalogBimba.copyWith(isFavorite: true),
        isAvailable: true,
      );
      var refreshes = 0;
      final repository = FakePetCatalogRepository(
        onLoadFavorites: (_, page) async {
          if (page == 1) return stalePage.future;
          if (refreshes++ == 0) {
            return FavoritePetsPage(entries: [entry], hasMore: true);
          }
          return refreshed.future;
        },
      );
      final actions = PetFavoriteActionsCubit(SetPetFavorite(repository))
        ..setAccount(accountId);
      final list = FavoritePetsCubit(
        LoadFavoritePets(repository),
        actions,
        accountId,
      );
      addTearDown(actions.close);
      addTearDown(list.close);
      await list.setActive(true);

      final loadMore = list.loadNextPage();
      final removed = list.stream.firstWhere(
        (state) => state is FavoritePetsLoaded && state.entries.isEmpty,
      );
      await actions.toggle(
        accountId: accountId,
        petId: entry.petId,
        wasFavorite: true,
      );
      await removed;
      expect((list.state as FavoritePetsLoaded).entries, isEmpty);
      stalePage.complete(FavoritePetsPage(entries: [entry], hasMore: false));
      await loadMore;
      expect((list.state as FavoritePetsLoaded).entries, isEmpty);
      refreshed.complete(const FavoritePetsPage(entries: [], hasMore: false));
      await Future<void>.delayed(Duration.zero);
      expect(list.state, const FavoritePetsLoaded(entries: [], hasMore: false));
      expect(repository.favoritePages.map((request) => request.page), [
        0,
        1,
        0,
      ]);
    },
  );
}
