import 'dart:async';
import 'dart:convert';

import 'package:appdoptame/common/widgets/app_tab_bar.dart';
import 'package:appdoptame/common/widgets/blue_section_header.dart';
import 'package:appdoptame/config/routing/router.dart';
import 'package:appdoptame/features/admin/domain/admin_identity_review.dart';
import 'package:appdoptame/features/admin/domain/admin_shelter_repository.dart';
import 'package:appdoptame/features/admin/domain/admin_shelter_request.dart';
import 'package:appdoptame/features/admin/presentation/cubit/admin_identity_review_cubit.dart';
import 'package:appdoptame/features/auth/domain/account_access.dart';
import 'package:appdoptame/features/auth/domain/auth_account.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import 'support/fake_admin_shelters.dart';
import 'support/fake_auth.dart';

const _requestLocation = '${AppRoutes.adminShelters}/huellas';
const _identityLocation = '$_requestLocation/${AppRoutes.adminIdentityReview}';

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
      expect(find.byType(AppTabBar), findsNothing);
      expect(find.bySemanticsLabel('Adopciones'), findsNothing);
      expect(find.text('Refugio Huellas'), findsOneWidget);

      await _tap(tester, find.byTooltip('Perfil'));
      await _tap(tester, find.text('Cambiar a la vista de adopción'));
      expect(router.routeInformationProvider.value.uri.path, AppRoutes.home);
    });
  }

  testWidgets('Current and past requests show separate shelter lists', (
    tester,
  ) async {
    final approved = pendingShelter.copyWith(
      request: pendingShelter.request.copyWith(
        id: 'patitas',
        name: 'Casa Patitas',
        status: AdminShelterStatus.approved,
      ),
    );
    await _open(
      tester,
      AppRoutes.adminShelters,
      repository: FakeAdminShelterRepository(
        shelters: [pendingShelter, approved, rejectedShelter],
      ),
    );

    expect(_requestTitles(tester), ['Refugio Huellas']);
    expect(_selectedPeriod(tester), 'current');
    expect(find.text('Datos de ejemplo. Acciones simuladas.'), findsNothing);

    await _tap(tester, find.text('Solicitudes pasadas'));
    expect(_selectedPeriod(tester), 'past');
    expect(_requestTitles(tester), ['Casa Patitas', 'Casa Animal']);
    await _tap(tester, find.text('Casa Animal'));
    expect(find.text('Estado: Rechazada'), findsOneWidget);
    expect(find.text('Motivo del rechazo'), findsOneWidget);
    expect(find.text('Dirección incompleta'), findsOneWidget);
    expect(find.text('Fecha de revisión'), findsOneWidget);
    expect(find.text('Aprobar'), findsNothing);
    await _tap(tester, find.byType(BackButton));
    expect(_selectedPeriod(tester), 'past');
    expect(_requestTitles(tester), ['Casa Patitas', 'Casa Animal']);
  });

  testWidgets('Approval submits once and moves a shelter to the past list', (
    tester,
  ) async {
    final approval = Completer<void>();
    final repository = FakeAdminShelterRepository(
      shelters: [pendingShelter.copyWith(postalCode: '101')],
    )..onApprove = (_) => approval.future;
    final router = await _open(
      tester,
      AppRoutes.adminShelters,
      repository: repository,
    );
    await _tap(tester, find.text('Refugio Huellas'));
    expect(find.text('Datos del refugio'), findsOneWidget);
    expect(find.text('huellas@example.test'), findsOneWidget);
    expect(find.text('Calle Huellas, La Paz'), findsOneWidget);
    expect(find.text('Código postal'), findsNothing);
    expect(find.text('101'), findsNothing);
    expect(find.text('Verificación del representante'), findsOneWidget);
    expect(find.text('Aprobada'), findsOneWidget);

    final button = find.widgetWithText(FilledButton, 'Aprobar');
    await Scrollable.ensureVisible(tester.element(button));
    await tester.pumpAndSettle();
    await tester.tap(button);
    await tester.pump();
    expect(tester.widget<FilledButton>(button).onPressed, isNull);
    expect(repository.approvals, ['huellas']);

    approval.complete();
    await tester.pumpAndSettle();
    expect(router.state.uri.path, AppRoutes.adminShelters);
    expect(find.text('Solicitud aprobada.'), findsOneWidget);
    expect(find.text('No hay solicitudes actuales.'), findsOneWidget);
    expect(find.text('Refugio Huellas'), findsNothing);
    await _tap(tester, find.text('Solicitudes pasadas'));
    await _tap(tester, find.text('Refugio Huellas'));
    expect(find.text('Estado: Aprobada'), findsOneWidget);
    expect(find.text('Aprobar'), findsNothing);
  });

  testWidgets(
    'A direct link shows why an unverified shelter cannot be approved',
    (tester) async {
      final repository = FakeAdminShelterRepository(
        shelters: [pendingIdentityShelter],
      );
      await _open(
        tester,
        '${AppRoutes.adminShelters}/huellas',
        repository: repository,
      );
      expect(find.text('Verificación del representante'), findsOneWidget);
      expect(find.text('Pendiente'), findsOneWidget);
      expect(
        find.text('El representante necesita una verificación aprobada.'),
        findsOneWidget,
      );
      final button = find.widgetWithText(FilledButton, 'Aprobar');
      expect(tester.widget<FilledButton>(button).onPressed, isNull);
      expect(repository.approvals, isEmpty);
    },
  );

  testWidgets(
    'A failed approval can be retried and a conflict reloads the decision',
    (tester) async {
      final repository = FakeAdminShelterRepository();
      repository.onApprove = (id) async {
        if (repository.approvals.length == 1) throw Exception('Offline');
        repository.entries[id] = rejectedShelter.copyWith(
          request: pendingShelter.request.copyWith(
            status: AdminShelterStatus.rejected,
          ),
        );
        throw const AdminShelterReviewConflict();
      };
      await _open(
        tester,
        '${AppRoutes.adminShelters}/huellas',
        repository: repository,
      );
      await _tap(tester, find.text('Aprobar'));
      expect(
        find.text('No pudimos aprobar la solicitud. Inténtalo de nuevo.'),
        findsOneWidget,
      );
      await _tap(tester, find.text('Aprobar'));
      expect(find.text('Estado: Rechazada'), findsOneWidget);
      expect(find.text('Aprobar'), findsNothing);
      expect(
        find.text(
          'Actualizamos la solicitud. Revisa su estado antes de continuar.',
        ),
        findsOneWidget,
      );
      await _tap(tester, find.byType(BackButton));
      expect(find.text('No hay solicitudes actuales.'), findsOneWidget);
    },
  );

  testWidgets('Identity review opens both images and refreshes the shelter', (
    tester,
  ) async {
    final approval = Completer<void>();
    var approvalAttempts = 0;
    final repository = _identityRepository()
      ..onApproveIdentity = (_) async {
        if (approvalAttempts++ == 0) throw Exception('Offline');
        return approval.future;
      };
    final router = await _open(
      tester,
      _requestLocation,
      repository: repository,
    );
    expect(repository.identityReads, isEmpty);
    final tile = find.widgetWithText(
      ListTile,
      'Verificación del representante',
    );
    await Scrollable.ensureVisible(tester.element(tile));
    await tester.pumpAndSettle();
    await tester.tap(tile);
    await tester.pump();
    await _waitForIdentityImages(tester);

    expect(find.byIcon(Icons.zoom_in_rounded), findsNothing);
    for (final (label, ratio) in [
      ('Foto con ID', 12 / 8),
      ('Identificación oficial', 4 / 12),
    ]) {
      final card = find.ancestor(
        of: find.text(label),
        matching: find.byType(Card),
      );
      final preview = find.descendant(of: card, matching: find.byType(Image));
      await _tap(tester, preview);
      final dialog = find.byType(Dialog);
      await _waitForImageWork(tester, () => dialog.evaluate().isEmpty);
      expect(dialog, findsOneWidget);
      final viewer = tester.widget<InteractiveViewer>(
        find.byType(InteractiveViewer),
      );
      expect(viewer.maxScale, greaterThan(1));
      final viewport = tester.getSize(find.byType(InteractiveViewer));
      expect(viewport.aspectRatio, closeTo(ratio, 0.01));
      expect(viewport.width, lessThan(390));
      expect(viewport.height, lessThan(740));
      if (ratio > 1) expect(viewport.width, closeTo(390 - 32, 1));
      expect(find.text('Verificación de identidad'), findsOneWidget);
      await _tap(tester, find.byType(CloseButton));
      expect(dialog, findsNothing);
    }
    expect(repository.identityReads, ['huellas']);

    final button = find.widgetWithText(FilledButton, 'Aprobar identidad');
    await _tap(tester, button);
    expect(
      find.text('No pudimos aprobar la identidad. Inténtalo de nuevo.'),
      findsOneWidget,
    );
    await Scrollable.ensureVisible(tester.element(button));
    await tester.tap(button);
    await tester.pump();
    expect(tester.widget<FilledButton>(button).onPressed, isNull);
    expect(repository.identityApprovals, [
      'huellas-identity',
      'huellas-identity',
    ]);
    expect(repository.approvals, isEmpty);

    approval.complete();
    await tester.pumpAndSettle();
    expect(router.state.uri.path, _requestLocation);
    expect(find.text('Identidad aprobada.'), findsOneWidget);
    expect(tester.widget<ListTile>(tile).onTap, isNull);
    expect(find.text('Aprobada'), findsOneWidget);
    expect(
      tester
          .widget<FilledButton>(find.widgetWithText(FilledButton, 'Aprobar'))
          .onPressed,
      isNotNull,
    );
  });

  testWidgets('An open ID image closes when the admin session changes', (
    tester,
  ) async {
    final auth = FakeAuthRepository.signedIn();
    await _open(
      tester,
      _identityLocation,
      repository: _identityRepository(),
      auth: auth,
      settle: false,
    );
    await _waitForIdentityImages(tester);
    await _tap(tester, find.text('Foto con ID'));
    final dialog = find.byType(Dialog);
    await _waitForImageWork(tester, () => dialog.evaluate().isEmpty);
    expect(dialog, findsOneWidget);

    auth.setAccount(null);
    await tester.pumpAndSettle();
    expect(dialog, findsNothing);
    expect(find.byType(InteractiveViewer), findsNothing);
  });

  testWidgets('Direct identity links require an admin and a pending attempt', (
    tester,
  ) async {
    final repository = FakeAdminShelterRepository();
    final auth = FakeAuthRepository.signedIn()
      ..checkAccess = (_) async => const AccountAccess(permissions: {});
    final router = await _open(
      tester,
      _identityLocation,
      repository: repository,
      auth: auth,
    );
    expect(router.state.uri.path, AppRoutes.home);
    expect(repository.identityReads, isEmpty);

    auth.checkAccess = (_) async =>
        const AccountAccess(permissions: {AccountPermission.admin});
    auth.setAccount(
      const AuthAccount(id: 'admin', email: 'admin@example.test'),
    );
    await tester.pumpAndSettle();
    router.go(_identityLocation);
    await tester.pumpAndSettle();
    expect(
      find.text('Esta verificación ya no está disponible para revisión.'),
      findsOneWidget,
    );
    expect(find.text('Aprobar identidad'), findsNothing);
  });

  testWidgets(
    'A direct pending review with missing images cannot be approved',
    (tester) async {
      final repository = FakeAdminShelterRepository(
        shelters: [pendingIdentityShelter],
      );
      await _open(tester, _identityLocation, repository: repository);
      expect(find.text('Imagen no disponible'), findsNWidgets(2));
      final button = find.widgetWithText(FilledButton, 'Aprobar identidad');
      expect(tester.widget<FilledButton>(button).onPressed, isNull);
      await _tap(tester, find.text('Reintentar imágenes'));
      expect(repository.identityReads, ['huellas', 'huellas']);
    },
  );

  testWidgets('A concurrent identity decision reloads review eligibility', (
    tester,
  ) async {
    final repository = _identityRepository();
    repository.onApproveIdentity = (_) async {
      repository.entries['huellas'] = pendingShelter;
      throw const AdminShelterReviewConflict();
    };
    await _open(
      tester,
      _identityLocation,
      repository: repository,
      settle: false,
    );
    await _waitForIdentityImages(tester);
    await _tap(tester, find.text('Aprobar identidad'));
    expect(repository.identityReads, ['huellas', 'huellas']);
    expect(
      find.text('Esta verificación ya no está disponible para revisión.'),
      findsOneWidget,
    );
    await _tap(tester, find.byType(BackButton));
    expect(find.text('Aprobada'), findsOneWidget);
  });

  testWidgets('Photo errors leave details visible and allow retry', (
    tester,
  ) async {
    var reads = 0;
    final repository = FakeAdminShelterRepository()
      ..onLoadPhotos = (_) async {
        if (++reads == 1) throw Exception('Offline');
        return [];
      };
    await _open(tester, _requestLocation, repository: repository);
    expect(find.text('Datos del refugio'), findsOneWidget);
    expect(
      find.text('No pudimos cargar las fotos del refugio.'),
      findsOneWidget,
    );
    await _tap(tester, find.text('Reintentar fotos'));
    expect(find.text('Sin fotos del refugio'), findsOneWidget);
    expect(
      tester
          .widget<FilledButton>(find.widgetWithText(FilledButton, 'Aprobar'))
          .onPressed,
      isNull,
    );
  });

  testWidgets('The shelter banner pages through registered photos', (
    tester,
  ) async {
    final repository = FakeAdminShelterRepository()
      ..onLoadPhotos = (_) async => [
        for (final name in ['cover', 'yard'])
          AdminShelterPhoto(
            url: Uri.parse('https://example.test/$name.jpg'),
            expiresAt: DateTime.now().add(const Duration(minutes: 15)),
          ),
      ];
    await _open(tester, _requestLocation, repository: repository);
    expect(find.text('1 / 2'), findsOneWidget);
    await tester.drag(find.byType(PageView), const Offset(-320, 0));
    await tester.pumpAndSettle();
    expect(find.text('2 / 2'), findsOneWidget);
  });

  testWidgets(
    'List retry ignores an old response after selecting another period',
    (tester) async {
      final first = Completer<List<AdminShelterRequest>>();
      var currentReads = 0;
      final repository = FakeAdminShelterRepository()
        ..onLoad = (period) async {
          if (period == AdminShelterRequestPeriod.past) {
            return [rejectedShelter.request];
          }
          if (++currentReads == 1) throw Exception('Offline');
          return first.future;
        };
      await _open(tester, AppRoutes.adminShelters, repository: repository);
      expect(find.text('No pudimos cargar las solicitudes.'), findsOneWidget);
      await tester.tap(find.text('Reintentar'));
      await tester.pump();
      final past = find.text('Solicitudes pasadas');
      await Scrollable.ensureVisible(tester.element(past));
      await tester.tap(past);
      await tester.pumpAndSettle();
      first.complete([pendingShelter.request]);
      await tester.pumpAndSettle();
      expect(_requestTitles(tester), ['Casa Animal']);
    },
  );

  testWidgets('A response from the previous account is discarded', (
    tester,
  ) async {
    final oldRead = Completer<List<AdminShelterRequest>>();
    var reads = 0;
    final auth = FakeAuthRepository.signedIn();
    final repository = FakeAdminShelterRepository()
      ..onLoad = (_) async {
        if (++reads == 1) return oldRead.future;
        return [
          pendingShelter.request.copyWith(name: 'Refugio de la nueva cuenta'),
        ];
      };
    final router = await _open(
      tester,
      AppRoutes.adminShelters,
      auth: auth,
      repository: repository,
      settle: false,
    );
    await tester.pump();
    expect(reads, 1);
    auth.setAccount(
      const AuthAccount(id: 'another-admin', email: 'admin2@example.test'),
    );
    await tester.pumpAndSettle();
    if (router.state.uri.path != AppRoutes.adminShelters) {
      router.go(AppRoutes.adminShelters);
      await tester.pumpAndSettle();
    }
    expect(_requestTitles(tester), ['Refugio de la nueva cuenta']);
    oldRead.complete([pendingShelter.request]);
    await tester.pumpAndSettle();
    expect(_requestTitles(tester), ['Refugio de la nueva cuenta']);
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
        repository: FakeAdminShelterRepository(
          shelters: [
            rejectedShelter.copyWith(
              request: rejectedShelter.request.copyWith(
                id: 'patitas',
                name: 'Casa Patitas',
              ),
            ),
            rejectedShelter.copyWith(
              request: rejectedShelter.request.copyWith(
                id: 'puentes',
                name: 'Refugio Puentes',
              ),
            ),
            rejectedShelter,
          ],
        ),
      );
      await _tap(tester, find.byTooltip('Perfil'));
      expect(find.text('Cambiar a la vista de adopción'), findsOneWidget);
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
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
      expect(find.text('Estado: Rechazada'), findsOneWidget);
      final reason = find.text('Dirección incompleta');
      await Scrollable.ensureVisible(tester.element(reason));
      await tester.pumpAndSettle();
      expect(reason.hitTestable(), findsOneWidget);
      await _tap(tester, find.byType(BackButton));
      expect(tester.state<ScrollableState>(scrollable).position.pixels, offset);
      expect(_selectedPeriod(tester), 'past');
      expect(request.hitTestable(), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }
}

