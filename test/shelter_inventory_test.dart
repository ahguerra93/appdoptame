import 'dart:async';
import 'dart:ui' as ui;

import 'package:appdoptame/common/domain/adoption_status.dart';
import 'package:appdoptame/config/routing/router.dart';
import 'package:appdoptame/features/auth/domain/account_access.dart';
import 'package:appdoptame/features/auth/domain/auth_account.dart';
import 'package:appdoptame/features/pets/presentation/home_screen.dart';
import 'package:appdoptame/features/pets/presentation/pet_detail_view.dart';
import 'package:appdoptame/features/shelters/domain/shelter_adoption.dart';
import 'package:appdoptame/features/shelters/domain/shelter_inventory.dart';
import 'package:appdoptame/common/widgets/account_signed_image.dart';
import 'package:appdoptame/features/shelters/presentation/shelter_inventory_view.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import 'support/fake_auth.dart';
import 'support/fake_shelter_adoptions.dart';

const _representativeA = AuthAccount(id: 'rep-a', email: 'rep-a@example.test');
const _representativeB = AuthAccount(id: 'rep-b', email: 'rep-b@example.test');
const _access = AccountAccess(permissions: {AccountPermission.manageShelters});
const _shelterA = ShelterInventory(
  shelterName: 'QA Shelter A',
  pets: [
    ShelterInventoryPet(
      id: 'bimba',
      name: 'QA Bimba',
      description: 'Le encantan los paseos.',
      sex: PetSex.female,
      size: PetSize.medium,
      goodWithPeople: true,
      vaccinationsUpToDate: false,
      ageGroup: ShelterPetAgeGroup.adult,
      status: ShelterPetListingStatus.listed,
    ),
    ShelterInventoryPet(
      id: 'luna',
      name: 'QA Luna',
      ageGroup: ShelterPetAgeGroup.senior,
      status: ShelterPetListingStatus.draft,
    ),
  ],
);
const _shelterB = ShelterInventory(
  shelterName: 'QA Shelter B',
  pets: [
    ShelterInventoryPet(
      id: 'coco',
      name: 'QA Coco',
      ageGroup: ShelterPetAgeGroup.young,
      status: ShelterPetListingStatus.listed,
    ),
    ShelterInventoryPet(
      id: 'yali',
      name: 'QA Yali',
      ageGroup: ShelterPetAgeGroup.adult,
      status: ShelterPetListingStatus.draft,
    ),
  ],
);

