import 'package:appdoptame/app_theme.dart';
import 'package:appdoptame/config/routing/router.dart';
import 'package:appdoptame/features/pets/domain/pet_attributes.dart';
import 'package:appdoptame/features/pets/domain/pet_catalog.dart';
import 'package:appdoptame/features/pets/domain/pet_catalog_filters.dart';
import 'package:appdoptame/features/pets/presentation/pet_filters_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/fake_auth.dart';
import 'support/fake_pet_catalog.dart';

void main() {
  testWidgets('applying filters reloads pets and remembers choices', (
    tester,
  ) async {
    final catalog = FakePetCatalogRepository(
      onLoad: (_, filters) async => PetCatalogPage(
        pets: filters == const PetFilterSelection()
            ? [catalogBimba]
            : [fakeCatalogPets[1]],
        hasMore: false,
      ),
    );
    await _pumpDashboard(tester, size: const Size(390, 740), catalog: catalog);
    expect(find.text('Bimba'), findsOneWidget);

    final filters = find.byTooltip('Filtros');
    final back = find.byTooltip('Volver');
    final apply = find.widgetWithText(FilledButton, 'Explorar huellitas');

    await tester.tap(filters);
    await tester.pumpAndSettle();
    final screen = find.byType(PetFiltersScreen);
    final form = find.descendant(of: screen, matching: find.byType(Scrollable));
    expect(screen, findsOneWidget);
    expect(find.bySemanticsLabel('Adopta'), findsNothing);
    expect(find.textContaining('¿Team perro o team gato?'), findsNothing);
    expect(find.text('Gato'), findsNothing);
    expect(find.text('Perro'), findsNothing);
    expect(
      tester
          .widget<SegmentedButton<PetHousing>>(
            find.byType(SegmentedButton<PetHousing>),
          )
          .selected,
      {PetHousing.both},
    );
    expect(_sexSelection(tester), {PetSex.both});

    await tester.tap(find.text('Hembra'));
    await tester.pumpAndSettle();
    expect(_sexSelection(tester), {PetSex.female});

    final puppy = find.widgetWithText(FilterChip, 'Cachorro');
    final senior = find.widgetWithText(FilterChip, 'Senior');
    await tester.scrollUntilVisible(puppy, 160, scrollable: form);
    expect(tester.widget<FilterChip>(puppy).selected, isFalse);
    await tester.tap(puppy);
    await _reveal(tester, senior);
    await tester.tap(senior);
    await tester.pumpAndSettle();
    expect(tester.widget<FilterChip>(puppy).selected, isTrue);
    expect(tester.widget<FilterChip>(senior).selected, isTrue);
    await _reveal(tester, puppy);
    await tester.tap(puppy);
    await tester.pumpAndSettle();
    expect(tester.widget<FilterChip>(puppy).selected, isFalse);

    final high = find.widgetWithText(FilterChip, 'Alta');
    final medium = find.widgetWithText(FilterChip, 'Media');
    await tester.scrollUntilVisible(high, 200, scrollable: form);
    expect(tester.widget<FilterChip>(high).selected, isFalse);
    await tester.tap(high);
    await _reveal(tester, medium);
    await tester.tap(medium);
    await tester.pumpAndSettle();
    expect(tester.widget<FilterChip>(high).selected, isFalse);
    expect(tester.widget<FilterChip>(medium).selected, isTrue);
    await tester.tap(medium);
    await tester.pumpAndSettle();
    expect(tester.widget<FilterChip>(medium).selected, isFalse);

    final additionalData = find.text('Datos adicionales');
    final otherPets = find.widgetWithText(
      FilterChip,
      'Sociable con otras mascotas',
    );
    final people = find.widgetWithText(FilterChip, 'Sociable con personas');
    await tester.scrollUntilVisible(additionalData, 100, scrollable: form);
    await _reveal(tester, additionalData);
    expect(
      tester.getTopLeft(additionalData).dy,
      greaterThan(tester.getBottomLeft(high).dy),
    );
    await _reveal(tester, otherPets);
    await tester.tap(otherPets);
    await tester.pumpAndSettle();
    expect(tester.widget<FilterChip>(otherPets).selected, isTrue);
    expect(people, findsNothing);
    expect(find.text('Personalidad:'), findsNothing);

    await _reveal(tester, apply);
    await tester.tap(apply);
    await tester.pumpAndSettle();
    expect(find.text('Yali'), findsOneWidget);

    expect(catalog.pages.map((request) => request.page), [0, 0]);
    expect(
      catalog.pages.last.filters,
      const PetFilterSelection(
        sex: PetSex.female,
        ages: {PetAge.senior},
        goodWithOtherPets: true,
      ),
    );

    await tester.tap(filters);
    await tester.pumpAndSettle();
    expect(_sexSelection(tester), {PetSex.female});
    await tester.scrollUntilVisible(senior, 160, scrollable: form);
    expect(tester.widget<FilterChip>(senior).selected, isTrue);
    await tester.tap(senior);
    await tester.scrollUntilVisible(otherPets, 160, scrollable: form);
    expect(tester.widget<FilterChip>(otherPets).selected, isTrue);
    await _reveal(tester, otherPets);
    await tester.tap(otherPets);
    expect(back.hitTestable(), findsOneWidget);
    await tester.tap(back);
    await tester.pumpAndSettle();

    await tester.tap(filters);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Macho'));
    await tester.pumpAndSettle();
    expect(_sexSelection(tester), {PetSex.male});
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.text('Yali'), findsOneWidget);

    await tester.tap(filters);
    await tester.pumpAndSettle();
    expect(_sexSelection(tester), {PetSex.female});
    await tester.scrollUntilVisible(senior, 160, scrollable: form);
    expect(tester.widget<FilterChip>(senior).selected, isTrue);
    await tester.scrollUntilVisible(otherPets, 160, scrollable: form);
    expect(tester.widget<FilterChip>(otherPets).selected, isTrue);
    expect(catalog.pages, hasLength(2));
    expect(tester.takeException(), isNull);
  });

  for (final theme in [AppTheme.light, AppTheme.dark]) {
    testWidgets('filters fit enlarged text in ${theme.brightness.name} mode', (
      tester,
    ) async {
      await _pumpDashboard(
        tester,
        size: const Size(320, 640),
        theme: theme,
        textScale: 2,
        initialLocation: '${AppRoutes.pets}/${AppRoutes.petFilters}',
      );
      final back = find.byTooltip('Volver');
      final apply = find.widgetWithText(FilledButton, 'Explorar huellitas');
      final form = find.descendant(
        of: find.byType(PetFiltersScreen),
        matching: find.byType(Scrollable),
      );

      for (final label in [
        'Casa y departamento',
        'Ambos',
        'Vacunas al día',
        'Datos adicionales',
        'Sociable con otras mascotas',
        'Explorar huellitas',
      ]) {
        final option = find.text(label);
        await tester.scrollUntilVisible(option, 160, scrollable: form);
        await _reveal(tester, option);
        expect(option.hitTestable(), findsOneWidget);
      }
      expect(back.hitTestable(), findsOneWidget);
      expect(tester.getTopLeft(back).dy, greaterThanOrEqualTo(24));
      expect(apply.hitTestable(), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }
}

Future<void> _reveal(WidgetTester tester, Finder option) async {
  await Scrollable.ensureVisible(tester.element(option), alignment: 0.35);
  await tester.pumpAndSettle();
}

Set<PetSex> _sexSelection(WidgetTester tester) => tester
    .widget<SegmentedButton<PetSex>>(find.byType(SegmentedButton<PetSex>))
    .selected;

Future<void> _pumpDashboard(
  WidgetTester tester, {
  required Size size,
  ThemeData? theme,
  FakePetCatalogRepository? catalog,
  double textScale = 1,
  String initialLocation = AppRoutes.pets,
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  tester.view.padding = const FakeViewPadding(top: 24, bottom: 20);
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
  addTearDown(tester.view.resetPadding);

  await pumpSignedInApp(
    tester,
    initialLocation: initialLocation,
    catalogRepository: catalog,
    theme: theme ?? AppTheme.light,
    builder: (context, child) => MediaQuery.withClampedTextScaling(
      minScaleFactor: textScale,
      maxScaleFactor: textScale,
      child: child!,
    ),
  );
}