FakeAdminShelterRepository _identityRepository() =>
    FakeAdminShelterRepository(shelters: [pendingIdentityShelter])
      ..identityImages = {
        RepresentativeIdentityDocument.photoWithId: base64Decode(
          'iVBORw0KGgoAAAANSUhEUgAAAAwAAAAICAIAAABChommAAAAEUlEQVR4nGPQqNhCEDGMKgIAhu9/geCxoAoAAAAASUVORK5CYII=',
        ),
        RepresentativeIdentityDocument.officialId: base64Decode(
          'iVBORw0KGgoAAAANSUhEUgAAAAQAAAAMCAIAAADKwItEAAAAEUlEQVR4nGMIqNgCRwyDiwMApJdHQQrsAN0AAAAASUVORK5CYII=',
        ),
      };

Future<void> _waitForIdentityImages(WidgetTester tester) async {
  await tester.pump();
  final heading = find.text('Verificación de identidad');
  final cubit = tester.element(heading).read<AdminIdentityReviewCubit>();
  await _waitForImageWork(
    tester,
    () => cubit.state is AdminIdentityReviewLoading,
  );
  expect(cubit.state, isA<AdminIdentityReviewLoaded>());
}

Future<void> _waitForImageWork(
  WidgetTester tester,
  bool Function() isPending,
) async {
  final timer = Stopwatch()..start();
  while (isPending() && timer.elapsed < const Duration(seconds: 5)) {
    // The engine decodes the image outside the widget test's fake clock.
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 10)),
    );
    await tester.pump();
  }
  await tester.pumpAndSettle();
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
  FakeAdminShelterRepository? repository,
  FakeAuthRepository? auth,
  bool settle = true,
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
    adminShelterRepository: repository,
    auth: auth,
    settle: settle,
    themeMode: themeMode,
    builder: (context, child) => MediaQuery.withClampedTextScaling(
      minScaleFactor: textScale,
      maxScaleFactor: textScale,
      child: child!,
    ),
  );
  return router;
}

Future<void> _tap(WidgetTester tester, Finder finder) async {
  await Scrollable.ensureVisible(tester.element(finder));
  await tester.pumpAndSettle();
  expect(finder.hitTestable(), findsOneWidget);
  await tester.tap(finder);
  await tester.pumpAndSettle();
}
