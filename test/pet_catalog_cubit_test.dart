import 'dart:async';

import 'package:appdoptame/features/pets/domain/pet_catalog.dart';
import 'package:appdoptame/features/pets/domain/pet_catalog_filters.dart';
import 'package:appdoptame/features/pets/domain/pet_catalog_use_cases.dart';
import 'package:appdoptame/features/pets/presentation/cubit/pet_catalog_cubit.dart';
import 'package:appdoptame/features/pets/presentation/cubit/pet_favorite_actions_cubit.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/fake_pet_catalog.dart';

void main() {
  test('preserves the pending heart through a deck reset', () async {
    final write = Completer<void>();
    var requests = 0;
    final repository = FakePetCatalogRepository(
      onLoad: (_, _) async => PetCatalogPage(
        pets: [catalogBimba.copyWith(isFavorite: requests++ != 0)],
        hasMore: false,
      ),
      onSetFavorite: (_, _, _) => write.future,
    );
    final cubit = _createCubit(repository);
    addTearDown(cubit.close);
    await cubit.reset();

    final toggle = cubit.toggleFavorite(catalogBimba.id);
    await cubit.reset();
    final loaded = cubit.state as PetCatalogLoaded;
    expect(loaded.pendingFavoriteIds, {catalogBimba.id});
    expect(loaded.cards.single.pet.isFavorite, isFalse);
    expect(await cubit.toggleFavorite(catalogBimba.id), isNull);
    expect(repository.favoriteWrites, hasLength(1));

    write.complete();
    expect(await toggle, (isFavorite: true, failure: null));
    final updated = cubit.state as PetCatalogLoaded;
    expect(updated.pendingFavoriteIds, isEmpty);
    expect(updated.cards.single.pet.isFavorite, isTrue);
    expect(updated.deckId, loaded.deckId);
  });

  test(
    'keeps a confirmed removal through a stale reset and accepts a fresh read',
    () async {
      final write = Completer<void>();
      final stalePage = Completer<PetCatalogPage>();
      final savedPage = PetCatalogPage(
        pets: [catalogBimba.copyWith(isFavorite: true)],
        hasMore: false,
      );
      var requests = 0;
      final repository = FakePetCatalogRepository(
        onLoad: (_, _) async =>
            requests++ == 1 ? await stalePage.future : savedPage,
        onSetFavorite: (_, _, _) => write.future,
      );
      final cubit = _createCubit(repository);
      addTearDown(cubit.close);
      await cubit.reset();

      final toggle = cubit.toggleFavorite(catalogBimba.id);
      final reset = cubit.reset();
      write.complete();
      expect(await toggle, (isFavorite: false, failure: null));

      stalePage.complete(savedPage);
      await reset;
      expect(
        (cubit.state as PetCatalogLoaded).cards.single.pet.isFavorite,
        isFalse,
      );

      await cubit.reset();
      expect(
        (cubit.state as PetCatalogLoaded).cards.single.pet.isFavorite,
        isTrue,
      );
    },
  );

  test('a late page cannot append to a filtered deck', () async {
    final oldPage = Completer<PetCatalogPage>();
    const filters = PetFilterSelection(ages: {PetAge.senior});
    final repository = FakePetCatalogRepository(
      onLoad: (page, selection) async {
        if (selection == filters) {
          return PetCatalogPage(pets: [fakeCatalogPets[1]], hasMore: false);
        }
        if (page > 0) return oldPage.future;
        return PetCatalogPage(
          pets: fakeCatalogPets.take(3).toList(),
          hasMore: true,
        );
      },
    );

    final cubit = _createCubit(repository);
    addTearDown(cubit.close);
    await cubit.reset();
    final oldDeckId = (cubit.state as PetCatalogLoaded).deckId;
    expect(cubit.advance(oldDeckId, 0), isTrue);
    expect(repository.pages.map((request) => request.page), [0, 1]);
    await cubit.reset(filters);
    oldPage.complete(PetCatalogPage(pets: fakeCatalogPets, hasMore: false));
    await Future<void>.delayed(Duration.zero);

    final loaded = cubit.state as PetCatalogLoaded;
    expect(loaded.cards.map((card) => card.pet.name), ['Yali']);
    expect(loaded.position, 0);
    expect(cubit.advance(oldDeckId, 0), isFalse);
  });

  test(
    'renews an expired cover by pet ID and keeps the current card',
    () async {
      final now = DateTime.utc(2026, 12, 14);
      final original = catalogBimba.copyWith(
        isFavorite: true,
        cover: CatalogPetPhoto(
          url: Uri.parse(
            'https://storage.example.test/cover.png?token=expired',
          ),
          expiresAt: now.subtract(const Duration(seconds: 1)),
        ),
      );
      final renewed = original.copyWith(
        isFavorite: false,
        cover: CatalogPetPhoto(
          url: Uri.parse('https://storage.example.test/cover.png?token=fresh'),
          expiresAt: now.add(const Duration(minutes: 15)),
        ),
      );
      var requests = 0;
      final repository = FakePetCatalogRepository(
        onLoad: (_, _) async => PetCatalogPage(
          pets: requests++ == 0
              ? [fakeCatalogPets[1], original]
              : [renewed, fakeCatalogPets[2]],
          hasMore: false,
        ),
      );
      final cubit = _createCubit(repository, now: () => now);
      addTearDown(cubit.close);
      await cubit.reset();
      final previous = cubit.state as PetCatalogLoaded;
      cubit.advance(previous.deckId, 0);
      final updated =
          await cubit.stream
                  .where(
                    (state) =>
                        state is PetCatalogLoaded &&
                        state.cards[1].pet.cover == renewed.cover,
                  )
                  .first
              as PetCatalogLoaded;
      expect(updated.deckId, previous.deckId);
      expect(updated.position, 1);
      expect(updated.cards.map((card) => card.pet.name), ['Yali', 'Bimba']);
      expect(updated.cards[1].pet.isFavorite, isTrue);
      expect(repository.pages.map((request) => request.page), [0, 0]);
    },
  );
}

PetCatalogCubit _createCubit(
  FakePetCatalogRepository repository, {
  DateTime Function()? now,
}) {
  final actions = PetFavoriteActionsCubit(SetPetFavorite(repository))
    ..setAccount('test-user');
  addTearDown(actions.close);
  return PetCatalogCubit(
    LoadPetCatalog(repository),
    actions,
    'test-user',
    now: now,
  );
}
