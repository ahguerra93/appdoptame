import 'package:appdoptame/app_theme.dart';
import 'package:appdoptame/common/widgets/app_tab_bar.dart';
import 'package:appdoptame/common/widgets/blue_section_header.dart';
import 'package:appdoptame/config/routing/router.dart';
import 'package:appdoptame/features/shelters/presentation/shelter_management_screens.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

void main() {
  setUpAll(() async {
    await (FontLoader(
      'Outfit',
    )..addFont(rootBundle.load('assets/fonts/Outfit-Black.ttf'))).load();
    await (FontLoader(
      'Nunito',
    )..addFont(rootBundle.load('assets/fonts/Nunito-Regular.ttf'))).load();
  });

  testWidgets('Requests update the shelter inventory and active adoptions', (
    tester,
  ) async {
    final router = await _open(tester, AppRoutes.shelterRequests);
    expect(find.text('Solicitante: Lucía Méndez'), findsOneWidget);
    expect(find.text('Aprobar'), findsNothing);
    expect(find.text('Rechazar'), findsNothing);
    await _tap(tester, find.text('En proceso'));
    expect(_requestFor('Yali'), findsOneWidget);
    expect(_requestFor('Coco'), findsNothing);
    await _tap(tester, find.text('Todos'));

    await _tap(tester, _requestFor('Yali'));
    expect(find.text('Lucía Méndez'), findsOneWidget);
    expect(find.text('+591 000 00001'), findsOneWidget);
    expect(find.text('La Paz'), findsOneWidget);
    expect(find.text('Pendiente'), findsOneWidget);
    expect(find.text('Finalizar adopción'), findsNothing);
    await _tap(tester, find.byType(BackButton));
    expect(_requestFor('Yali'), findsOneWidget);
    await _takeAction(tester, 'Yali', 'Aprobar');
    await _takeAction(tester, 'Croqueta', 'Rechazar');
    await _takeAction(tester, 'Luna', 'Rechazar');
    expect(find.text('No hay solicitudes pendientes.'), findsOneWidget);

    await _tap(tester, find.bySemanticsLabel('Perros'));
    expect(
      router.routeInformationProvider.value.uri.path,
      AppRoutes.shelterDogs,
    );
    for (final name in ['Yali', 'Croqueta', 'Luna', 'Coco']) {
      expect(find.text(name), findsOneWidget);
    }
    expect(_requestFor('Coco'), findsNothing);
    await _tap(tester, find.text('En proceso'));
    expect(find.text('Solicitante: Lucía Méndez'), findsOneWidget);
    expect(find.text('Solicitante: Martín Vargas'), findsOneWidget);
    expect(find.text('Croqueta'), findsNothing);

    await _takeAction(tester, 'Yali', 'Finalizar adopción');
    await _tap(tester, _requestFor('Coco'));
    expect(find.text('Martín Vargas'), findsOneWidget);
    expect(find.text('+591 000 00004'), findsOneWidget);
    expect(find.text('Aprobar'), findsNothing);
    expect(find.text('Rechazar'), findsNothing);
    await _tap(tester, find.text('Finalizar adopción'));
    expect(find.text('No hay adopciones en proceso.'), findsOneWidget);
    await _tap(tester, find.text('Todos'));
    expect(find.text('Yali'), findsNothing);
    expect(find.text('Coco'), findsNothing);
    expect(find.text('Croqueta'), findsOneWidget);
    expect(find.text('Luna'), findsOneWidget);
  });

  testWidgets(
    'Inventory can be emptied and logout resets the shelter session',
    (tester) async {
      final router = await _open(tester, AppRoutes.shelterRequests);
      for (final name in ['Yali', 'Croqueta', 'Luna']) {
        await _takeAction(tester, name, 'Aprobar');
      }
      await _tap(tester, find.bySemanticsLabel('Perros'));
      await _tap(tester, find.text('En proceso'));
      for (final name in ['Yali', 'Croqueta', 'Luna', 'Coco']) {
        await _takeAction(tester, name, 'Finalizar adopción');
      }
      await _tap(tester, find.text('Todos'));
      expect(find.text('No hay perros en el refugio.'), findsOneWidget);

      await _tap(tester, find.byTooltip('Perfil'));
      await _tap(tester, find.text('Cerrar sesión'));
      expect(router.routeInformationProvider.value.uri.path, AppRoutes.login);
      expect(router.canPop(), isFalse);

      router.go(AppRoutes.shelterDogs);
      await tester.pumpAndSettle();
      expect(find.text('Yali'), findsOneWidget);
      expect(find.text('Coco'), findsOneWidget);
      await _tap(tester, find.text('En proceso'));
      expect(find.text('Coco'), findsOneWidget);
      expect(find.text('Yali'), findsNothing);
      await _tap(tester, find.bySemanticsLabel('Solicitudes'));
      expect(find.text('Solicitante: Lucía Méndez'), findsOneWidget);
    },
  );

  testWidgets('Shelter and adopter views retain state across switches', (
    tester,
  ) async {
    final router = await _open(
      tester,
      AppRoutes.shelterDogs,
      size: const Size(390, 540),
    );
    final inventory = find.byKey(const PageStorageKey('shelterInventory'));
    final scrollable = find.descendant(
      of: inventory,
      matching: find.byType(Scrollable),
    );
    await tester.drag(inventory, const Offset(0, -150));
    await tester.pumpAndSettle();
    final scrollState = tester.state<ScrollableState>(scrollable);
    final offset = scrollState.position.pixels;
    expect(offset, greaterThan(0));

    await _tap(tester, find.bySemanticsLabel('Solicitudes'));
    await _takeAction(tester, 'Yali', 'Aprobar');
    await _tap(tester, find.bySemanticsLabel('Perros'));
    expect(tester.state<ScrollableState>(scrollable), same(scrollState));
    expect(scrollState.position.pixels, offset);
    await _tap(tester, find.text('En proceso'));

    await _tap(tester, find.byTooltip('Perfil'));
    await _tap(tester, find.text('Cambiar a la vista de adopción'));
    await _tap(tester, find.bySemanticsLabel('Favoritos'));
    await _tap(tester, find.byTooltip('Quitar a Yali de favoritos'));
    await _tap(tester, find.bySemanticsLabel('Inicio'));
    await _tap(tester, find.bySemanticsLabel('Perfil'));
    await _tap(tester, find.text('Cambiar a la vista de refugio'));
    expect(
      router.routeInformationProvider.value.uri.path,
      AppRoutes.shelterRequests,
    );
    expect(find.text('Yali'), findsNothing);
    await _tap(tester, find.bySemanticsLabel('Perros'));
    expect(_requestFor('Yali'), findsOneWidget);
    await _tap(tester, find.text('Todos'));
    expect(tester.state<ScrollableState>(scrollable).position.pixels, offset);

    await _tap(tester, find.byTooltip('Perfil'));
    await _tap(tester, find.text('Cambiar a la vista de adopción'));
    await _tap(tester, find.bySemanticsLabel('Favoritos'));
    expect(find.text('Yali'), findsNothing);
    expect(find.text('Croqueta'), findsOneWidget);
  });

  testWidgets('Back from a request preserves the list scroll position', (
    tester,
  ) async {
    await _open(tester, AppRoutes.shelterRequests, size: const Size(390, 410));
    final list = find.byType(Scrollable);
    await tester.scrollUntilVisible(_requestFor('Luna'), 80, scrollable: list);
    await _expectReachable(tester, _requestFor('Luna'));
    final position = tester.state<ScrollableState>(list).position;
    final offset = position.pixels;
    expect(offset, greaterThan(0));

    await tester.tap(_requestFor('Luna'));
    await tester.pumpAndSettle();
    expect(find.text('Ana Flores'), findsOneWidget);
    await _tap(tester, find.byType(BackButton));
    expect(tester.state<ScrollableState>(list).position.pixels, offset);
    expect(_requestFor('Luna').hitTestable(), findsOneWidget);
  });

  testWidgets('An unavailable detail link returns to its shelter list', (
    tester,
  ) async {
    await _open(tester, '${AppRoutes.shelterDogs}/unknown');
    expect(find.text('Esta solicitud ya no está disponible.'), findsOneWidget);
    expect(find.text('Finalizar adopción'), findsNothing);
    await _tap(tester, find.byType(BackButton));
    expect(_requestFor('Coco'), findsOneWidget);
  });

  testWidgets('Adding a dog returns to the selected shelter list', (
    tester,
  ) async {
    await _open(tester, AppRoutes.shelterDogs, size: const Size(390, 540));
    final inventory = find.byKey(const PageStorageKey('shelterInventory'));
    final scrollable = find.descendant(
      of: inventory,
      matching: find.byType(Scrollable),
    );
    await tester.drag(inventory, const Offset(0, -150));
    await tester.pumpAndSettle();
    final offset = tester.state<ScrollableState>(scrollable).position.pixels;
    expect(offset, greaterThan(0));

    final addDog = find.byTooltip('Agregar perro');
    final name = find.widgetWithText(TextFormField, 'Nombre');
    final description = find.widgetWithText(TextFormField, 'Descripción');
    final age = find.widgetWithText(DropdownButtonFormField<String>, 'Edad');
    await _tap(tester, addDog);
    expect(find.byType(AppTabBar), findsNothing);
    await tester.enterText(name, 'Milo');
    await _tap(tester, age);
    await _tap(tester, find.text('Joven').hitTestable().last);
    expect(find.text('Joven').hitTestable(), findsOneWidget);
    await _expectReachable(tester, description);
    await tester.enterText(description, 'Le gusta jugar.');
    await _tap(tester, find.text('Guardar'));
    expect(tester.state<ScrollableState>(scrollable).position.pixels, offset);
    expect(find.text('Milo'), findsNothing);

    await _tap(tester, find.text('En proceso'));
    await _tap(tester, addDog);
    expect(find.text('Milo'), findsNothing);
    expect(find.text('Joven').hitTestable(), findsNothing);
    expect(find.text('Le gusta jugar.'), findsNothing);
    await tester.enterText(name, 'Toby');
    await _tap(tester, find.byType(BackButton));
    expect(_requestFor('Coco'), findsOneWidget);
    expect(inventory, findsNothing);

    await _tap(tester, addDog);
    expect(find.text('Toby'), findsNothing);
    await _tap(tester, find.text('Guardar'));
    expect(_requestFor('Coco'), findsOneWidget);
  });

  testWidgets('The add-dog link opens above the shelter inventory', (
    tester,
  ) async {
    final router = await _open(
      tester,
      '${AppRoutes.shelterDogs}/${AppRoutes.shelterAddDog}',
    );
    expect(find.text('Agregar perro'), findsOneWidget);
    expect(find.byType(AppTabBar), findsNothing);
    await _tap(tester, find.byType(BackButton));
    expect(
      router.routeInformationProvider.value.uri.path,
      AppRoutes.shelterDogs,
    );
    expect(find.text('Perros del refugio'), findsOneWidget);
    expect(find.text('Yali'), findsOneWidget);
  });

  for (final mode in [ThemeMode.light, ThemeMode.dark]) {
    testWidgets('The add-dog form fits enlarged text in ${mode.name}', (
      tester,
    ) async {
      await _open(
        tester,
        AppRoutes.shelterDogs,
        size: const Size(320, 640),
        themeMode: mode,
        textScale: 2,
      );
      final addDog = find.byTooltip('Agregar perro');
      final profile = find.byTooltip('Perfil');
      final heading = find.text('Perros del refugio');
      expect(
        tester.getBottomLeft(addDog).dy,
        lessThanOrEqualTo(tester.getTopLeft(heading).dy),
      );
      expect(tester.getTopLeft(addDog).dy, tester.getTopLeft(profile).dy);

      await _tap(tester, addDog);
      for (final label in ['Nombre', 'Descripción']) {
        await _expectReachable(
          tester,
          find.widgetWithText(TextFormField, label),
        );
      }
      for (final label in ['Edad', 'Sexo', 'Tamaño']) {
        await _expectReachable(
          tester,
          find.widgetWithText(DropdownButtonFormField<String>, label),
        );
      }
      final upload = find.widgetWithText(OutlinedButton, 'Subir foto');
      await _expectReachable(tester, upload);
      expect(tester.widget<OutlinedButton>(upload).onPressed, isNull);
      await _tap(tester, find.text('Guardar'));
      expect(tester.takeException(), isNull);
    });

    testWidgets('Shelter screens fit enlarged text in ${mode.name}', (
      tester,
    ) async {
      await _open(
        tester,
        AppRoutes.shelterRequests,
        size: const Size(320, 640),
        themeMode: mode,
        textScale: 2,
      );

      expect(
        find.text('Solicitudes de adopción').hitTestable(),
        findsOneWidget,
      );
      expect(find.byType(BlueSectionHeader), findsOneWidget);
      expect(find.byType(AppTabBar), findsOneWidget);
      await _tap(tester, find.byTooltip('Perfil'));
      expect(find.text('Cerrar sesión'), findsOneWidget);
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      await _tap(tester, _requestFor('Yali'));
      await _expectReachable(tester, find.text('Aprobar'));
      await _expectReachable(tester, find.text('Rechazar'));
      await _tap(tester, find.byType(BackButton));
      await _tap(tester, find.bySemanticsLabel('Perros'));
      expect(find.byType(ShelterDogsScreen), findsOneWidget);
      final title = tester.widget<Text>(find.text('Perros del refugio'));
      expect(title.style?.fontFamily, 'Outfit');
      expect(title.style?.fontSize, 36);
      expect(title.style?.height, 1.13);
      await _tap(tester, find.byTooltip('Perfil'));
      expect(find.text('Cerrar sesión'), findsOneWidget);
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      final yali = find.byKey(const ValueKey('Yali'));
      final croqueta = find.byKey(const ValueKey('Croqueta'));
      expect(tester.getTopLeft(yali).dx, tester.getTopLeft(croqueta).dx);
      expect(
        tester.getTopLeft(yali).dy,
        lessThan(tester.getTopLeft(croqueta).dy),
      );
      await _tap(tester, find.text('En proceso'));
      await _tap(tester, _requestFor('Coco'));
      await _expectReachable(tester, find.text('Finalizar adopción'));
      await _tap(tester, find.byType(BackButton));
      expect(_requestFor('Coco'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }
}

Future<GoRouter> _open(
  WidgetTester tester,
  String location, {
  Size size = const Size(390, 740),
  ThemeMode themeMode = ThemeMode.light,
  double textScale = 1,
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  tester.view.padding = const FakeViewPadding(top: 24, bottom: 20);
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
  addTearDown(tester.view.resetPadding);

  final router = AppRouter.createRouter(initialLocation: location);
  addTearDown(router.dispose);
  await tester.pumpWidget(
    MaterialApp.router(
      routerConfig: router,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: themeMode,
      builder: (context, child) => MediaQuery.withClampedTextScaling(
        minScaleFactor: textScale,
        maxScaleFactor: textScale,
        child: child!,
      ),
    ),
  );
  await tester.pumpAndSettle();
  return router;
}

Finder _requestFor(String dogName) => find.descendant(
  of: find.bySemanticsLabel('Ver solicitud de $dogName'),
  matching: find.byType(ListTile),
);

Future<void> _takeAction(
  WidgetTester tester,
  String dogName,
  String action,
) async {
  await _tap(tester, _requestFor(dogName));
  await _tap(tester, find.text(action));
}

Future<void> _tap(WidgetTester tester, Finder finder) async {
  await _expectReachable(tester, finder);
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

Future<void> _expectReachable(WidgetTester tester, Finder finder) async {
  await Scrollable.ensureVisible(tester.element(finder), alignment: 0.5);
  await tester.pumpAndSettle();
  expect(finder.hitTestable(), findsOneWidget);
}
