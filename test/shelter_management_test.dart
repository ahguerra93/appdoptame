import 'dart:async';

import 'package:appdoptame/common/domain/adoption_status.dart';
import 'package:appdoptame/common/widgets/app_tab_bar.dart';
import 'package:appdoptame/common/widgets/blue_section_header.dart';
import 'package:appdoptame/config/routing/router.dart';
import 'package:appdoptame/features/auth/domain/auth_account.dart';
import 'package:appdoptame/features/pets/domain/pet_catalog.dart';
import 'package:appdoptame/features/pets/domain/pet_catalog_repository.dart';
import 'package:appdoptame/features/shelters/domain/shelter_adoption.dart';
import 'package:appdoptame/features/shelters/domain/shelter_adoption_repository.dart';
import 'package:appdoptame/features/shelters/domain/shelter_inventory.dart';
import 'package:appdoptame/features/shelters/presentation/shelter_dogs_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/fake_auth.dart';
import 'support/fake_pet_catalog.dart';
import 'support/fake_shelter_adoptions.dart';

import 'package:go_router/go_router.dart';

const _inventory = ShelterInventory(
  shelterName: 'Refugio de prueba',
  pets: [
    ShelterInventoryPet(
      id: 'Yali',
      name: 'Yali',
      ageGroup: ShelterPetAgeGroup.adult,
      status: ShelterPetListingStatus.listed,
    ),
    ShelterInventoryPet(
      id: 'Croqueta',
      name: 'Croqueta',
      ageGroup: ShelterPetAgeGroup.adult,
      status: ShelterPetListingStatus.draft,
    ),
    ShelterInventoryPet(
      id: 'Luna',
      name: 'Luna',
      ageGroup: ShelterPetAgeGroup.adult,
      status: ShelterPetListingStatus.listed,
    ),
    ShelterInventoryPet(
      id: 'Coco',
      name: 'Coco',
      ageGroup: ShelterPetAgeGroup.adult,
      status: ShelterPetListingStatus.listed,
    ),
  ],
);

final _adoptions = [
  const ShelterAdoption(
    id: 'Yali-request',
    petName: 'Yali',
    applicantName: 'Lucía Méndez',
    applicantPhone: '+591 000 00001',
    applicantCity: 'La Paz',
    status: AdoptionStatus.pending,
  ),
  const ShelterAdoption(
    id: 'Croqueta-request',
    petName: 'Croqueta',
    applicantName: 'Diego Ramos',
    status: AdoptionStatus.pending,
  ),
  const ShelterAdoption(
    id: 'Luna-request',
    petName: 'Luna',
    applicantName: 'Ana Flores',
    status: AdoptionStatus.pending,
  ),
  ShelterAdoption(
    id: 'Coco-request',
    petName: 'Coco',
    applicantName: 'Martín Vargas',
    applicantPhone: '+591 000 00004',
    status: AdoptionStatus.inProgress,
    reviewDueAt: DateTime(2026, 12, 27, 12),
  ),
];

