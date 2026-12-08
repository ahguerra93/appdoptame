import 'package:appdoptame/app_theme.dart';
import 'package:appdoptame/common/widgets/app_tab_bar.dart';
import 'package:appdoptame/common/widgets/blue_section_header.dart';
import 'package:appdoptame/config/routing/router.dart';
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

  for (final entry in [AppRoutes.home, AppRoutes.shelterRequests]) {
    testWidgets('Admin is reachable from the profile at $entry', (
      tester,
    ) async {
      final router = await _open(tester, entry);
      await _tap(tester, find.byTooltip('Perfil'));
      await _tap(tester, find.text('Cambiar a la vista de administración'));
      expect(
        router.routeInformationProvider.value.uri.path,
        AppRoutes.adminShelters,
      );
      expect(find.byType(BlueSectionHeader), findsOneWidget);
      expect(find.byType(AppTabBar), findsOneWidget);
      expect(find.text('Refugio Huellas'), findsOneWidget);

      await _tap(tester, find.byTooltip('Perfil'));
      await _tap(tester, find.text('Cambiar a la vista de adopción'));
      expect(router.routeInformationProvider.value.uri.path, AppRoutes.home);
    });
  }

  testWidgets(
    'Request periods show the same list and are selected independently',
    (tester) async {
      final router = await _open(tester, AppRoutes.adminShelters);
      final current = find.text('Solicitudes actuales');
      final past = find.text('Solicitudes pasadas');
      final shelters = _requestTitles(tester);
      expect(shelters, ['Refugio Huellas', 'Casa Patitas', 'Casa Animal']);
      expect(_selectedPeriod(tester), 'current');
      await _tap(tester, past);
      expect(_selectedPeriod(tester), 'past');
      expect(_requestTitles(tester), shelters);

      await _tap(tester, find.bySemanticsLabel('Adopciones'));
      expect(
        router.routeInformationProvider.value.uri.path,
        AppRoutes.adminAdoptions,
      );
      expect(_selectedPeriod(tester), 'current');
      final adoptions = _requestTitles(tester);
      expect(adoptions, ['Yali', 'Croqueta', 'Luna']);
      await _tap(tester, past);
      expect(_requestTitles(tester), adoptions);
      await _tap(tester, current);

      await _tap(tester, find.bySemanticsLabel('Refugios'));
      expect(_selectedPeriod(tester), 'past');
      await _tap(tester, find.bySemanticsLabel('Adopciones'));
      expect(_selectedPeriod(tester), 'current');
    },
  );

  testWidgets('Approval returns to the selected list and keeps the request', (
    tester,
  ) async {
    final router = await _open(tester, AppRoutes.adminAdoptions);
    await _tap(tester, find.text('Solicitudes pasadas'));
    await _tap(tester, find.text('Yali'));
    expect(find.text('Lucía Méndez'), findsOneWidget);
    expect(find.text('Mascota: Yali'), findsOneWidget);
    final images = tester.widgetList<Image>(find.byType(Image));
    expect(images.map((image) => image.semanticLabel), [
      'Imagen de muestra: Foto con ID',
      'Imagen de muestra: Identificación oficial',
      'Imagen de muestra: Comprobante de domicilio',
    ]);
    await tester.runAsync(() async {
      for (final image in images) {
        final asset = image.image as AssetImage;
        expect(
          (await rootBundle.load(asset.assetName)).lengthInBytes,
          greaterThan(0),
        );
      }
    });
    await _tap(tester, find.text('Aprobar'));
    expect(
      router.routeInformationProvider.value.uri.path,
      AppRoutes.adminAdoptions,
    );
    expect(find.text('Aprobación de demostración'), findsOneWidget);
    expect(_selectedPeriod(tester), 'past');
    expect(find.text('Yali'), findsOneWidget);
    await _tap(tester, find.text('Solicitudes actuales'));
    expect(find.text('Yali'), findsOneWidget);
  });

  testWidgets('Unknown request links can return to their list', (tester) async {
    await _open(tester, '${AppRoutes.adminShelters}/unknown');
    expect(find.text('Esta solicitud ya no está disponible.'), findsOneWidget);
    expect(find.text('Aprobar'), findsNothing);
    await _tap(tester, find.byType(BackButton));
    expect(find.text('Refugio Huellas'), findsOneWidget);
  });

  for (final mode in [ThemeMode.light, ThemeMode.dark]) {
    testWidgets('Request controls fit enlarged text in ${mode.name}', (
      tester,
    ) async {
      await _open(
        tester,
        AppRoutes.adminShelters,
        size: const Size(320, 530),
        themeMode: mode,
        textScale: 2,
      );
      await _tap(tester, find.byTooltip('Perfil'));
      expect(find.text('Cambiar a la vista de adopción'), findsOneWidget);
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      await _tap(tester, find.bySemanticsLabel('Adopciones'));
      await _tap(tester, find.bySemanticsLabel('Refugios'));
      await _tap(tester, find.text('Solicitudes pasadas'));

      final scrollable = find.byType(Scrollable);
      final request = find.text('Casa Animal');
      await Scrollable.ensureVisible(tester.element(request), alignment: 0.5);
      await tester.pumpAndSettle();
      final scrollPosition = tester.state<ScrollableState>(scrollable).position;
      final offset = scrollPosition.pixels;
      expect(offset, greaterThan(0));
      expect(request.hitTestable(), findsOneWidget);
      await tester.tap(request);
      await tester.pumpAndSettle();
      expect(find.text('Sofía Vera'), findsOneWidget);
      expect(find.text('Refugio: Casa Animal'), findsOneWidget);
      await Scrollable.ensureVisible(tester.element(find.text('Aprobar')));
      await tester.pumpAndSettle();
      expect(find.text('Aprobar').hitTestable(), findsOneWidget);
      await _tap(tester, find.byType(BackButton));
      expect(tester.state<ScrollableState>(scrollable).position.pixels, offset);
      expect(_selectedPeriod(tester), 'past');
      expect(request.hitTestable(), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }
}

List<String> _requestTitles(WidgetTester tester) => tester
    .widgetList<ListTile>(find.byType(ListTile))
    .map((tile) => (tile.title! as Text).data!)
    .toList();

String _selectedPeriod(WidgetTester tester) {
  final selector = find.byWidgetPredicate(
    (widget) => widget is SegmentedButton,
  );
  return (tester.widget<SegmentedButton>(selector).selected.single as Enum)
      .name;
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

Future<void> _tap(WidgetTester tester, Finder finder) async {
  await Scrollable.ensureVisible(tester.element(finder));
  await tester.pumpAndSettle();
  expect(finder.hitTestable(), findsOneWidget);
  await tester.tap(finder);
  await tester.pumpAndSettle();
}
