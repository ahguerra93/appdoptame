import 'dart:async';

import 'package:appdoptame/common/widgets/pet_option_chips.dart';
import 'package:appdoptame/config/routing/router.dart';
import 'package:appdoptame/features/auth/domain/account_access.dart';
import 'package:appdoptame/features/pets/domain/pet_attributes.dart';
import 'package:appdoptame/features/pets/presentation/pet_detail_view.dart';
import 'package:appdoptame/features/shelters/domain/pet_profile_changes.dart';
import 'package:appdoptame/features/shelters/domain/shelter_inventory.dart';
import 'package:appdoptame/features/shelters/domain/update_pet_profile.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/fake_auth.dart';

const _editPath =
    '${AppRoutes.shelterDogs}/ficha/bimba/${AppRoutes.shelterEditDog}';

const _bimba = ShelterInventoryPet(
  id: 'bimba',
  name: 'Bimba',
  description: 'Le encantan los paseos.',
  ageGroup: ShelterPetAgeGroup.adult,
  sex: PetSex.female,
  size: PetSize.medium,
  housing: PetHousing.house,
  energy: PetEnergy.high,
  sterilized: true,
  vaccinationsUpToDate: false,
  dewormed: true,
  goodWithOtherPets: false,
  goodWithPeople: true,
  status: ShelterPetListingStatus.listed,
);

