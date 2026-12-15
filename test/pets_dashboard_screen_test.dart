import 'dart:async';

import 'package:appdoptame/config/routing/router.dart';
import 'package:appdoptame/features/auth/domain/auth_account.dart';
import 'package:appdoptame/features/pets/domain/pet_catalog.dart';
import 'package:appdoptame/features/pets/domain/pet_catalog_repository.dart';
import 'package:appdoptame/features/pets/presentation/catalog_pet_detail_screen.dart';
import 'package:appdoptame/features/pets/presentation/pet_detail_screen.dart';
import 'package:appdoptame/features/pets/presentation/pet_detail_view.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/fake_auth.dart';
import 'support/fake_pet_catalog.dart';

void main() {
  for (final mode in [ThemeMode.light, ThemeMode.dark]) {
    testWidgets('dashboard and detail hearts match in ${mode.name} mode', (
      tester,
    ) async {
      _usePhoneSize(tester);
      final router = await pumpSignedInApp(
        tester,
        initialLocation: AppRoutes.pets,
        themeMode: mode,
      );
      final dashboardSave = _heartWithTooltip('Me gusta Bimba');
      final dashboardRemove = _heartWithTooltip('Quitar Me gusta a Bimba');
      _expectHeartColors(tester, dashboardSave, isFavorite: false, mode: mode);
      await tester.tap(dashboardSave);
      await tester.pumpAndSettle();
      _expectHeartColors(tester, dashboardRemove, isFavorite: true, mode: mode);

      unawaited(
        router.pushNamed<void>(
          AppRoutes.petDetailName,
          pathParameters: {AppRoutes.petId: AppRoutes.bimba},
        ),
      );
      await tester.pumpAndSettle();
      expect(find.byType(PetDetailScreen), findsOneWidget);
      final detailSave = _heartWithTooltip('Agregar a favoritos');
      final detailRemove = _heartWithTooltip('Quitar de favoritos');
      _expectHeartColors(tester, detailSave, isFavorite: false, mode: mode);
      await tester.tap(detailSave);
      await tester.pumpAndSettle();
      _expectHeartColors(tester, detailRemove, isFavorite: true, mode: mode);
    });
  }

  testWidgets('the heart and swipe gestures work independently', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 740);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    var saved = true;
    final catalog = FakePetCatalogRepository(
      onLoad: (_, _) async => PetCatalogPage(
        pets: [
          catalogBimba.copyWith(isFavorite: saved),
          ...fakeCatalogPets.skip(1),
        ],
        hasMore: false,
      ),
      onSetFavorite: (_, _, value) async => saved = value,
    );
    await pumpSignedInApp(
      tester,
      initialLocation: AppRoutes.pets,
      catalogRepository: catalog,
    );

    final bimbaHeart = _heartWithTooltip('Me gusta Bimba');
    final selectedBimbaHeart = _heartWithTooltip('Quitar Me gusta a Bimba');
    expect(tester.widget<IconButton>(selectedBimbaHeart).isSelected, isTrue);
    expect(_heartWithTooltip('Me gusta Yali'), findsNothing);
    await tester.tap(selectedBimbaHeart);
    await tester.pumpAndSettle();
    expect(tester.widget<IconButton>(bimbaHeart).isSelected, isFalse);
    await _expectAndDismissSnackBar(tester, 'Eliminado de favoritos.');
    await tester.tap(bimbaHeart);
    await tester.pumpAndSettle();
    expect(tester.widget<IconButton>(selectedBimbaHeart).isSelected, isTrue);
    await _expectAndDismissSnackBar(tester, 'Agregado a favoritos.');
    await tester.tap(selectedBimbaHeart);
    await tester.pumpAndSettle();
    await _expectAndDismissSnackBar(tester, 'Eliminado de favoritos.');
    expect(catalog.favoriteWrites, [
      for (final isFavorite in [false, true, false])
        (
          accountId: FakeAuthRepository.testAccount.id,
          petId: catalogBimba.id,
          isFavorite: isFavorite,
        ),
    ]);
    expect(catalog.pages, hasLength(1));

    await _swipe(tester, 'Bimba', left: true);
    expect(bimbaHeart, findsOneWidget);
    await _swipe(tester, 'Bimba');
    expect(_heartWithTooltip('Me gusta Yali'), findsOneWidget);
    await _swipe(tester, 'Yali', left: true);
    expect(tester.widget<IconButton>(bimbaHeart).isSelected, isFalse);
    expect(catalog.pages, hasLength(1));

    const dogs = ['Bimba', 'Yali', 'Croqueta', 'Luna', 'Coco'];
    for (final dog in dogs) {
      final heart = _heartWithTooltip('Me gusta $dog');
      expect(tester.widget<IconButton>(heart).isSelected, isFalse);
      expect(find.text(dog), findsOneWidget);
      await _swipe(tester, dog);
      expect(find.text(dog), findsNothing);
      expect(heart, findsNothing);
    }

    final end = find.text('Ya viste a todos los perros');
    expect(end, findsOneWidget);
    await tester.timedDragFrom(
      tester.getCenter(end),
      const Offset(-180, 0),
      const Duration(milliseconds: 250),
    );
    await tester.pumpAndSettle();
    expect(_heartWithTooltip('Me gusta Coco'), findsOneWidget);
    expect(end, findsNothing);
    await _swipe(tester, 'Coco');
    expect(end, findsOneWidget);
    await tester.tap(find.widgetWithText(FilledButton, 'Volver a ver'));
    await tester.pumpAndSettle();
    expect(find.text('Bimba'), findsOneWidget);
    expect(tester.widget<IconButton>(bimbaHeart).isSelected, isFalse);
    expect(catalog.pages.map((request) => request.page), [0, 0]);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'waits for the write, preserves the heart on failure, and retries',
    (tester) async {
      _usePhoneSize(tester);
      final firstWrite = Completer<void>();
      var attempts = 0;
      final catalog = FakePetCatalogRepository(
        onSetFavorite: (_, _, save) async {
          final attempt = attempts++;
          if (attempt == 0) await firstWrite.future;
          if (attempt == 3) throw PetCatalogFailure.session;
          if (!save) throw PetCatalogFailure.retryable;
        },
      );
      await pumpSignedInApp(
        tester,
        initialLocation: AppRoutes.pets,
        catalogRepository: catalog,
      );

      final heart = _heartWithTooltip('Me gusta Bimba');
      await tester.tap(heart);
      await tester.pumpAndSettle();
      expect(tester.widget<IconButton>(heart).isSelected, isFalse);
      expect(tester.widget<IconButton>(heart).onPressed, isNull);
      expect(find.byType(SnackBar), findsNothing);
      await tester.tap(heart);
      expect(catalog.favoriteWrites, hasLength(1));
      await _swipe(tester, 'Bimba');
      expect(find.text('Yali'), findsOneWidget);
      expect(
        tester.widget<IconButton>(_heartWithTooltip('Me gusta Yali')).onPressed,
        isNotNull,
      );
      await _swipe(tester, 'Yali', left: true);

      await tester.tapAt(Offset(195, tester.getCenter(heart).dy - 80));
      await tester.pumpAndSettle();
      expect(find.byType(CatalogPetDetailScreen), findsOneWidget);
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(tester.widget<IconButton>(heart).onPressed, isNull);

      firstWrite.completeError(PetCatalogFailure.retryable);
      await tester.pumpAndSettle();
      expect(tester.widget<IconButton>(heart).onPressed, isNotNull);
      await _expectAndDismissSnackBar(
        tester,
        'No pudimos agregar este perro a favoritos. Inténtalo de nuevo.',
      );
      await tester.tap(heart);
      await tester.pumpAndSettle();
      final selectedHeart = _heartWithTooltip('Quitar Me gusta a Bimba');
      expect(tester.widget<IconButton>(selectedHeart).isSelected, isTrue);
      await _expectAndDismissSnackBar(tester, 'Agregado a favoritos.');

      await tester.tap(selectedHeart);
      await tester.pumpAndSettle();
      expect(tester.widget<IconButton>(selectedHeart).isSelected, isTrue);
      expect(tester.widget<IconButton>(selectedHeart).onPressed, isNotNull);
      await _expectAndDismissSnackBar(
        tester,
        'No pudimos quitar este perro de favoritos. Inténtalo de nuevo.',
      );
      await tester.tap(selectedHeart);
      await tester.pumpAndSettle();
      expect(tester.widget<IconButton>(selectedHeart).isSelected, isTrue);
      await _expectAndDismissSnackBar(
        tester,
        'Tu sesión ha vencido. Vuelve a iniciar sesión.',
      );
      expect(catalog.favoriteWrites.map((write) => write.isFavorite), [
        true,
        true,
        false,
        false,
      ]);
    },
  );

  testWidgets('ignores a favorite write completed for the previous account', (
    tester,
  ) async {
    _usePhoneSize(tester);
    final auth = FakeAuthRepository.signedIn();
    final write = Completer<void>();
    final catalog = FakePetCatalogRepository(
      onSetFavorite: (_, _, _) => write.future,
    );
    await pumpSignedInApp(
      tester,
      initialLocation: AppRoutes.pets,
      catalogRepository: catalog,
      auth: auth,
    );
    final heart = _heartWithTooltip('Me gusta Bimba');
    await tester.tap(heart);
    await tester.pumpAndSettle();
    expect(tester.widget<IconButton>(heart).onPressed, isNull);

    auth.setAccount(
      const AuthAccount(id: 'different-user', email: 'next@example.test'),
    );
    await tester.pumpAndSettle();
    expect(tester.widget<IconButton>(heart).onPressed, isNotNull);
    write.complete();
    await tester.pumpAndSettle();
    expect(tester.widget<IconButton>(heart).isSelected, isFalse);
    expect(find.byType(SnackBar), findsNothing);
  });

  testWidgets(
    'prefetches, keeps cards after failure, and retries the same page',
    (tester) async {
      _usePhoneSize(tester);
      var nextPageAttempts = 0;
      final catalog = FakePetCatalogRepository(
        onLoad: (page, _) async {
          if (page == 0) {
            return PetCatalogPage(
              pets: fakeCatalogPets.take(3).toList(),
              hasMore: true,
            );
          }
          if (nextPageAttempts++ == 0) throw PetCatalogFailure.retryable;
          return PetCatalogPage(
            pets: fakeCatalogPets.skip(2).toList(),
            hasMore: false,
          );
        },
      );
      await pumpSignedInApp(
        tester,
        initialLocation: AppRoutes.pets,
        catalogRepository: catalog,
      );
      expect(catalog.pages.map((request) => request.page), [0]);

      await _swipe(tester, 'Bimba');
      expect(find.text('Yali'), findsOneWidget);
      expect(catalog.pages.map((request) => request.page), [0, 1]);
      expect(find.text('No pudimos cargar más perros.'), findsOneWidget);

      final retry = find.widgetWithText(TextButton, 'Reintentar');
      expect(retry.hitTestable(), findsOneWidget);
      await tester.tap(retry);
      await tester.pumpAndSettle();
      expect(catalog.pages.map((request) => request.page), [0, 1, 1]);
      expect(find.text('Yali'), findsOneWidget);
      expect(find.text('No pudimos cargar más perros.'), findsNothing);
      await tester.drag(find.byType(Scrollable), const Offset(0, 340));
      await tester.pumpAndSettle();

      await _swipe(tester, 'Yali');
      await _swipe(tester, 'Croqueta');
      await _swipe(tester, 'Luna', left: true);
      expect(_heartWithTooltip('Me gusta Croqueta'), findsOneWidget);
      expect(catalog.pages.map((request) => request.page), [0, 1, 1]);
      await _swipe(tester, 'Croqueta');
      await _swipe(tester, 'Luna');
      await _swipe(tester, 'Coco');
      expect(find.text('Ya viste a todos los perros'), findsOneWidget);
    },
  );

  testWidgets('retries an initial failure and shows an empty catalog', (
    tester,
  ) async {
    _usePhoneSize(tester);
    var calls = 0;
    final catalog = FakePetCatalogRepository(
      onLoad: (_, _) async {
        if (calls++ == 0) throw PetCatalogFailure.retryable;
        return const PetCatalogPage(pets: [], hasMore: false);
      },
    );
    await pumpSignedInApp(
      tester,
      initialLocation: AppRoutes.pets,
      catalogRepository: catalog,
    );

    expect(find.text('No pudimos cargar los perros.'), findsOneWidget);
    await tester.tap(find.widgetWithText(FilledButton, 'Reintentar'));
    await tester.pumpAndSettle();

    expect(catalog.pages.map((request) => request.page), [0, 0]);
    expect(
      find.text('No encontramos perros con esta selección.'),
      findsOneWidget,
    );
    expect(find.text('Ya viste a todos los perros'), findsNothing);
  });

  testWidgets('ignores a catalog response from the previous account', (
    tester,
  ) async {
    _usePhoneSize(tester);
    final pending = Completer<PetCatalogPage>();
    final auth = FakeAuthRepository.signedIn();
    var requests = 0;
    final catalog = FakePetCatalogRepository(
      onLoad: (_, _) async {
        if (requests++ == 0) return pending.future;
        return PetCatalogPage(pets: [fakeCatalogPets.last], hasMore: false);
      },
    );
    await pumpSignedInApp(
      tester,
      initialLocation: AppRoutes.pets,
      catalogRepository: catalog,
      auth: auth,
      settle: false,
    );
    await tester.pump();
    expect(requests, 1);
    auth.setAccount(
      const AuthAccount(id: 'different-user', email: 'next@example.test'),
    );
    await tester.pumpAndSettle();
    expect(find.text('Coco'), findsOneWidget);

    pending.complete(
      const PetCatalogPage(pets: [catalogBimba], hasMore: false),
    );
    await tester.pumpAndSettle();
    expect(find.text('Coco'), findsOneWidget);
    expect(find.text('Bimba'), findsNothing);
    expect(requests, 2);
  });

  testWidgets(
    'opens a live detail link and checks availability after adoption',
    (tester) async {
      _usePhoneSize(tester);
      var details = 0;
      final catalog = FakePetCatalogRepository(
        onFind: (petId) async {
          expect(petId, catalogBimba.id);
          if (details++ > 0) return null;
          return CatalogPetProfile(
            pet: catalogBimba.copyWith(isFavorite: true),
            shelterName: 'Refugio de prueba',
            gallery: [],
          );
        },
      );
      await pumpSignedInApp(
        tester,
        initialLocation: '${AppRoutes.pets}/${catalogBimba.id}',
        catalogRepository: catalog,
      );
      expect(find.byType(CatalogPetDetailScreen), findsOneWidget);
      expect(
        tester.widget<PetDetailView>(find.byType(PetDetailView)).shelterName,
        'Refugio de prueba',
      );
      final removeFavorite = _heartWithTooltip('Quitar de favoritos');
      expect(removeFavorite, findsOneWidget);
      await tester.tap(removeFavorite);
      await tester.pumpAndSettle();
      expect(_heartWithTooltip('Agregar a favoritos'), findsOneWidget);
      expect(catalog.favoriteWrites.single.petId, catalogBimba.id);
      expect(catalog.favoriteWrites.single.isFavorite, isFalse);

      final adopt = find.widgetWithText(FilledButton, 'Adoptar');
      await tester.scrollUntilVisible(adopt, 200);
      await tester.tap(adopt);
      await tester.pumpAndSettle();
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();

      expect(
        find.text('Este perro ya no está disponible para adopción.'),
        findsOneWidget,
      );
      expect(catalog.details, [catalogBimba.id, catalogBimba.id]);
    },
  );
}