void main() {
  setUpAll(() async {
    await (FontLoader(
      'Outfit',
    )..addFont(rootBundle.load('assets/fonts/Outfit-Black.ttf'))).load();
    await (FontLoader(
      'Nunito',
    )..addFont(rootBundle.load('assets/fonts/Nunito-Regular.ttf'))).load();
  });

  testWidgets(
    'Live requests show the correct queues and persist adoption decisions',
    (tester) async {
      final router = await _open(tester, AppRoutes.shelterRequests);
      expect(find.text('Solicitante: Lucía Méndez'), findsOneWidget);
      expect(find.bySemanticsLabel('Ver solicitud de Yali'), findsOneWidget);
      expect(find.text('Aprobar'), findsNothing);
      expect(find.text('Rechazar'), findsNothing);
      await _tap(tester, find.text('En proceso'));
      expect(_requestFor('Yali'), findsNothing);
      expect(_requestFor('Coco'), findsOneWidget);
      expect(find.text('Estado: En proceso'), findsOneWidget);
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
      for (final dog in ['Croqueta', 'Luna']) {
        await _takeAction(tester, dog, 'Rechazar');
        final dialog = find.byType(AlertDialog);
        await tester.enterText(
          find.descendant(of: dialog, matching: find.byType(TextField)),
          'Motivo de prueba',
        );
        await _tap(
          tester,
          find.descendant(of: dialog, matching: find.text('Rechazar')),
        );
      }
      expect(_requestFor('Yali'), findsOneWidget);
      expect(_requestFor('Croqueta'), findsNothing);
      expect(_requestFor('Luna'), findsNothing);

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
      expect(find.text('Fecha límite de revisión: 27/12/2026'), findsOneWidget);
      expect(find.text('Aprobar'), findsNothing);
      expect(find.text('Rechazar'), findsNothing);
      await _tap(tester, find.text('Finalizar adopción'));
      expect(find.text('No hay adopciones en proceso.'), findsOneWidget);
      await _tap(tester, find.text('Todos'));
      expect(find.text('Yali'), findsOneWidget);
      expect(find.text('Coco'), findsOneWidget);
      expect(find.text('Croqueta'), findsOneWidget);
      expect(find.text('Luna'), findsOneWidget);
    },
  );

  testWidgets('Shelter detail explains when applicant contact is available', (
    tester,
  ) async {
    final adoption = _adoptions.first.copyWith(
      status: AdoptionStatus.awaitingVerification,
      applicantPhone: null,
      applicantCity: null,
    );
    await _open(
      tester,
      '${AppRoutes.shelterRequests}/${adoption.id}',
      adoptions: FakeShelterAdoptionRepository(adoptions: [adoption]),
    );

    expect(find.text('Lucía Méndez'), findsOneWidget);
    expect(find.text('Verificación de identidad'), findsOneWidget);
    expect(
      find.text(
        'El número celular y la ciudad estarán disponibles al '
        'aprobar la verificación de identidad.',
      ),
      findsOneWidget,
    );
    expect(find.text('Sin información'), findsNothing);
  });

  testWidgets('Signing out and back in preserves stored decisions', (
    tester,
  ) async {
    final auth = FakeAuthRepository.signedIn();
    final router = await _open(tester, AppRoutes.shelterRequests, auth: auth);
    for (final name in ['Yali', 'Croqueta', 'Luna']) {
      await _takeAction(tester, name, 'Aprobar');
    }
    await _tap(tester, find.bySemanticsLabel('Perros'));
    await _tap(tester, find.text('En proceso'));
    for (final name in ['Yali', 'Croqueta', 'Luna', 'Coco']) {
      await _takeAction(tester, name, 'Finalizar adopción');
    }
    expect(find.text('No hay adopciones en proceso.'), findsOneWidget);

    await _tap(tester, find.byTooltip('Perfil'));
    await _tap(tester, find.text('Cerrar sesión'));
    expect(router.routeInformationProvider.value.uri.path, AppRoutes.login);
    expect(router.canPop(), isFalse);

    auth.setAccount(FakeAuthRepository.testAccount);
    await tester.pumpAndSettle();
    router.go(AppRoutes.shelterDogs);
    await tester.pumpAndSettle();
    expect(find.text('Yali'), findsOneWidget);
    expect(find.text('Coco'), findsOneWidget);
    await _tap(tester, find.text('En proceso'));
    expect(find.text('No hay adopciones en proceso.'), findsOneWidget);
    await _tap(tester, find.bySemanticsLabel('Solicitudes'));
    expect(find.text('No hay solicitudes activas.'), findsOneWidget);
    expect(find.text('Solicitante: Lucía Méndez'), findsNothing);
  });

  testWidgets('Shelter and adopter views retain state across switches', (
    tester,
  ) async {
    final removedFavorites = <String>{};
    final router = await _open(
      tester,
      AppRoutes.shelterDogs,
      size: const Size(390, 540),
      catalog: FakePetCatalogRepository(
        onLoadFavorites: (_, _) async => FavoritePetsPage(
          entries: [
            for (final pet in fakeCatalogPets.skip(1).take(2))
              if (!removedFavorites.contains(pet.id)) savedCatalogPet(pet),
          ],
          hasMore: false,
        ),
        onSetFavorite: (_, petId, _) async => removedFavorites.add(petId),
      ),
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
    expect(_requestFor('Yali'), findsOneWidget);
    expect(find.text('Estado: En proceso'), findsNWidgets(2));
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

  testWidgets('Reloads stale detail status and retries decision failures', (
    tester,
  ) async {
    final repository = FakeShelterAdoptionRepository(adoptions: _adoptions);
    repository.onDecision = (id, decision) async {
      repository.adoptions[id] = repository.adoptions[id]!.copyWith(
        status: AdoptionStatus.inProgress,
      );
      throw const ShelterAdoptionConflict();
    };
    await _open(
      tester,
      '${AppRoutes.shelterRequests}/Yali-request',
      adoptions: repository,
    );
    await _tap(tester, find.text('Aprobar'));
    expect(find.text('Aprobar'), findsNothing);
    expect(find.text('En proceso'), findsOneWidget);
    expect(
      find.text('La decisión no se pudo aplicar. Revisa el estado actual.'),
      findsOneWidget,
    );

    final save = Completer<void>();
    repository.onDecision = (_, _) => save.future;
    final complete = find.widgetWithText(FilledButton, 'Finalizar adopción');
    await tester.tap(complete);
    await tester.pump();
    expect(tester.widget<FilledButton>(complete).onPressed, isNull);
    expect(repository.decisions, hasLength(2));
    save.completeError(Exception('Network failure'));
    await tester.pumpAndSettle();
    expect(
      find.text('No pudimos guardar la decisión. Intenta de nuevo.'),
      findsOneWidget,
    );

    repository.onDecision = null;
    await _tap(tester, complete);
    expect(_requestFor('Yali'), findsNothing);
    expect(_requestFor('Coco'), findsOneWidget);
  });

  testWidgets(
    'A decision finishing on another tab closes only its own detail',
    (tester) async {
      final save = Completer<void>();
      final repository = FakeShelterAdoptionRepository(adoptions: _adoptions)
        ..onDecision = (_, _) => save.future;
      final router = await _open(
        tester,
        AppRoutes.shelterRequests,
        adoptions: repository,
      );
      await _tap(tester, _requestFor('Yali'));
      await tester.tap(find.text('Aprobar'));
      await tester.pump();
      await tester.tap(find.bySemanticsLabel('Perros'));
      await tester.pumpAndSettle();

      save.complete();
      await tester.pumpAndSettle();
      expect(router.state.uri.path, AppRoutes.shelterDogs);
      expect(find.text('Perros del refugio'), findsOneWidget);

      await _tap(tester, find.bySemanticsLabel('Solicitudes'));
      expect(router.state.uri.path, AppRoutes.shelterRequests);
      expect(_requestFor('Yali'), findsOneWidget);
      expect(find.text('Aprobar'), findsNothing);
    },
  );

  testWidgets(
    'Retries a failed list and ignores a late response from another filter',
    (tester) async {
      final repository = FakeShelterAdoptionRepository();
      var activeReads = 0;
      final lateActive = Completer<List<ShelterAdoption>>();
      repository.onLoad = (_, filter) async {
        if (filter == ShelterAdoptionFilter.inProgress) {
          return [_adoptions.last];
        }
        if (++activeReads == 1) throw Exception('Network failure');
        return lateActive.future;
      };
      await _open(tester, AppRoutes.shelterRequests, adoptions: repository);
      expect(find.text('No pudimos cargar las solicitudes.'), findsOneWidget);
      await tester.tap(find.text('Reintentar'));
      await tester.pump();
      expect(find.byType(CircularProgressIndicator), findsOneWidget);
      await tester.tap(find.text('En proceso'));
      await tester.pumpAndSettle();
      expect(_requestFor('Coco'), findsOneWidget);
      lateActive.complete(_adoptions);
      await tester.pumpAndSettle();
      expect(_requestFor('Coco'), findsOneWidget);
      expect(_requestFor('Yali'), findsNothing);
    },
  );

  testWidgets(
    'Discards an in-flight refresh when the signed-in account changes',
    (tester) async {
      final auth = FakeAuthRepository.signedIn();
      final repository = FakeShelterAdoptionRepository();
      final lateFirstAccount = Completer<List<ShelterAdoption>>();
      var firstReads = 0;
      repository.onLoad = (accountId, _) async {
        if (accountId == 'other-representative') {
          return [
            _adoptions.last.copyWith(
              applicantName: 'Solicitante de otra cuenta',
            ),
          ];
        }
        if (++firstReads == 1) return [_adoptions.first];
        return lateFirstAccount.future;
      };
      await _open(
        tester,
        AppRoutes.shelterRequests,
        auth: auth,
        adoptions: repository,
      );
      expect(_requestFor('Yali'), findsOneWidget);
      final refresh = tester.widget<RefreshIndicator>(
        find.byType(RefreshIndicator),
      );
      unawaited(refresh.onRefresh());
      await tester.pump();
      expect(_requestFor('Yali'), findsOneWidget);
      auth.setAccount(
        const AuthAccount(
          id: 'other-representative',
          email: 'other@example.test',
        ),
      );
      await tester.pumpAndSettle();
      expect(_requestFor('Yali'), findsNothing);
      expect(
        find.text('Solicitante: Solicitante de otra cuenta'),
        findsOneWidget,
      );
      lateFirstAccount.complete([_adoptions.first]);
      await tester.pumpAndSettle();
      expect(
        find.text('Solicitante: Solicitante de otra cuenta'),
        findsOneWidget,
      );
      expect(_requestFor('Yali'), findsNothing);
    },
  );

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
    final young = find.widgetWithText(FilterChip, 'Joven');
    await _tap(tester, addDog);
    expect(find.byType(AppTabBar), findsNothing);
    await tester.enterText(name, 'Milo');
    FocusManager.instance.primaryFocus?.unfocus();
    await tester.pumpAndSettle();
    await _tap(tester, young);
    expect(tester.widget<FilterChip>(young).selected, isTrue);
    await _expectReachable(tester, description);
    await tester.enterText(description, 'Le gusta jugar.');
    FocusManager.instance.primaryFocus?.unfocus();
    await tester.pumpAndSettle();
    await _tap(tester, find.text('Guardar'));
    expect(find.text('Agrega al menos una foto.'), findsOneWidget);
    await _tap(tester, find.byTooltip('Volver'));
    expect(tester.state<ScrollableState>(scrollable).position.pixels, offset);
    expect(find.text('Milo'), findsNothing);

    await _tap(tester, find.text('En proceso'));
    await _tap(tester, addDog);
    expect(find.text('Milo'), findsNothing);
    expect(tester.widget<FilterChip>(young).selected, isFalse);
    expect(find.text('Le gusta jugar.'), findsNothing);
    await tester.enterText(name, 'Toby');
    await _tap(tester, find.byTooltip('Volver'));
    expect(_requestFor('Coco'), findsOneWidget);
    expect(inventory, findsNothing);

    await _tap(tester, addDog);
    expect(find.text('Toby'), findsNothing);
    await _tap(tester, find.text('Guardar'));
    expect(find.text('Escribe el nombre.'), findsOneWidget);
    await _tap(tester, find.byTooltip('Volver'));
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
    await _tap(tester, find.byTooltip('Volver'));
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
      for (final field in [
        find.widgetWithText(FilterChip, 'Casa'),
        find.widgetWithText(FilterChip, 'Departamento'),
        find.text('Macho'),
        find.widgetWithText(FilterChip, 'Cachorro'),
        find.widgetWithText(FilterChip, 'Pequeño'),
        find.text('Vacunas al día'),
        find.widgetWithText(FilterChip, 'Alta'),
        find.text('Sociable con otras mascotas'),
        find.text('Sociable con personas'),
      ]) {
        await _expectReachable(tester, field);
      }
      final upload = find.widgetWithText(OutlinedButton, 'Subir foto');
      await _expectReachable(tester, upload);
      expect(tester.widget<OutlinedButton>(upload).onPressed, isNotNull);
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
      final inventoryScroll = find.descendant(
        of: find.byKey(const PageStorageKey('shelterInventory')),
        matching: find.byType(Scrollable),
      );
      for (final name in ['Yali', 'Croqueta']) {
        final pet = find.byKey(ValueKey(name));
        await tester.scrollUntilVisible(pet, 100, scrollable: inventoryScroll);
        await _expectReachable(tester, pet);
      }
      final inProgressTab = find.text('En proceso');
      await tester.scrollUntilVisible(
        inProgressTab,
        -100,
        scrollable: inventoryScroll,
      );
      await _tap(tester, inProgressTab);
      await tester.scrollUntilVisible(
        _requestFor('Coco'),
        100,
        scrollable: find.descendant(
          of: find.byKey(const PageStorageKey('shelterInProgress')),
          matching: find.byType(Scrollable),
        ),
      );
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
  FakeAuthRepository? auth,
  ShelterAdoptionRepository? adoptions,
  PetCatalogRepository? catalog,
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  tester.view.padding = const FakeViewPadding(top: 24, bottom: 20);
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
  addTearDown(tester.view.resetPadding);

  final router = await pumpSignedInApp(
    tester,
    initialLocation: location,
    auth: auth,
    catalogRepository: catalog,
    adoptionRepository:
        adoptions ?? FakeShelterAdoptionRepository(adoptions: _adoptions),
    inventoryRepository: FakeShelterInventoryRepository(
      (_) async => _inventory,
    ),
    themeMode: themeMode,
    builder: (context, child) => MediaQuery.withClampedTextScaling(
      minScaleFactor: textScale,
      maxScaleFactor: textScale,
      child: child!,
    ),
  );
  return router;
}

Finder _requestFor(String dogName) => find.descendant(
  of: find.byKey(ValueKey('$dogName-request')),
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
