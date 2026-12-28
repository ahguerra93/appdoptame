import 'dart:async';

import 'package:appdoptame/common/domain/adoption_status.dart';
import 'package:appdoptame/config/routing/router.dart';
import 'package:appdoptame/features/auth/domain/auth_account.dart';
import 'package:appdoptame/features/pets/domain/adopter_adoption_request.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/fake_adopter_adoptions.dart';
import 'support/fake_auth.dart';

void main() {
  testWidgets('loads active requests on entry and refreshes on branch return', (
    tester,
  ) async {
    _usePhoneSize(tester);
    final first = Completer<AdopterAdoptionPage>();
    final coco = _request('pending', 'Coco', AdoptionStatus.pending);
    final repository = FakeAdopterAdoptionRepository(
      onLoad: (_, _) async => first.isCompleted
          ? _page([
              coco.copyWith(
                status: AdoptionStatus.inProgress,
                approvedAt: DateTime(2020, 1, 9),
                reviewDueAt: DateTime(2020, 1, 24),
              ),
            ])
          : first.future,
    );
    await pumpSignedInApp(
      tester,
      initialLocation: AppRoutes.favorites,
      adopterAdoptionRepository: repository,
    );
    expect(repository.loads, isEmpty);

    await tester.tap(find.text('En proceso'));
    await tester.pump();
    expect(
      find.bySemanticsLabel('Cargando solicitudes de adopción'),
      findsOneWidget,
    );
    expect(repository.loads.single, (
      accountId: FakeAuthRepository.testAccount.id,
      page: 0,
    ));

    final trial = _request('trial', 'Moka', AdoptionStatus.inProgress).copyWith(
      approvedAt: DateTime(2020, 1, 8),
      reviewDueAt: DateTime(2020, 1, 23),
    );
    first.complete(
      _page([
        trial,
        coco,
        _request('verification', 'Luna', AdoptionStatus.awaitingVerification),
      ]),
    );
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('trial')), findsOneWidget);
    expect(find.text('Moka'), findsOneWidget);
    expect(find.text('Periodo de prueba'), findsOneWidget);
    expect(find.text('Solicitud del 07/01/2020'), findsNWidgets(3));
    expect(find.text('Aprobada el 08/01/2020'), findsOneWidget);
    expect(find.text('Fecha límite de revisión: 23/01/2020'), findsOneWidget);
    expect(find.text('En espera de la decisión del refugio'), findsOneWidget);
    expect(find.text('Verificación de identidad pendiente'), findsOneWidget);

    await _tap(tester, find.bySemanticsLabel('Adopta'));
    await _tap(tester, find.bySemanticsLabel('Favoritos'));
    expect(repository.loads.map((read) => read.page), [0, 0]);
    expect(find.text('Moka'), findsNothing);
    expect(find.text('Coco'), findsOneWidget);
    expect(find.text('En espera de la decisión del refugio'), findsNothing);
    expect(find.text('Periodo de prueba'), findsOneWidget);
    expect(find.text('Fecha límite de revisión: 24/01/2020'), findsOneWidget);
  });

  testWidgets(
    'retries failed reads and preserves cards during pull-to-refresh',
    (tester) async {
      _usePhoneSize(tester);
      final refreshed = Completer<AdopterAdoptionPage>();
      final request = _request('moka', 'Moka', AdoptionStatus.pending);
      var reads = 0;
      final repository = FakeAdopterAdoptionRepository(
        onLoad: (_, _) async => switch (reads++) {
          0 => throw Exception('initial read failed'),
          1 => _page([request], hasMore: true),
          2 => throw Exception('next page failed'),
          3 => _page([_request('luna', 'Luna', AdoptionStatus.pending)]),
          4 => refreshed.future,
          _ => _emptyPage,
        },
      );
      await pumpSignedInApp(
        tester,
        initialLocation: AppRoutes.favorites,
        adopterAdoptionRepository: repository,
      );
      await _tap(tester, find.text('En proceso'));
      expect(
        find.text('No pudimos cargar tus solicitudes de adopción.'),
        findsOneWidget,
      );
      await _tap(tester, find.text('Reintentar'));
      await _tap(tester, find.text('Cargar más'));
      expect(
        find.text('No pudimos cargar más solicitudes de adopción.'),
        findsOneWidget,
      );
      expect(find.text('Moka'), findsOneWidget);
      await _tap(tester, find.text('Reintentar'));
      expect(find.text('Moka'), findsOneWidget);
      expect(find.text('Luna'), findsOneWidget);
      expect(find.text('Cargar más'), findsNothing);

      await tester.drag(find.byType(Scrollable), const Offset(0, 350));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
      expect(repository.loads.map((read) => read.page), [0, 0, 1, 1, 0]);
      expect(find.text('Moka'), findsOneWidget);
      expect(find.text('Luna'), findsOneWidget);
      refreshed.completeError(Exception('refresh failed'));
      await tester.pumpAndSettle();
      expect(
        find.text('No pudimos actualizar tus solicitudes de adopción.'),
        findsOneWidget,
      );
      expect(find.text('Moka'), findsOneWidget);
      await _tap(tester, find.text('Reintentar'));
      expect(find.text('No tienes adopciones en proceso.'), findsOneWidget);
    },
  );

  testWidgets('an older page cannot restore requests removed by a refresh', (
    tester,
  ) async {
    _usePhoneSize(tester);
    final nextPage = Completer<AdopterAdoptionPage>();
    final request = _request('moka', 'Moka', AdoptionStatus.pending);
    var firstPageReads = 0;
    final repository = FakeAdopterAdoptionRepository(
      onLoad: (_, page) async {
        if (page == 1) return nextPage.future;
        if (firstPageReads++ == 0) return _page([request], hasMore: true);
        return _emptyPage;
      },
    );
    await pumpSignedInApp(
      tester,
      initialLocation: AppRoutes.favorites,
      adopterAdoptionRepository: repository,
    );
    await _tap(tester, find.text('En proceso'));
    await tester.tap(find.text('Cargar más'));
    await tester.pump();
    expect(
      find.bySemanticsLabel('Cargando más solicitudes de adopción'),
      findsOneWidget,
    );

    await tester.drag(find.byType(Scrollable), const Offset(0, 350));
    await tester.pumpAndSettle();
    expect(find.text('No tienes adopciones en proceso.'), findsOneWidget);
    nextPage.complete(
      _page([_request('coco', 'Coco', AdoptionStatus.pending)]),
    );
    await tester.pumpAndSettle();
    expect(find.text('Coco'), findsNothing);
    expect(find.text('No tienes adopciones en proceso.'), findsOneWidget);
  });

  testWidgets('discards a response from the previous adopter account', (
    tester,
  ) async {
    _usePhoneSize(tester);
    final auth = FakeAuthRepository.signedIn();
    const newAccount = AuthAccount(
      id: 'new-adopter',
      email: 'new@example.test',
    );
    final oldPage = Completer<AdopterAdoptionPage>();
    final repository = FakeAdopterAdoptionRepository(
      onLoad: (accountId, _) async => accountId == newAccount.id
          ? _page([_request('coco', 'Coco', AdoptionStatus.pending)])
          : oldPage.future,
    );
    await pumpSignedInApp(
      tester,
      auth: auth,
      initialLocation: AppRoutes.favorites,
      adopterAdoptionRepository: repository,
    );
    await tester.tap(find.text('En proceso'));
    await tester.pump();
    expect(
      repository.loads.single.accountId,
      FakeAuthRepository.testAccount.id,
    );

    auth.setAccount(newAccount);
    await tester.pumpAndSettle();
    await _tap(tester, find.text('En proceso'));
    expect(repository.loads.last.accountId, newAccount.id);
    expect(find.text('Coco'), findsOneWidget);

    oldPage.complete(_page([_request('moka', 'Moka', AdoptionStatus.pending)]));
    await tester.pumpAndSettle();
    expect(find.text('Moka'), findsNothing);
    expect(find.text('Coco'), findsOneWidget);
  });
}

const _emptyPage = AdopterAdoptionPage(entries: [], hasMore: false);

AdopterAdoptionPage _page(
  List<AdopterAdoptionRequest> entries, {
  bool hasMore = false,
}) => AdopterAdoptionPage(entries: entries, hasMore: hasMore);

AdopterAdoptionRequest _request(
  String id,
  String name,
  AdoptionStatus status,
) => AdopterAdoptionRequest(
  id: id,
  petId: 'dog-$id',
  status: status,
  petName: name,
  createdAt: DateTime(2020, 1, 7),
);

Future<void> _tap(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

void _usePhoneSize(WidgetTester tester) {
  tester.view.physicalSize = const Size(390, 820);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
}