Finder _heartWithTooltip(String tooltip) => find.byWidgetPredicate(
  (widget) => widget is IconButton && widget.tooltip == tooltip,
);

void _expectHeartColors(
  WidgetTester tester,
  Finder heart, {
  required bool isFavorite,
  required ThemeMode mode,
}) {
  final theme = Theme.of(tester.element(heart));
  expect(
    theme.brightness,
    mode == ThemeMode.light ? Brightness.light : Brightness.dark,
  );
  final icon = find.descendant(
    of: heart,
    matching: find.byIcon(
      isFavorite ? Icons.favorite_rounded : Icons.favorite_border_rounded,
    ),
  );
  final material = find.descendant(of: heart, matching: find.byType(Material));
  final scheme = theme.colorScheme;
  expect(tester.widget<Material>(material).color, scheme.primary);
  expect(
    IconTheme.of(tester.element(icon)).color,
    mode == ThemeMode.light ? scheme.onSurface : scheme.onPrimary,
  );
}

Future<void> _expectAndDismissSnackBar(
  WidgetTester tester,
  String message,
) async {
  expect(find.text(message), findsOneWidget);
  final context = tester.element(find.text('Bimba'));
  ScaffoldMessenger.of(context).removeCurrentSnackBar();
  await tester.pumpAndSettle();
  expect(find.byType(SnackBar), findsNothing);
}

void _usePhoneSize(WidgetTester tester) {
  tester.view.physicalSize = const Size(390, 740);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
}

Future<void> _swipe(
  WidgetTester tester,
  String name, {
  bool left = false,
}) async {
  final heart = _heartWithTooltip('Me gusta $name');
  final photoPoint = Offset(195, tester.getCenter(heart).dy - 80);
  await tester.timedDragFrom(
    photoPoint,
    Offset(left ? -180 : 180, 0),
    const Duration(milliseconds: 250),
  );
  await tester.pumpAndSettle();
}
