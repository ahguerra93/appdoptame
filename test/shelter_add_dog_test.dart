import 'dart:async';

import 'package:appdoptame/app_theme.dart';
import 'package:appdoptame/config/routing/router.dart';
import 'package:appdoptame/features/pets/domain/pet_attributes.dart';
import 'package:appdoptame/features/shelters/domain/create_pet_use_case.dart';
import 'package:appdoptame/features/shelters/domain/pet_creation_repository.dart';
import 'package:appdoptame/features/shelters/domain/pet_submission.dart';
import 'package:appdoptame/features/shelters/domain/shelter_inventory.dart';
import 'package:appdoptame/features/shelters/presentation/pet_photo_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/fake_auth.dart';
import 'support/fake_pet_creation.dart';

const _addDogLocation = '${AppRoutes.shelterDogs}/${AppRoutes.shelterAddDog}';

void main() {
  late FakePetBackend backend;
  late FakePetPhotoPicker picker;
  late int inventoryLoads;

  setUp(() {
    backend = FakePetBackend();
    picker = FakePetPhotoPicker(
      photos: [testPhoto('first'), testPhoto('second')],
    );
    inventoryLoads = 0;
  });

  Future<void> open(WidgetTester tester, {bool deepLink = false}) async {
    await pumpSignedInApp(
      tester,
      initialLocation: deepLink ? _addDogLocation : AppRoutes.shelterDogs,
      theme: AppTheme.light.copyWith(platform: TargetPlatform.iOS),
      createPet: CreatePetUseCase(backend, backend),
      photoPicker: picker,
      inventoryRepository: FakeShelterInventoryRepository((_) async {
        inventoryLoads++;
        return ShelterInventory(
          shelterName: 'Refugio QA',
          pets: [
            if (backend.insertedDetails case final details?)
              ShelterInventoryPet(
                id: 'pet-id',
                name: details.name,
                ageGroup: details.ageGroup,
                status: backend.published
                    ? ShelterPetListingStatus.listed
                    : ShelterPetListingStatus.draft,
              ),
          ],
        );
      }),
    );
    if (!deepLink) await _tap(tester, find.byTooltip('Agregar perro'));
  }

  for (final directLink in [false, true]) {
    testWidgets(
      'publication confirms after returning (direct route: $directLink)',
      (tester) async {
        await open(tester, deepLink: directLink);
        final initialLoads = inventoryLoads;
        expect(initialLoads, directLink ? 0 : 1);
        await _fillForm(tester);
        await _selectPhotos(tester, 'Elegir de la galería');
        expect(picker.picks, [(PetPhotoSource.gallery, PetPhoto.maxCount)]);
        expect(find.text('Portada'), findsOneWidget);
        await _tap(tester, find.byTooltip('Quitar foto 1'));
        final save = find.text('Guardar');
        final confirmation = find.text('Perro publicado.', skipOffstage: false);
        await tester.ensureVisible(save);
        await tester.pumpAndSettle();
        await tester.tap(save);
        await tester.pump();
        expect(backend.published, isTrue);
        expect(confirmation, findsNothing);
        await tester.pumpAndSettle();

        expect(backend.insertedDetails?.name, 'Milo');
        expect(backend.insertedDetails?.description, 'Le gusta jugar.');
        expect(backend.insertedDetails?.housing, isNull);
        expect(backend.insertedDetails?.energy, isNull);
        expect(backend.insertedDetails?.sterilized, isNull);
        expect(backend.insertedDetails?.vaccinationsUpToDate, isNull);
        expect(backend.insertedDetails?.dewormed, isNull);
        expect(backend.insertedDetails?.goodWithOtherPets, isNull);
        expect(backend.insertedDetails?.goodWithPeople, isNull);
        expect(backend.photoRows[0]?.objectKey, 'pet-id/second.jpg');
        expect(inventoryLoads, initialLoads + 1);
        expect(find.text('Milo'), findsOneWidget);
        expect(find.text('Agregar perro'), findsNothing);
        expect(confirmation, findsOneWidget);
        expect(tester.takeException(), isNull);
      },
    );
  }

  testWidgets('publishes optional details and clears earlier answers', (
    tester,
  ) async {
    await open(tester);
    await _fillForm(tester);
    await _tap(tester, find.text('Departamento'));
    await _tap(tester, find.text('Departamento'));
    await _choose<PetEnergy>(tester, 'Nivel de energía', 'Baja');
    await _choose<bool>(tester, 'Esterilizado', 'No');
    await _choose<bool>(tester, 'Vacunas al día', 'Sí');
    await _choose<bool>(tester, 'Desparasitado', 'No');
    await _choose<bool>(tester, 'Desparasitado', 'Sin especificar');
    await _choose<bool>(tester, 'Sociable con otras mascotas', 'No');
    await _choose<bool>(tester, 'Sociable con personas', 'Sí');
    await _selectPhotos(tester, 'Elegir de la galería');
    await _tap(tester, find.text('Guardar'));

    expect(backend.published, isTrue);
    expect(backend.insertedDetails?.housing, isNull);
    expect(backend.insertedDetails?.energy, PetEnergy.low);
    expect(backend.insertedDetails?.sterilized, isFalse);
    expect(backend.insertedDetails?.vaccinationsUpToDate, isTrue);
    expect(backend.insertedDetails?.dewormed, isNull);
    expect(backend.insertedDetails?.goodWithOtherPets, isFalse);
    expect(backend.insertedDetails?.goodWithPeople, isTrue);
  });

  testWidgets('housing chips select independently and save both', (
    tester,
  ) async {
    await open(tester);
    await _fillForm(tester);
    bool selected(String label) => tester
        .widget<FilterChip>(find.widgetWithText(FilterChip, label))
        .selected;

    expect(selected('Casa'), isFalse);
    expect(selected('Departamento'), isFalse);
    await _tap(tester, find.text('Casa'));
    expect(selected('Casa'), isTrue);
    expect(selected('Departamento'), isFalse);
    await _tap(tester, find.text('Departamento'));
    expect(selected('Casa'), isTrue);
    expect(selected('Departamento'), isTrue);
    await _tap(tester, find.text('Casa'));
    expect(selected('Casa'), isFalse);
    expect(selected('Departamento'), isTrue);
    await _tap(tester, find.text('Casa'));
    await _selectPhotos(tester, 'Elegir de la galería');
    await _tap(tester, find.text('Guardar'));
    expect(backend.insertedDetails?.housing, PetHousing.both);
  });

  testWidgets('shows retry, locks the draft, and keeps it visible if closed', (
    tester,
  ) async {
    backend.beforeUpload = (_) => throw TimeoutException('upload');
    await open(tester);
    await _fillForm(tester);
    await _selectPhotos(tester, 'Tomar foto');
    expect(picker.picks, [(PetPhotoSource.camera, PetPhoto.maxCount)]);
    await _tap(tester, find.text('Guardar'));
    expect(find.text('Reintentar'), findsOneWidget);
    expect(
      tester
          .widget<TextFormField>(find.widgetWithText(TextFormField, 'Nombre'))
          .enabled,
      isFalse,
    );
    await _tap(tester, find.text('Reintentar'));
    expect(find.text('Reintentar'), findsOneWidget);
    expect(
      backend.calls.where((call) => call.startsWith('draft:')),
      hasLength(1),
    );
    expect(backend.published, isFalse);
    expect(inventoryLoads, 1);
    await _tap(tester, find.byTooltip('Volver'));
    expect(inventoryLoads, 2);
    expect(find.text('Milo'), findsOneWidget);
    expect(find.text('Joven · Borrador'), findsOneWidget);
  });

  testWidgets(
    'blocks Back and repeat saves while the draft request is pending',
    (tester) async {
      final finishDraft = Completer<void>();
      backend.beforeCreate = () => finishDraft.future;
      await open(tester);
      await _fillForm(tester);
      await _selectPhotos(tester, 'Elegir de la galería');
      final save = find.widgetWithText(FilledButton, 'Guardar');
      await tester.ensureVisible(save);
      await tester.tap(save);
      await tester.pump();
      expect(find.text('Creando borrador…'), findsOneWidget);
      expect(tester.widget<FilledButton>(save).onPressed, isNull);
      await tester.binding.handlePopRoute();
      await tester.pump();
      expect(find.text('Agregar perro'), findsOneWidget);
      expect(
        backend.calls.where((call) => call.startsWith('draft:')),
        hasLength(1),
      );
      finishDraft.complete();
      await tester.pumpAndSettle();
      expect(find.text('Milo'), findsOneWidget);
    },
  );

  testWidgets('an unknown draft outcome returns to inventory without retry', (
    tester,
  ) async {
    backend.beforeCreate = () async => throw const DraftOutcomeUnknown();
    await open(tester);
    final previousLoads = inventoryLoads;
    await _fillForm(tester);
    await _selectPhotos(tester, 'Elegir de la galería');
    await _tap(tester, find.text('Guardar'));

    expect(find.text('Guardar'), findsNothing);
    expect(find.text('Reintentar'), findsNothing);
    await _tap(tester, find.text('Volver al inventario'));
    expect(find.text('Perros del refugio'), findsOneWidget);
    expect(inventoryLoads, greaterThan(previousLoads));
    expect(
      backend.calls.where((call) => call.startsWith('draft:')),
      hasLength(1),
    );
  });
}