void main() {
  testWidgets(
    'an adoption detail link returns to En proceso without loading inventory',
    (tester) async {
      final router = await _openApp(tester, _auth(), (_) async {
        fail('Opening an adoption detail should not load the live inventory');
      });

      router.go('${AppRoutes.shelterDogs}/coco-request');
      await tester.pumpAndSettle();
      expect(find.text('Finalizar adopción'), findsOneWidget);

      await tester.tap(find.byType(BackButton));
      await tester.pumpAndSettle();
      expect(find.text('Coco'), findsOneWidget);
      expect(find.byType(ShelterInventoryView), findsNothing);
    },
  );

  testWidgets('listed and draft dogs open their own shared detail view', (
    tester,
  ) async {
    var loads = 0;
    final router = await _openApp(tester, _auth(), (_) async {
      loads++;
      return _shelterA;
    });
    router.go(AppRoutes.shelterDogs);
    await tester.pumpAndSettle();

    for (final (name, id) in [('QA Bimba', 'bimba'), ('QA Luna', 'luna')]) {
      final previousLoads = loads;
      await tester.tap(find.widgetWithText(ListTile, name));
      await tester.pumpAndSettle();
      expect(loads, previousLoads);
      final detail = find.byType(PetDetailView);
      expect(detail, findsOneWidget);
      expect(tester.widget<PetDetailView>(detail).name, name);
      expect(
        GoRouterState.of(tester.element(detail))
            .pathParameters[AppRoutes.shelterPetId],
        id,
      );
      expect(find.byTooltip('Agregar a favoritos'), findsNothing);
      expect(find.text('Adoptar'), findsNothing);
      expect(find.byIcon(Icons.pets), findsOneWidget);
      if (id == 'bimba') {
        expect(find.text('Le encantan los paseos.'), findsOneWidget);
        expect(find.text('Hembra'), findsOneWidget);
        final health = find.text('Vacunas pendientes');
        await tester.scrollUntilVisible(health, 180);
        expect(health, findsOneWidget);
      } else {
        expect(find.byType(PetDetailSection), findsNothing);
        expect(find.text('Le encantan los paseos.'), findsNothing);
      }
      final edit = find.widgetWithText(FilledButton, 'Editar');
      await tester.scrollUntilVisible(edit, 180);
      expect(tester.widget<FilledButton>(edit).onPressed, isNotNull);
      expect(find.text('Vive en: QA Shelter A'), findsOneWidget);

      await tester.tap(find.byTooltip('Volver'));
      await tester.pumpAndSettle();
      expect(find.byType(PetDetailView), findsNothing);
      expect(find.widgetWithText(ListTile, name), findsOneWidget);
    }
  });

  testWidgets('a dog detail link loads inventory and returns to Todos', (
    tester,
  ) async {
    final router = await _openApp(tester, _auth(), (id) async {
      expect(id, _representativeA.id);
      return _shelterA;
    });
    router.go(AppRoutes.shelterDogs);
    await tester.pumpAndSettle();
    await tester.tap(find.text('En proceso'));
    await tester.pumpAndSettle();

    router.go('${AppRoutes.shelterDogs}/ficha/luna');
    await tester.pumpAndSettle();
    expect(find.byType(PetDetailView), findsOneWidget);
    expect(find.text('QA Luna'), findsOneWidget);

    await tester.tap(find.byTooltip('Volver'));
    await tester.pumpAndSettle();
    expect(find.widgetWithText(ListTile, 'QA Luna'), findsOneWidget);
    expect(find.byType(PetDetailView), findsNothing);
  });

  testWidgets('a dog detail link supports retry and handles unknown dogs', (
    tester,
  ) async {
    var fails = true;
    final router = await _openApp(tester, _auth(), (_) async {
      if (fails) throw const FormatException('inventory failed');
      return _shelterA;
    });
    router.go('${AppRoutes.shelterDogs}/ficha/unknown');
    await tester.pumpAndSettle();
    expect(find.text('No pudimos cargar la ficha del perro.'), findsOneWidget);

    fails = false;
    await tester.tap(find.widgetWithText(FilledButton, 'Reintentar'));
    await tester.pumpAndSettle();
    expect(find.text('La ficha del perro no está disponible.'), findsOneWidget);
    expect(find.text('Editar'), findsNothing);
  });

  testWidgets('Todos lists only the account shelter at enlarged text sizes', (
    tester,
  ) async {
    final auth = _auth();
    final router = await _openApp(tester, auth, (id) async {
      expect(id, _representativeA.id);
      return _shelterA;
    }, enlargedText: true);
    router.go(AppRoutes.shelterDogs);
    await tester.pumpAndSettle();

    final scrollable = find.descendant(
      of: find.byKey(const PageStorageKey('shelterInventory')),
      matching: find.byType(Scrollable),
    );
    await tester.scrollUntilVisible(
      find.text('QA Shelter A'),
      150,
      scrollable: scrollable,
    );
    await tester.pumpAndSettle();
    expect(find.text('QA Shelter A'), findsOneWidget);
    expect(find.text('QA Bimba'), findsOneWidget);
    expect(find.text('Adulto · Publicado'), findsOneWidget);
    expect(find.text('Senior · Borrador'), findsOneWidget);
    expect(find.text('QA Coco'), findsNothing);
    expect(find.text('Datos de ejemplo. Acciones simuladas.'), findsNothing);
    final luna = find.text('QA Luna');
    await tester.ensureVisible(luna);
    await tester.pumpAndSettle();
    expect(luna.hitTestable(), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('a dog cover shows a paw until its image is ready', (
    tester,
  ) async {
    final cover = ShelterPetCoverPhoto(
      url: Uri.parse('https://storage.example.test/cover.png?token=signed'),
      expiresAt: DateTime.utc(2099),
    );
    final provider = AccountSignedImage(
      cover.url,
      accountId: _representativeA.id,
    );
    final otherAccountProvider = AccountSignedImage(
      cover.url,
      accountId: _representativeB.id,
    );
    final frame = Completer<ImageInfo>();
    final cache = PaintingBinding.instance.imageCache;
    cache.putIfAbsent(
      provider,
      () => OneFrameImageStreamCompleter(frame.future),
    );
    addTearDown(() => cache.evict(provider));

    final router = await _openApp(tester, _auth(), (_) async {
      return _shelterA.copyWith(
        pets: [_shelterA.pets.first.copyWith(coverPhoto: cover)],
      );
    });
    router.go(AppRoutes.shelterDogs);
    await tester.pumpAndSettle();

    final row = find.byKey(const ValueKey('bimba'));
    final paw = find.descendant(of: row, matching: find.byIcon(Icons.pets));
    expect(paw, findsOneWidget);

    final recorder = ui.PictureRecorder();
    Canvas(recorder).drawColor(Colors.orange, BlendMode.src);
    final picture = recorder.endRecording();
    frame.complete(ImageInfo(image: picture.toImageSync(1, 1)));
    picture.dispose();
    await tester.pumpAndSettle();

    final thumbnail = find.descendant(of: row, matching: find.byType(RawImage));
    expect(tester.widget<RawImage>(thumbnail).image, isNotNull);
    expect(tester.getSize(thumbnail), const Size(48, 48));
    expect(paw, findsNothing);
    expect(cache.containsKey(provider), isTrue);
    expect(cache.containsKey(otherAccountProvider), isFalse);
  });

  testWidgets('missing, expired and failed covers use the paw', (tester) async {
    final unavailableUrl = Uri.parse(
      'https://storage.example.test/unavailable.png',
    );
    final provider = AccountSignedImage(
      unavailableUrl,
      accountId: _representativeA.id,
    );
    final frame = Completer<ImageInfo>();
    final cache = PaintingBinding.instance.imageCache;
    cache.putIfAbsent(
      provider,
      () => OneFrameImageStreamCompleter(frame.future),
    );
    addTearDown(() => cache.evict(provider));

    var loads = 0;
    final router = await _openApp(tester, _auth(), (_) async {
      loads++;
      return _shelterA.copyWith(
        pets: [
          _shelterA.pets.first,
          _shelterA.pets.last.copyWith(
            coverPhoto: ShelterPetCoverPhoto(
              url: Uri.parse('https://storage.example.test/expired.png'),
              expiresAt: DateTime.utc(2000),
            ),
          ),
          _shelterB.pets.first.copyWith(
            coverPhoto: ShelterPetCoverPhoto(
              url: unavailableUrl,
              expiresAt: DateTime.utc(2099),
            ),
          ),
        ],
      );
    });
    router.go(AppRoutes.shelterDogs);
    await tester.pumpAndSettle();
    frame.completeError(StateError('Cannot download the test cover'));
    await tester.pumpAndSettle();

    for (final id in ['bimba', 'luna', 'coco']) {
      final row = find.byKey(ValueKey(id));
      expect(
        find.descendant(of: row, matching: find.byIcon(Icons.pets)),
        findsOneWidget,
      );
      expect(
        find.descendant(of: row, matching: find.byType(Image)),
        id == 'coco' ? findsOneWidget : findsNothing,
      );
    }
    expect(loads, 2);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Todos refreshes the signed cover when it expires', (
    tester,
  ) async {
    const lifetime = Duration(seconds: 30);
    final initialCover = ShelterPetCoverPhoto(
      url: Uri.parse('https://storage.example.test/cover.png?token=initial'),
      expiresAt: DateTime.now().add(lifetime),
    );
    final renewedCover = initialCover.copyWith(
      url: Uri.parse('https://storage.example.test/cover.png?token=renewed'),
      expiresAt: DateTime.utc(2099),
    );
    var loads = 0;
    final router = await _openApp(tester, _auth(), (_) async {
      final cover = loads++ == 0 ? initialCover : renewedCover;
      return _shelterA.copyWith(
        pets: [_shelterA.pets.first.copyWith(coverPhoto: cover)],
      );
    });
    router.go(AppRoutes.shelterDogs);
    await tester.pumpAndSettle();

    final thumbnail = find.descendant(
      of: find.byKey(const ValueKey('bimba')),
      matching: find.byType(Image),
    );
    expect(loads, 1);
    expect(
      tester.widget<Image>(thumbnail).image,
      AccountSignedImage(initialCover.url, accountId: _representativeA.id),
    );

    await tester.pump(lifetime);
    await tester.pumpAndSettle();

    expect(loads, 2);
    expect(
      tester.widget<Image>(thumbnail).image,
      AccountSignedImage(renewedCover.url, accountId: _representativeA.id),
    );
  });

  testWidgets(
    'a load error can be retried and an approved empty shelter is shown',
    (tester) async {
      final auth = _auth();
      var attempts = 0;
      final router = await _openApp(tester, auth, (_) async {
        if (++attempts == 1) throw const FormatException('test failure');
        return const ShelterInventory(shelterName: 'Refugio vacío', pets: []);
      });
      router.go(AppRoutes.shelterDogs);
      await tester.pumpAndSettle();
      expect(
        find.text('No pudimos cargar los perros del refugio.'),
        findsOneWidget,
      );

      await tester.tap(find.text('Reintentar'));
      await tester.pumpAndSettle();
      expect(find.text('Refugio vacío'), findsOneWidget);
      expect(find.text('No hay perros en el refugio.'), findsOneWidget);
      expect(attempts, 2);
    },
  );

  testWidgets('no approved shelter shows an access message', (tester) async {
    final router = await _openApp(tester, _auth(), (_) async => null);
    router.go(AppRoutes.shelterDogs);
    await tester.pumpAndSettle();

    expect(find.text('No tienes un refugio aprobado.'), findsOneWidget);
    expect(find.byType(ListTile), findsNothing);
  });

  testWidgets('returning to Todos fetches fresh server data after each visit', (
    tester,
  ) async {
    var loads = 0;
    var serverInventory = _shelterA;
    final router = await _openApp(tester, _auth(), (_) async {
      loads++;
      return serverInventory;
    });
    router.go(AppRoutes.shelterDogs);
    await tester.pumpAndSettle();
    expect(loads, 1);

    await tester.tap(find.byTooltip('Agregar perro'));
    await tester.pumpAndSettle();
    serverInventory = _shelterB;
    expect(loads, 1);
    await tester.tap(find.byTooltip('Volver'));
    await tester.pumpAndSettle();
    expect(loads, 2);
    expect(find.text('QA Coco'), findsOneWidget);
    expect(find.text('QA Bimba'), findsNothing);

    await tester.tap(find.bySemanticsLabel('Solicitudes'));
    await tester.pumpAndSettle();
    expect(loads, 2);
    await tester.tap(find.bySemanticsLabel('Perros'));
    await tester.pumpAndSettle();
    expect(loads, 3);

    await tester.tap(find.text('En proceso'));
    await tester.pumpAndSettle();
    expect(loads, 3);
    await tester.tap(find.text('Todos'));
    await tester.pumpAndSettle();
    expect(loads, 4);
  });

  testWidgets('returning during a server read queues one fresh read', (
    tester,
  ) async {
    final firstRead = Completer<ShelterInventory>();
    var loads = 0;
    final router = await _openApp(tester, _auth(), (_) {
      return ++loads == 1 ? firstRead.future : Future.value(_shelterB);
    });
    router.go(AppRoutes.shelterDogs);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(loads, 1);

    await tester.tap(find.byTooltip('Agregar perro'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    await tester.tap(find.byTooltip('Volver'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(loads, 1);

    firstRead.complete(_shelterA);
    await tester.pumpAndSettle();
    expect(loads, 2);
    expect(find.text('QA Coco'), findsOneWidget);
    expect(find.text('QA Bimba'), findsNothing);
  });

  testWidgets(
    'refresh failure keeps the server list and pull-to-refresh retries',
    (tester) async {
      var loads = 0;
      final returningRead = Completer<ShelterInventory>();
      final retryRead = Completer<ShelterInventory>();
      final refreshIndicator = find.bySemanticsLabel('Actualizando perros');
      final router = await _openApp(tester, _auth(), (_) async {
        return switch (++loads) {
          1 => _shelterA,
          2 => await returningRead.future,
          _ => await retryRead.future,
        };
      });
      router.go(AppRoutes.shelterDogs);
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('Agregar perro'));
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('Volver'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
      expect(loads, 2);
      expect(find.text('QA Bimba'), findsOneWidget);
      expect(refreshIndicator, findsOneWidget);
      expect(find.byType(SnackBar), findsNothing);
      returningRead.completeError(const FormatException('test failure'));
      await tester.pumpAndSettle();
      expect(find.text('QA Bimba'), findsOneWidget);
      expect(refreshIndicator, findsNothing);
      expect(find.byType(SnackBar, skipOffstage: false), findsOneWidget);
      expect(
        find.text('No pudimos actualizar la lista de perros.'),
        findsOneWidget,
      );
      expect(tester.takeException(), isNull);

      await tester.drag(find.byType(RefreshIndicator), const Offset(0, 400));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
      await tester.pump();
      expect(loads, 3);
      expect(refreshIndicator, findsOneWidget);
      expect(find.text('QA Bimba'), findsOneWidget);
      retryRead.complete(_shelterB);
      await tester.pumpAndSettle();
      expect(refreshIndicator, findsNothing);
      expect(find.text('QA Coco'), findsOneWidget);
      expect(find.text('QA Bimba'), findsNothing);
    },
  );

  testWidgets('late inventory from a previous account is discarded', (
    tester,
  ) async {
    final auth = _auth();
    final pending = Completer<ShelterInventory>();
    final requestedIds = <String>[];
    final router = await _openApp(tester, auth, (id) {
      requestedIds.add(id);
      return id == _representativeA.id
          ? pending.future
          : Future.value(_shelterB);
    });
    router.go(AppRoutes.shelterDogs);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 350));
    expect(find.bySemanticsLabel('Cargando perros'), findsOneWidget);
    expect(requestedIds, [_representativeA.id]);

    auth.setAccount(null);
    await tester.pumpAndSettle();
    auth.setAccount(_representativeB);
    await tester.pumpAndSettle();
    router.go(AppRoutes.shelterDogs);
    await tester.pumpAndSettle();

    pending.complete(_shelterA);
    await tester.pumpAndSettle();
    expect(requestedIds, [_representativeA.id, _representativeB.id]);
    expect(find.text('QA Shelter B'), findsOneWidget);
    expect(find.text('QA Coco'), findsOneWidget);
    expect(find.text('QA Yali'), findsOneWidget);
    expect(find.text('QA Bimba'), findsNothing);

    await tester.tap(find.text('En proceso'));
    await tester.pumpAndSettle();
    expect(find.byType(ShelterInventoryView), findsNothing);
    expect(find.text('No hay adopciones en proceso.'), findsOneWidget);
    expect(find.text('Coco'), findsNothing);
    await tester.tap(find.text('Todos'));
    await tester.pumpAndSettle();
    expect(find.text('QA Shelter B'), findsOneWidget);
    expect(requestedIds, [
      _representativeA.id,
      _representativeB.id,
      _representativeB.id,
    ]);
  });
}

FakeAuthRepository _auth() =>
    FakeAuthRepository(account: _representativeA)
      ..checkAccess = (_) async => _access;

Future<GoRouter> _openApp(
  WidgetTester tester,
  FakeAuthRepository auth,
  Future<ShelterInventory?> Function(String) load, {
  bool enlargedText = false,
}) async {
  tester.view.physicalSize = enlargedText
      ? const Size(320, 640)
      : const Size(390, 740);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
  addTearDown(auth.dispose);
  if (enlargedText) {
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
  }
  final adoptions = FakeShelterAdoptionRepository(
    accountId: _representativeA.id,
    adoptions: const [
      ShelterAdoption(
        id: 'coco-request',
        petName: 'Coco',
        applicantName: 'Martín Vargas',
        status: AdoptionStatus.inProgress,
      ),
    ],
  );
  adoptions.onLoad = (accountId, _) async => accountId == _representativeA.id
      ? adoptions.adoptions.values.toList()
      : const [];
  await tester.pumpWidget(
    auth.buildApp(
      inventoryRepository: FakeShelterInventoryRepository(load),
      adoptionRepository: adoptions,
    ),
  );
  await tester.pumpAndSettle();
  return GoRouter.of(tester.element(find.byType(HomeScreen)));
}
