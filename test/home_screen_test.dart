import 'dart:async';

import 'package:appdoptame/config/routing/router.dart';
import 'package:appdoptame/features/auth/domain/auth_account.dart';
import 'package:appdoptame/features/pets/presentation/preview_card.dart';
import 'package:appdoptame/features/shelters/domain/shelter_directory_entry.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/fake_auth.dart';

const _shelters = [
  ShelterDirectoryEntry(id: '1', name: 'Refugio Andino', city: 'La Paz'),
  ShelterDirectoryEntry(id: '2', name: 'Refugio del Valle', city: 'Cochabamba'),
  ShelterDirectoryEntry(id: '3', name: 'Refugio Norte', city: 'El Alto'),
];

void main() {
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
