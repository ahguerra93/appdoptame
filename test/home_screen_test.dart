import 'dart:async';

import 'package:appdoptame/config/routing/router.dart';
import 'package:appdoptame/features/auth/domain/auth_account.dart';
import 'package:appdoptame/features/pets/domain/pet_catalog.dart';
import 'package:appdoptame/features/pets/domain/pet_catalog_repository.dart';
import 'package:appdoptame/features/pets/presentation/catalog_pet_detail_screen.dart';
import 'package:appdoptame/features/pets/presentation/preview_card.dart';
import 'package:appdoptame/features/shelters/domain/shelter_directory_entry.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/fake_auth.dart';
import 'support/fake_pet_catalog.dart';

const _shelters = [
  ShelterDirectoryEntry(
    id: '1',
    name: 'Refugio Andino',
    city: 'La Paz',
    identityVerified: true,
  ),
  ShelterDirectoryEntry(id: '2', name: 'Refugio del Valle', city: 'Cochabamba'),
  ShelterDirectoryEntry(id: '3', name: 'Refugio Norte', city: 'El Alto'),
];

void main() {
  testWidgets(
    'Recién llegados shows loading, retry, and empty states locally',
    (tester) async {
      await tester.binding.setSurfaceSize(const Size(800, 1100));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      final firstLoad = Completer<List<CatalogPet>>();
      var loads = 0;
      final catalog = FakePetCatalogRepository(
        onLoadRecent: (_) => ++loads == 1 ? firstLoad.future : Future.value([]),
      );
      await pumpSignedInApp(
        tester,
        initialLocation: AppRoutes.home,
        catalogRepository: catalog,
        directoryRepository: FakeShelterDirectoryRepository(
          () async => _shelters,
        ),
        settle: false,
      );
      await tester.pump();
      expect(find.bySemanticsLabel('Cargando recién llegados'), findsOneWidget);
      expect(find.text(_shelters.first.name), findsOneWidget);
      expect(find.bySemanticsLabel('Refugio verificado'), findsOneWidget);

      firstLoad.completeError(PetCatalogFailure.retryable);
      await tester.pumpAndSettle();
      expect(
        find.text('No se pudieron cargar los recién llegados.'),
        findsOneWidget,
      );
      await tester.tap(find.text('Reintentar'));
      await tester.pumpAndSettle();

      expect(loads, 2);
      expect(find.text('No hay recién llegados disponibles.'), findsOneWidget);
      expect(find.text(_shelters.first.name), findsOneWidget);
    },
  );

  testWidgets(
    'Recién llegados opens live details and retries refresh locally',
    (tester) async {
      await tester.binding.setSurfaceSize(const Size(800, 1100));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      final refresh = Completer<List<CatalogPet>>();
      var loads = 0;
      final catalog = FakePetCatalogRepository(
        onLoadRecent: (_) => switch (++loads) {
          1 => Future.value([catalogBimba]),
          2 => refresh.future,
          _ => Future.value([]),
        },
      );
      await pumpSignedInApp(
        tester,
        initialLocation: AppRoutes.home,
        catalogRepository: catalog,
      );
      expect(find.text('Adulto'), findsOneWidget);
      await tester.tap(find.text(catalogBimba.name));
      await tester.pumpAndSettle();
      expect(find.byType(CatalogPetDetailScreen), findsOneWidget);
      expect(catalog.details, [catalogBimba.id]);

      await tester.tap(find.byTooltip('Volver'));
      await tester.pumpAndSettle();
      expect(loads, 2);
      expect(find.text(catalogBimba.name), findsOneWidget);

      refresh.completeError(PetCatalogFailure.retryable);
      await tester.pumpAndSettle();
      expect(find.text(catalogBimba.name), findsOneWidget);
      await tester.tap(find.text('Reintentar'));
      await tester.pumpAndSettle();
      expect(find.text(catalogBimba.name), findsNothing);
      expect(find.text('No hay recién llegados disponibles.'), findsOneWidget);
    },
  );

  testWidgets('Recién llegados discards results for the previous account', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(800, 1100));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    final firstLoad = Completer<List<CatalogPet>>();
    final auth = FakeAuthRepository.signedIn();
    final catalog = FakePetCatalogRepository(
      onLoadRecent: (account) => account == FakeAuthRepository.testAccount.id
          ? firstLoad.future
          : Future.value([fakeCatalogPets.last]),
    );
    await pumpSignedInApp(
      tester,
      initialLocation: AppRoutes.home,
      auth: auth,
      catalogRepository: catalog,
      settle: false,
    );
    await tester.pump();
    expect(catalog.recentAccounts, [FakeAuthRepository.testAccount.id]);

    auth.setAccount(const AuthAccount(id: 'next', email: 'next@example.test'));
    await tester.pumpAndSettle();
    expect(catalog.recentAccounts, [FakeAuthRepository.testAccount.id, 'next']);
    expect(find.text(fakeCatalogPets.last.name), findsOneWidget);

    firstLoad.complete([catalogBimba]);
    await tester.pumpAndSettle();
    expect(find.text(catalogBimba.name), findsNothing);
    expect(find.text(fakeCatalogPets.last.name), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Recién llegados reloads when a signed cover expires', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(800, 1100));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    const lifetime = Duration(minutes: 1);
    final withCover = catalogBimba.copyWith(
      cover: CatalogPetPhoto(
        url: Uri.parse('https://example.test/cover.png?token=example'),
        expiresAt: DateTime.now().toUtc().add(lifetime),
      ),
    );
    var loads = 0;
    final catalog = FakePetCatalogRepository(
      onLoadRecent: (_) async => ++loads == 1 ? [withCover] : [catalogBimba],
    );
    await pumpSignedInApp(
      tester,
      initialLocation: AppRoutes.home,
      catalogRepository: catalog,
    );
    expect(loads, 1);
    expect(find.text(catalogBimba.name), findsOneWidget);

    await tester.pump(lifetime);
    await tester.pumpAndSettle();
    expect(loads, 2);
    expect(find.text(catalogBimba.name), findsOneWidget);
  });

  testWidgets('Refugios shows loading, retry, and empty states locally', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(800, 1100));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    final firstLoad = Completer<List<ShelterDirectoryEntry>>();
    var loads = 0;
    await pumpSignedInApp(
      tester,
      initialLocation: AppRoutes.home,
      directoryRepository: FakeShelterDirectoryRepository(
        () => ++loads == 1 ? firstLoad.future : Future.value([]),
      ),
      settle: false,
    );
    await tester.pump();
    expect(find.bySemanticsLabel('Cargando refugios'), findsOneWidget);
    expect(find.text('Recién llegados'), findsOneWidget);

    firstLoad.completeError(Exception('Connection lost'));
    await tester.pumpAndSettle();
    expect(find.text('No se pudieron cargar los refugios.'), findsOneWidget);
    await tester.tap(find.text('Reintentar'));
    await tester.pumpAndSettle();

    expect(loads, 2);
    expect(find.text('No hay refugios disponibles.'), findsOneWidget);
    expect(find.text('Recién llegados'), findsOneWidget);
  });

  testWidgets(
    'Refugios ignores an in-flight result from the previous account',
    (tester) async {
      await tester.binding.setSurfaceSize(const Size(800, 1100));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      final firstLoad = Completer<List<ShelterDirectoryEntry>>();
      final auth = FakeAuthRepository.signedIn();
      var loads = 0;
      await pumpSignedInApp(
        tester,
        initialLocation: AppRoutes.home,
        auth: auth,
        directoryRepository: FakeShelterDirectoryRepository(
          () => ++loads == 1 ? firstLoad.future : Future.value([_shelters[1]]),
        ),
        settle: false,
      );
      await tester.pump();
      expect(loads, 1);

      auth.setAccount(
        const AuthAccount(id: 'next', email: 'next@example.test'),
      );
      await tester.pumpAndSettle();
      expect(loads, 2);
      expect(find.text(_shelters[1].name), findsOneWidget);
      expect(find.text(_shelters[1].city), findsOneWidget);

      firstLoad.complete([_shelters.first]);
      await tester.pumpAndSettle();
      expect(find.text(_shelters.first.name), findsNothing);
      expect(find.text(_shelters[1].name), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('Perfil switches views and can return to login', (tester) async {
    final router = await pumpSignedInApp(
      tester,
      initialLocation: AppRoutes.home,
    );

    expect(find.text('user'), findsNothing);
    await tester.tap(find.bySemanticsLabel('Perfil'));
    await tester.pumpAndSettle();

    expect(find.text('user'), findsOneWidget);
    await tester.tap(find.text('Cambiar a la vista de refugio'));
    await tester.pumpAndSettle();
    expect(
      router.routeInformationProvider.value.uri.path,
      AppRoutes.shelterRequests,
    );
    expect(find.text('Solicitudes de adopción'), findsOneWidget);
    expect(find.text('user'), findsNothing);

    await tester.tap(find.byTooltip('Perfil'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Cambiar a la vista de adopción'));
    await tester.pumpAndSettle();
    expect(router.routeInformationProvider.value.uri.path, AppRoutes.home);
    expect(find.text('user'), findsNothing);

    await tester.tap(find.bySemanticsLabel('Perfil'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Cerrar sesión'));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('emailField')), findsOneWidget);
    expect(router.routeInformationProvider.value.uri.path, AppRoutes.login);
    expect(router.canPop(), isFalse);
  });

  for (final themeMode in [ThemeMode.light, ThemeMode.dark]) {
    testWidgets('Inicio carousels scroll independently in ${themeMode.name}', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(320, 640);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      var loads = 0;
      await pumpSignedInApp(
        tester,
        initialLocation: AppRoutes.home,
        directoryRepository: FakeShelterDirectoryRepository(() async {
          loads++;
          return _shelters;
        }),
        themeMode: themeMode,
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context)
              .copyWith(textScaler: const TextScaler.linear(1.6)),
          child: child!,
        ),
      );

      expect(find.text('¡Hola, user!'), findsOneWidget);
      expect(find.bySemanticsLabel('Perfil'), findsOneWidget);
      expect(find.bySemanticsLabel('Notificaciones'), findsOneWidget);
      final adoptionTile = find.byKey(const Key('homeAdoptionTile'));
      final shelterTile = find.byKey(const Key('homeShelterTile'));
      expect(tester.getSize(adoptionTile), tester.getSize(shelterTile));
      expect(
        tester.getTopLeft(adoptionTile).dx,
        lessThan(tester.getTopLeft(shelterTile).dx),
      );
      expect(find.text('Esterilización'), findsNothing);
      expect(
        find.descendant(
          of: adoptionTile,
          matching: find.text('Quiero adoptar'),
        ),
        findsOneWidget,
      );
      expect(find.byType(PageView), findsNothing);

      Finder scrollable(String key) => find
          .descendant(
            of: find.byKey(PageStorageKey(key)),
            matching: find.byType(Scrollable),
          )
          .first;

      final shelters = scrollable('homeShelters');
      final arrivals = scrollable('homeRecentPets');
      expect(find.text('Refugios'), findsOneWidget);

      await Scrollable.ensureVisible(tester.element(shelters), alignment: 0.3);
      await tester.pumpAndSettle();
      final secondShelterCard = find.ancestor(
        of: find.text(_shelters[1].name),
        matching: find.byType(PreviewCardSurface),
      );
      final secondCardBounds = tester.getRect(secondShelterCard);
      final carouselRight = tester.getRect(shelters).right;
      expect(secondCardBounds.left, lessThan(carouselRight));
      expect(secondCardBounds.right, greaterThan(carouselRight));
      await tester.drag(shelters, const Offset(-120, 0));
      await tester.pumpAndSettle();
      final shelterPosition = tester.state<ScrollableState>(shelters).position;
      final shelterOffset = shelterPosition.pixels;
      expect(shelterOffset, greaterThan(0));

      await Scrollable.ensureVisible(tester.element(arrivals), alignment: 0.3);
      await tester.pumpAndSettle();
      expect(find.text('Recién llegados'), findsOneWidget);
      final arrivalsPosition = tester.state<ScrollableState>(arrivals).position;
      expect(arrivalsPosition.pixels, 0);
      await tester.drag(arrivals, const Offset(-120, 0));
      await tester.pumpAndSettle();
      final arrivalsOffset = arrivalsPosition.pixels;
      expect(arrivalsOffset, greaterThan(0));
      expect(shelterPosition.pixels, shelterOffset);

      await tester.tap(find.bySemanticsLabel('Favoritos'));
      await tester.pumpAndSettle();
      await tester.tap(find.bySemanticsLabel('Inicio'));
      await tester.pumpAndSettle();
      expect(
        tester.state<ScrollableState>(shelters).position.pixels,
        shelterOffset,
      );
      expect(
        tester.state<ScrollableState>(arrivals).position.pixels,
        arrivalsOffset,
      );
      expect(loads, 1);
      expect(tester.takeException(), isNull);
    });
  }
}