void main() {
  late _PetProfiles backend;

  setUp(() => backend = _PetProfiles());

  Future<void> open(
    WidgetTester tester, {
    String location = _editPath,
    FakeAuthRepository? auth,
  }) async {
    await pumpSignedInApp(
      tester,
      initialLocation: location,
      auth: auth,
      inventoryRepository: FakeShelterInventoryRepository(backend.load),
      updatePet: UpdatePetProfile(backend),
    );
  }

  testWidgets('opens the shared form from Editar and cancel discards input', (
    tester,
  ) async {
    await open(tester, location: AppRoutes.shelterDogs);
    await _tap(tester, find.widgetWithText(ListTile, 'Bimba'));
    // The detail preview still says Bimba. The edit form loads fresh values.
    backend.pet = _bimba.copyWith(name: 'Bimba actual');
    await tester.scrollUntilVisible(find.text('Editar'), 180);
    await tester.pumpAndSettle();
    await _tap(tester, find.text('Editar'));

    expect(find.text('Editar perro'), findsOneWidget);
    expect(_name(tester), 'Bimba actual');
    expect(find.text('Le encantan los paseos.'), findsOneWidget);
    expect(
      tester
          .widget<SegmentedButton<PetHousing?>>(
            find.byType(SegmentedButton<PetHousing?>).first,
          )
          .selected,
      {PetHousing.house},
    );
    await tester.enterText(_nameField, 'Cambio sin guardar');
    await _scrollTo(tester, 'Foto de portada');
    expect(find.text('Subir foto'), findsNothing);
    await _tap(tester, find.byTooltip('Volver'));

    expect(find.byType(PetDetailView), findsOneWidget);
    expect(
      tester.widget<PetDetailView>(find.byType(PetDetailView)).name,
      'Bimba',
    );
    expect(backend.patches, isEmpty);
  });

  for (final viaDetail in [false, true]) {
    testWidgets(
      'saves and refreshes detail and inventory (via detail: $viaDetail)',
      (tester) async {
        if (viaDetail) {
          await open(tester, location: AppRoutes.shelterDogs);
          await _tap(tester, find.widgetWithText(ListTile, 'Bimba'));
          await tester.scrollUntilVisible(find.text('Editar'), 180);
          await tester.pumpAndSettle();
          await _tap(tester, find.text('Editar'));
        } else {
          await open(tester);
        }
        await tester.enterText(_nameField, 'Bimba actualizada');
        await _scrollTo(tester, 'Actualizar');
        await _tap(tester, find.text('Actualizar'));

        expect(backend.patches.single, {
          PetProfileField.name: 'Bimba actualizada',
        });
        final detail = find.byType(PetDetailView);
        expect(tester.widget<PetDetailView>(detail).name, 'Bimba actualizada');
        expect(find.text('Perro actualizado.'), findsOneWidget);
        final previousLoads = backend.loads;
        await _tap(tester, find.byTooltip('Volver'));
        expect(backend.loads, previousLoads + 1);
        expect(
          find.widgetWithText(ListTile, 'Bimba actualizada'),
          findsOneWidget,
        );
      },
    );
  }

  testWidgets('clearing description and selecting No sends both changes', (
    tester,
  ) async {
    await open(tester);
    await tester.enterText(find.byType(TextFormField).at(1), '');
    FocusManager.instance.primaryFocus?.unfocus();
    await tester.pumpAndSettle();
    final sociability = find.byWidgetPredicate(
      (widget) =>
          widget is PetOptionChips<bool?> &&
          widget.title == 'Sociable con personas',
    );
    expect(tester.widget<PetOptionChips<bool?>>(sociability).selection, {true});
    await _tap(
      tester,
      find.descendant(of: sociability, matching: find.text('No')),
    );
    await _tap(tester, find.text('Actualizar'));
    expect(backend.patches.single, {
      PetProfileField.description: null,
      PetProfileField.goodWithPeople: false,
    });
  });

  testWidgets(
    'disables the form while saving, keeps input after failure and retries',
    (tester) async {
      final pending = Completer<bool>();
      backend.onUpdate = (_) => pending.future;
      await open(tester);
      await tester.enterText(_nameField, 'Nombre editado');
      await _scrollTo(tester, 'Actualizar');
      await tester.tap(find.text('Actualizar'));
      await tester.pump();

      expect(find.text('Actualizando…'), findsOneWidget);
      expect(
        tester
            .widget<FilledButton>(
              find.widgetWithText(FilledButton, 'Actualizar'),
            )
            .onPressed,
        isNull,
      );
      expect(find.byTooltip('Volver'), findsNothing);

      pending.completeError(const FormatException('Rejected'));
      await tester.pumpAndSettle();
      expect(
        find.text('No pudimos actualizar el perro. Intenta de nuevo.'),
        findsOneWidget,
      );
      expect(_name(tester), 'Nombre editado');

      backend.onUpdate = null;
      await _tap(tester, find.text('Actualizar'));
      expect(backend.patches.length, 2);
      expect(
        tester.widget<PetDetailView>(find.byType(PetDetailView)).name,
        'Nombre editado',
      );
    },
  );

  testWidgets(
    'confirms a lost response from a fresh read without a second write',
    (tester) async {
      backend.onUpdate = (changes) async {
        backend.apply(changes);
        throw const PetProfileUpdateUnconfirmed();
      };
      await open(tester);
      await tester.enterText(_nameField, 'Bimba guardada');
      await _scrollTo(tester, 'Actualizar');
      await _tap(tester, find.text('Actualizar'));

      expect(backend.patches, hasLength(1));
      expect(
        tester.widget<PetDetailView>(find.byType(PetDetailView)).name,
        'Bimba guardada',
      );
    },
  );

  testWidgets(
    'a failed verification retries the read before allowing another save',
    (tester) async {
      backend.onUpdate = (_) async {
        backend.failReads = true;
        throw const PetProfileUpdateUnconfirmed();
      };
      await open(tester);
      await tester.enterText(_nameField, 'Bimba pendiente');
      await _scrollTo(tester, 'Actualizar');
      await _tap(tester, find.text('Actualizar'));
      expect(find.text('Verificar cambios'), findsOneWidget);
      expect(backend.patches, hasLength(1));

      backend.failReads = false;
      await _tap(tester, find.text('Verificar cambios'));
      expect(_name(tester), 'Bimba pendiente');
      expect(find.text('Actualizar'), findsOneWidget);
      expect(backend.patches, hasLength(1));

      backend.onUpdate = null;
      await _tap(tester, find.text('Actualizar'));
      expect(backend.patches, hasLength(2));
    },
  );

  testWidgets('a failed detail refresh offers a read retry after saving', (
    tester,
  ) async {
    backend.onUpdate = (changes) async {
      backend.apply(changes);
      backend.failReads = true;
      return true;
    };
    await open(tester);
    await tester.enterText(_nameField, 'Bimba guardada');
    await _scrollTo(tester, 'Actualizar');
    await _tap(tester, find.text('Actualizar'));
    expect(find.text('No pudimos cargar la ficha del perro.'), findsOneWidget);

    backend.failReads = false;
    await _tap(tester, find.text('Reintentar'));
    expect(
      tester.widget<PetDetailView>(find.byType(PetDetailView)).name,
      'Bimba guardada',
    );
    expect(backend.patches, hasLength(1));
  });

  testWidgets('an unchanged form returns without sending an update', (
    tester,
  ) async {
    await open(tester);
    await _scrollTo(tester, 'Actualizar');
    await _tap(tester, find.text('Actualizar'));
    expect(find.byType(PetDetailView), findsOneWidget);
    expect(backend.patches, isEmpty);
  });

  testWidgets('unknown pets and denied writes show an unavailable listing', (
    tester,
  ) async {
    final router = await pumpSignedInApp(
      tester,
      initialLocation: _editPath.replaceFirst('/bimba/', '/missing/'),
      inventoryRepository: FakeShelterInventoryRepository(backend.load),
      updatePet: UpdatePetProfile(backend),
    );
    expect(
      find.text('El perro no está disponible para editar.'),
      findsOneWidget,
    );
    router.go(_editPath);
    await tester.pumpAndSettle();
    backend.onUpdate = (_) async => false;
    await tester.enterText(_nameField, 'Intento');
    await _scrollTo(tester, 'Actualizar');
    await _tap(tester, find.text('Actualizar'));
    expect(
      find.text('El perro no está disponible para editar.'),
      findsOneWidget,
    );
  });

  testWidgets('the edit route redirects accounts without shelter access', (
    tester,
  ) async {
    await open(
      tester,
      auth: FakeAuthRepository(account: FakeAuthRepository.testAccount)
        ..checkAccess = (_) async => const AccountAccess(permissions: {}),
    );
    expect(find.text('Editar perro'), findsNothing);
    expect(backend.loads, 0);
    expect(backend.patches, isEmpty);
  });
}

