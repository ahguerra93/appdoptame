import 'package:appdoptame/app_theme.dart';
import 'package:appdoptame/config/routing/router.dart';
import 'package:appdoptame/features/pets/presentation/preview_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('Perfil switches views and can return to login', (tester) async {
    final router = AppRouter.createRouter(initialLocation: AppRoutes.home);
    addTearDown(router.dispose);
    await tester.pumpWidget(
      MaterialApp.router(routerConfig: router, theme: AppTheme.light),
    );
    await tester.pumpAndSettle();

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

      final router = AppRouter.createRouter(initialLocation: AppRoutes.home);
      addTearDown(router.dispose);
      await tester.pumpWidget(
        MaterialApp.router(
          routerConfig: router,
          theme: AppTheme.light,
          darkTheme: AppTheme.dark,
          themeMode: themeMode,
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(context)
                .copyWith(textScaler: const TextScaler.linear(1.6)),
            child: child!,
          ),
        ),
      );
      await tester.pumpAndSettle();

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
      expect(find.text('Quiero adoptar'), findsNothing);
      expect(find.byType(PageView), findsNothing);
      expect(find.text('Cuidado'), findsOneWidget);
      expect(find.text('Salud'), findsOneWidget);
      expect(find.text('Alimentación'), findsOneWidget);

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
        of: find.text('Patitas Unidas'),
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
      expect(tester.takeException(), isNull);
    });
  }
}
