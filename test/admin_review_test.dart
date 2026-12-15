import 'dart:async';

import 'package:appdoptame/common/widgets/app_tab_bar.dart';
import 'package:appdoptame/common/widgets/blue_section_header.dart';
import 'package:appdoptame/config/routing/router.dart';
import 'package:appdoptame/features/admin/domain/admin_shelter_repository.dart';
import 'package:appdoptame/features/admin/domain/admin_shelter_request.dart';
import 'package:appdoptame/features/auth/domain/auth_account.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import 'support/fake_admin_shelters.dart';
import 'support/fake_auth.dart';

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
    final repository = FakeAdminShelterRepository()
      ..onApprove = (_) => approval.future;
    final router = await _open(
      tester,
      AppRoutes.adminShelters,
      repository: repository,
    );
    await _tap(tester, find.text('Refugio Huellas'));
    expect(find.text('Datos del refugio'), findsOneWidget);
    expect(find.text('huellas@example.test'), findsOneWidget);
    expect(find.text('Calle Huellas, La Paz'), findsOneWidget);
    expect(find.text('Verificación del representante'), findsOneWidget);
    expect(find.text('Aprobada'), findsOneWidget);
    expect(find.byType(Image), findsNothing);

    final button = find.widgetWithText(FilledButton, 'Aprobar');
    await Scrollable.ensureVisible(tester.element(button));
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
        shelters: [
          pendingShelter.copyWith(
            verificationStatus: RepresentativeVerificationStatus.pending,
          ),
        ],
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
