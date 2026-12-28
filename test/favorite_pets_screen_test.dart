import 'dart:async';

import 'package:appdoptame/config/routing/router.dart';
import 'package:appdoptame/features/auth/domain/auth_account.dart';
import 'package:appdoptame/features/pets/domain/pet_catalog.dart';
import 'package:appdoptame/features/pets/domain/pet_catalog_repository.dart';
import 'package:appdoptame/features/pets/presentation/catalog_pet_detail_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/fake_auth.dart';
import 'support/fake_pet_catalog.dart';

void main() {
  testWidgets('synchronizes the catalog, detail and saved list', (
    tester,
  ) async {
    _usePhoneSize(tester);
    var saved = false;
    final detailRead = Completer<CatalogPetProfile?>();
    final catalog = FakePetCatalogRepository(
      onLoadFavorites: (_, _) async => FavoritePetsPage(
        entries: [if (saved) savedCatalogPet(catalogBimba)],
        hasMore: false,
      ),
      onFind: (_) => detailRead.future,
      onSetFavorite: (_, _, isFavorite) async => saved = isFavorite,
    );
    await pumpSignedInApp(
      tester,
      initialLocation: AppRoutes.pets,
      catalogRepository: catalog,
    );

    expect(catalog.favoritePages, isEmpty);
    await tester.tap(find.byTooltip('Me gusta Bimba'));
    await tester.pumpAndSettle();
    await tester.tap(find.bySemanticsLabel('Favoritos'));
    await tester.pumpAndSettle();
    final card = find.byKey(ValueKey(catalogBimba.id));
    expect(card, findsOneWidget);

    await tester.ensureVisible(find.text('Bimba'));
    await tester.tap(find.text('Bimba'));
    await tester.pump();
    expect(catalog.details, [catalogBimba.id]);
    detailRead.complete(
      CatalogPetProfile(
        pet: catalogBimba.copyWith(isFavorite: true),
        shelterName: null,
        gallery: const [],
      ),
    );
    await tester.pumpAndSettle();
    expect(find.byType(CatalogPetDetailScreen), findsOneWidget);
    await tester.tap(find.byTooltip('Quitar de favoritos'));
    await tester.pumpAndSettle();
    expect(find.byTooltip('Agregar a favoritos'), findsOneWidget);
    await tester.tap(find.byTooltip('Volver'));
    await tester.pumpAndSettle();
    expect(find.text('Aún no tienes mascotas favoritas.'), findsOneWidget);

    await tester.tap(find.bySemanticsLabel('Adopta'));
    await tester.pumpAndSettle();
    expect(find.byTooltip('Me gusta Bimba'), findsOneWidget);
    await tester.tap(find.byTooltip('Me gusta Bimba'));
    await tester.pumpAndSettle();
    await tester.tap(find.bySemanticsLabel('Favoritos'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Quitar a Bimba de favoritos'));
    await tester.pumpAndSettle();
    expect(card, findsNothing);
    await tester.tap(find.bySemanticsLabel('Adopta'));
    await tester.pumpAndSettle();
    expect(find.byTooltip('Me gusta Bimba'), findsOneWidget);
    expect(
      catalog.favoriteWrites.map((write) => (write.petId, write.isFavorite)),
      [
        (catalogBimba.id, true),
        (catalogBimba.id, false),
        (catalogBimba.id, true),
        (catalogBimba.id, false),
      ],
    );
  });

  testWidgets('retries loads and removes a hidden pet after a failed write', (
    tester,
  ) async {
    _usePhoneSize(tester);
    const hiddenId = 'hidden-id';
    var firstAttempts = 0;
    var nextAttempts = 0;
    var removeAttempts = 0;
    final catalog = FakePetCatalogRepository(
      onLoadFavorites: (_, page) async {
        if (page == 0) {
          if (firstAttempts++ == 0) throw PetCatalogFailure.retryable;
          return FavoritePetsPage(
            entries: [
              if (removeAttempts < 2)
                FavoritePet(
                  petId: hiddenId,
                  savedAt: DateTime.utc(2026, 12, 14, 12),
                  pet: null,
                  isAvailable: false,
                ),
            ],
            hasMore: removeAttempts < 2,
          );
        }
        if (nextAttempts++ == 0) throw PetCatalogFailure.retryable;
        return FavoritePetsPage(
          entries: [savedCatalogPet(catalogBimba, isAvailable: false)],
          hasMore: false,
        );
      },
      onSetFavorite: (_, _, _) async {
        if (removeAttempts++ == 0) throw PetCatalogFailure.retryable;
      },
    );
    await pumpSignedInApp(
      tester,
      initialLocation: AppRoutes.favorites,
      catalogRepository: catalog,
    );
    expect(find.text('No pudimos cargar tus favoritos.'), findsOneWidget);
    await tester.tap(find.text('Reintentar'));
    await tester.pumpAndSettle();
    final hidden = find.byKey(const ValueKey(hiddenId));
    expect(hidden, findsOneWidget);
    expect(find.text('Mascota no disponible'), findsOneWidget);
    expect(find.textContaining('Guardado el'), findsOneWidget);
    expect(find.text('Adoptar'), findsNothing);

    final more = find.text('Cargar más');
    await tester.ensureVisible(more);
    await tester.tap(more);
    await tester.pumpAndSettle();
    expect(find.text('No pudimos cargar más favoritos.'), findsOneWidget);
    expect(hidden, findsOneWidget);
    await tester.ensureVisible(find.text('Reintentar'));
    await tester.tap(find.text('Reintentar'));
    await tester.pumpAndSettle();
    expect(find.textContaining('No disponible para adopción'), findsOneWidget);
    expect(find.text('Adoptar'), findsNothing);
    expect(
      find.bySemanticsLabel(RegExp('Ver detalles de Bimba')),
      findsNothing,
    );

    final remove = find.byTooltip('Quitar mascota no disponible de favoritos');
    await tester.ensureVisible(remove);
    await tester.tap(remove);
    await tester.pumpAndSettle();
    expect(find.textContaining('No pudimos quitar este perro'), findsOneWidget);
    expect(hidden, findsOneWidget);
    await tester.tap(remove);
    await tester.pumpAndSettle();
    expect(find.text('Aún no tienes mascotas favoritas.'), findsOneWidget);
    expect(catalog.favoriteWrites.map((write) => write.petId), [
      hiddenId,
      hiddenId,
    ]);
    expect(catalog.favoritePages.map((request) => request.page), [
      0,
      0,
      1,
      1,
      0,
    ]);
  });

  testWidgets('discards a list response from the previous account', (
    tester,
  ) async {
    _usePhoneSize(tester);
    final auth = FakeAuthRepository.signedIn();
    final oldPage = Completer<FavoritePetsPage>();
    const newAccount = AuthAccount(
      id: 'another-user',
      email: 'another@example.test',
    );
    final catalog = FakePetCatalogRepository(
      onLoadFavorites: (accountId, _) async => accountId == newAccount.id
          ? FavoritePetsPage(
              entries: [savedCatalogPet(fakeCatalogPets.last)],
              hasMore: false,
            )
          : oldPage.future,
    );
    await pumpSignedInApp(
      tester,
      initialLocation: AppRoutes.favorites,
      auth: auth,
      catalogRepository: catalog,
      settle: false,
    );
    await tester.pump();
    expect(
      catalog.favoritePages.single.accountId,
      FakeAuthRepository.testAccount.id,
    );
    auth.setAccount(newAccount);
    await tester.pumpAndSettle();
    expect(find.text('Coco'), findsOneWidget);
    oldPage.complete(
      FavoritePetsPage(
        entries: [savedCatalogPet(catalogBimba)],
        hasMore: false,
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Bimba'), findsNothing);
    expect(find.text('Coco'), findsOneWidget);
    expect(catalog.favoritePages.last.accountId, newAccount.id);
  });

  testWidgets('pull-to-refresh keeps the saved cards while loading', (
    tester,
  ) async {
    _usePhoneSize(tester);
    final refreshed = Completer<FavoritePetsPage>();
    var reads = 0;
    final catalog = FakePetCatalogRepository(
      onLoadFavorites: (_, _) async => reads++ == 0
          ? FavoritePetsPage(
              entries: [savedCatalogPet(catalogBimba)],
              hasMore: false,
            )
          : refreshed.future,
    );
    await pumpSignedInApp(
      tester,
      initialLocation: AppRoutes.favorites,
      catalogRepository: catalog,
    );
    await tester.drag(find.byType(Scrollable), const Offset(0, 350));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(catalog.favoritePages, hasLength(2));
    expect(find.text('Bimba'), findsOneWidget);
    refreshed.complete(const FavoritePetsPage(entries: [], hasMore: false));
    await tester.pumpAndSettle();
    expect(find.text('Aún no tienes mascotas favoritas.'), findsOneWidget);
  });
}

void _usePhoneSize(WidgetTester tester) {
  tester.view.physicalSize = const Size(390, 760);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
}