Future<void> _fillForm(WidgetTester tester) async {
  await tester.enterText(
    find.widgetWithText(TextFormField, 'Nombre'),
    ' Milo ',
  );
  FocusManager.instance.primaryFocus?.unfocus();
  await tester.pumpAndSettle();
  await _choose<ShelterPetAgeGroup>(tester, 'Edad', 'Joven');
  await _choose<PetSex>(tester, 'Sexo', 'Macho');
  await _choose<PetSize>(tester, 'Tamaño', 'Mediano');
  final description = find.widgetWithText(TextFormField, 'Descripción');
  await tester.ensureVisible(description);
  await tester.enterText(description, '  Le gusta jugar. ');
  FocusManager.instance.primaryFocus?.unfocus();
  await tester.pumpAndSettle();
}

Future<void> _choose<T>(
  WidgetTester tester,
  String label,
  String option,
) async {
  final field = find.ancestor(
    of: find.text(label),
    matching: find.byType(FormField<T>),
  );
  await _tap(tester, find.descendant(of: field, matching: find.text(option)));
}

Future<void> _selectPhotos(WidgetTester tester, String source) async {
  await _tap(tester, find.text('Subir foto'));
  await _tap(tester, find.text(source));
}

Future<void> _tap(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  await tester.tap(finder);
  await tester.pumpAndSettle();
}