final _nameField = find.byType(TextFormField).first;

String _name(WidgetTester tester) =>
    tester.widget<TextFormField>(_nameField).controller!.text;

Future<void> _scrollTo(WidgetTester tester, String label) async {
  await tester.pumpAndSettle();
  await tester.ensureVisible(find.text(label));
  await tester.pumpAndSettle();
}

Future<void> _tap(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

class _PetProfiles implements PetProfileRepository {
  ShelterInventoryPet pet = _bimba;
  int loads = 0;
  bool failReads = false;
  Future<bool> Function(PetProfileChanges)? onUpdate;
  final patches = <Map<PetProfileField, Object?>>[];

  Future<ShelterInventory> load(String representativeId) async {
    expect(representativeId, FakeAuthRepository.testAccount.id);
    loads++;
    if (failReads) throw const FormatException('Read failed');
    return ShelterInventory(shelterName: 'Refugio QA', pets: [pet]);
  }

  void apply(PetProfileChanges changes) {
    if (changes.values[PetProfileField.name] case final String name) {
      pet = pet.copyWith(name: name);
    }
  }

  @override
  Future<bool> update(
    String representativeId,
    String petId,
    PetProfileChanges changes,
  ) async {
    expect(representativeId, FakeAuthRepository.testAccount.id);
    expect(petId, pet.id);
    patches.add(changes.values);
    if (onUpdate case final intercept?) return intercept(changes);
    apply(changes);
    return true;
  }
}
