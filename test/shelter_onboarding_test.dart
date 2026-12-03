import 'package:appdoptame/app_theme.dart';
import 'package:appdoptame/config/routing/router.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('Inicio opens the four-step shelter onboarding preview', (
    tester,
  ) async {
    final router = AppRouter.createRouter(initialLocation: AppRoutes.home);
    addTearDown(router.dispose);
    await tester.pumpWidget(
      MaterialApp.router(routerConfig: router, theme: AppTheme.light),
    );
    await tester.pumpAndSettle();

    final shelterTile = find.byKey(const Key('homeShelterTile'));
    final shelterAction = find.descendant(
      of: shelterTile,
      matching: find.text('Ver Más'),
    );
    await tester.ensureVisible(shelterAction);
    await tester.tap(shelterAction);
    await tester.pumpAndSettle();
    expect(find.text('Registra tu refugio'), findsOneWidget);
    expect(find.bySemanticsLabel('Adopta'), findsNothing);

    final steps = [
      'Completa tu perfil',
      'Completa los datos del refugio',
      'Verifica tu identidad',
      'Espera la aprobación',
    ];
    var previousTop = double.negativeInfinity;
    for (final step in steps) {
      final label = find.text(step);
      expect(label, findsOneWidget);
      final top = tester.getTopLeft(label).dy;
      expect(top, greaterThan(previousTop));
      previousTop = top;
    }

    await tapAction(tester, 'Comenzar');
    expect(find.text('Completa tus datos'), findsOneWidget);
    expect(find.text('Primer apellido'), findsOneWidget);
    expect(find.textContaining('visite mi domicilio'), findsNothing);
    expect(find.byType(EditableText), findsNothing);

    await tapAction(tester, 'Guardar');
    expect(find.text('Datos del refugio'), findsOneWidget);
    for (final label in [
      'Nombre del refugio',
      'Correo de contacto',
      'Teléfono',
      'Dirección',
      'Código postal',
      'Ciudad',
    ]) {
      expect(find.text(label), findsOneWidget);
    }
    expect(find.byType(EditableText), findsNothing);

    await tapAction(tester, 'Continuar');
    expect(find.text('Sube tus documentos'), findsOneWidget);
    expect(find.text('Subir archivo'), findsNWidgets(3));
    expect(find.text('Foto con ID'), findsOneWidget);
    expect(find.text('Identificación oficial'), findsOneWidget);
    expect(find.text('Comprobante de domicilio'), findsOneWidget);

    await tapAction(tester, 'Continuar');
    expect(find.text('En espera de aprobación'), findsOneWidget);
    expect(find.textContaining('Vista previa'), findsOneWidget);
    await tester.tap(find.byTooltip('Volver'));
    await tester.pumpAndSettle();
    expect(find.text('Sube tus documentos'), findsOneWidget);
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.text('Datos del refugio'), findsOneWidget);
    await tester.tap(find.byTooltip('Volver'));
    await tester.pumpAndSettle();
    expect(find.text('Completa tus datos'), findsOneWidget);
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.text('Registra tu refugio'), findsOneWidget);
    await tester.tap(find.byTooltip('Volver'));
    await tester.pumpAndSettle();
    expect(shelterTile, findsOneWidget);
  });

  for (final mode in [ThemeMode.light, ThemeMode.dark]) {
    testWidgets('Shelter routes support enlarged text in ${mode.name}', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(320, 640);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final router = AppRouter.createRouter(
        initialLocation:
            '/inicio/refugio/completar-perfil/datos-del-refugio/'
            'verificar-identidad/aprobacion',
      );
      addTearDown(router.dispose);
      await tester.pumpWidget(
        MaterialApp.router(
          routerConfig: router,
          theme: AppTheme.light,
          darkTheme: AppTheme.dark,
          themeMode: mode,
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(context)
                .copyWith(textScaler: const TextScaler.linear(1.6)),
            child: child!,
          ),
        ),
      );
      await tester.pumpAndSettle();

      for (final screen in <(String, String)>[
        ('En espera de aprobación', 'Volver a inicio'),
        ('Sube tus documentos', 'Continuar'),
        ('Datos del refugio', 'Continuar'),
        ('Completa tus datos', 'Guardar'),
        ('Registra tu refugio', 'Comenzar'),
      ]) {
        final (title, action) = screen;
        expect(find.text(title), findsOneWidget);
        final button = find.widgetWithText(FilledButton, action);
        await tester.ensureVisible(button);
        await tester.pumpAndSettle();
        expect(button.hitTestable(), findsOneWidget);
        expect(tester.takeException(), isNull);
        if (action != 'Comenzar') {
          await tester.tap(find.byTooltip('Volver'));
          await tester.pumpAndSettle();
        }
      }

      await tapAction(tester, 'Comenzar');
      await tapAction(tester, 'Guardar');
      await tapAction(tester, 'Continuar');
      await tapAction(tester, 'Continuar');
      await tapAction(tester, 'Volver a inicio');
      expect(router.routeInformationProvider.value.uri.path, AppRoutes.home);
      expect(find.byKey(const Key('homeShelterTile')), findsOneWidget);
    });
  }
}

Future<void> tapAction(WidgetTester tester, String label) async {
  final button = find.widgetWithText(FilledButton, label);
  await tester.ensureVisible(button);
  await tester.pumpAndSettle();
  await tester.tap(button);
  await tester.pumpAndSettle();
}
