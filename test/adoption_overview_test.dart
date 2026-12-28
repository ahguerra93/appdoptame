import 'dart:async';

import 'package:appdoptame/common/domain/adoption_status.dart';
import 'package:appdoptame/config/routing/router.dart';
import 'package:appdoptame/features/pets/domain/adoption_request_readiness.dart';
import 'package:appdoptame/features/pets/presentation/complete_profile_screen.dart';
import 'package:appdoptame/features/pets/presentation/id_verification_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import 'support/fake_adopter_adoptions.dart';
import 'support/fake_auth.dart';
import 'support/fake_pet_catalog.dart';

final _location = '${AppRoutes.pets}/${catalogBimba.id}/${AppRoutes.adoption}';
const _requestId = FakeAdopterAdoptionRepository.requestId;

void main() {
  testWidgets('opens the profile for an ensured request with missing data', (
    tester,
  ) async {
    final repository = await _open(
      tester,
      (_, _, _) async =>
          _readiness(AdoptionStatus.awaitingVerification)
              .copyWith(profileCompleted: false),
    );

    await _tap(tester, 'Comenzar');
    expect(find.byType(CompleteProfileScreen), findsOneWidget);
    expect(find.byType(IdVerificationScreen), findsNothing);
    expect(repository.readinessLoads, isEmpty);
  });

  testWidgets('resumes the exact draft and refreshes when returning', (
    tester,
  ) async {
    var submitted = false;
    final repository = await _open(
      tester,
      (_, _, _) async => !submitted
          ? _readiness(AdoptionStatus.awaitingVerification)
          : _readiness(
              AdoptionStatus.awaitingVerification,
              identityStatus: AdoptionIdentityStatus.pending,
              submitted: true,
            ),
    );
    expect(repository.ensured.single, (
      accountId: FakeAuthRepository.testAccount.id,
      petId: catalogBimba.id,
    ));
    expect(repository.readinessLoads, isEmpty);

    await _tap(tester, 'Continuar');
    final screen = find.byType(IdVerificationScreen);
    expect(tester.widget<IdVerificationScreen>(screen).requestId, _requestId);
    expect(GoRouterState.of(tester.element(screen)).uri.queryParameters, {
      AppRoutes.adoptionRequestId: _requestId,
    });
    expect(repository.readinessLoads.single.requestId, _requestId);

    submitted = true;
    await _back(tester);
    expect(repository.ensured, hasLength(2));
    expect(repository.ensured.first, repository.ensured.last);
    expect(find.text('En espera de aprobación'), findsOneWidget);
    expect(find.text('Verificación de identidad en revisión'), findsOneWidget);
    await _expectApprovalAndGoHome(tester);
  });

  testWidgets('routes rejected identity documents to correction', (
    tester,
  ) async {
    await _open(
      tester,
      (_, _, _) async => _readiness(
        AdoptionStatus.awaitingVerification,
        identityStatus: AdoptionIdentityStatus.rejected,
        submitted: true,
        reason: 'La foto está borrosa.',
      ),
    );

    expect(find.textContaining('La foto está borrosa.'), findsOneWidget);
    expect(find.text('Verificación de identidad en revisión'), findsNothing);
    await _tap(tester, 'Corregir documentos');
    expect(
      tester
          .widget<IdVerificationScreen>(find.byType(IdVerificationScreen))
          .requestId,
      _requestId,
    );
  });

  for (final (status, label, canReapply) in [
    (AdoptionStatus.pending, 'En espera de la decisión del refugio', false),
    (AdoptionStatus.inProgress, 'Periodo de prueba 🐶❤️', false),
    (AdoptionStatus.completed, 'Adopción completada', false),
    (AdoptionStatus.rejected, 'Solicitud rechazada', true),
    (AdoptionStatus.cancelled, 'Periodo de prueba cancelado', true),
    (AdoptionStatus.closedUnavailable, 'Mascota no disponible', false),
  ]) {
    testWidgets('shows the request outcome for ${status.name}', (tester) async {
      final repository = await _open(
        tester,
        (_, _, _) async => _readiness(
          status,
          identityStatus: AdoptionIdentityStatus.approved,
          submitted: true,
        ),
      );

      expect(find.text(label), findsOneWidget);
      if (status == AdoptionStatus.rejected) {
        expect(find.text('¡Felicidades!'), findsNothing);
        expect(find.text('Completa tus datos 👀'), findsNothing);
        expect(
          find.text('Sube tus documentos y verifica tu identidad ✍️'),
          findsNothing,
        );
      }
      expect(
        find.text('En espera de aprobación'),
        status == AdoptionStatus.pending ? findsOneWidget : findsNothing,
      );
      expect(repository.submissions, isEmpty);
      if (canReapply) {
        await _tap(tester, 'Iniciar nueva solicitud');
        expect(find.byType(CompleteProfileScreen), findsOneWidget);
        await _back(tester);
        expect(repository.ensured, hasLength(2));
        expect(repository.submissions, isEmpty);
        expect(find.text(label), findsOneWidget);
      } else if (status == AdoptionStatus.pending) {
        await _expectApprovalAndGoHome(tester);
      } else {
        expect(find.byType(FilledButton), findsNothing);
      }
    });
  }

  testWidgets('shows the rejection reason without the checklist', (
    tester,
  ) async {
    await _open(
      tester,
      (_, _, _) async =>
          _readiness(AdoptionStatus.rejected)
              .copyWith(rejectionReason: 'Datos incompletos'),
    );
    expect(find.text('Solicitud rechazada'), findsOneWidget);
    expect(find.text('Motivo: Datos incompletos'), findsOneWidget);
    expect(find.text('Completa tus datos 👀'), findsNothing);
    expect(find.text('Iniciar nueva solicitud'), findsOneWidget);
  });

  testWidgets('shows loading and retries a failed lookup', (tester) async {
    final firstLoad = Completer<AdoptionRequestReadiness>();
    var calls = 0;
    final repository = FakeAdopterAdoptionRepository(
      onEnsure: (_, _) async => ++calls == 1
          ? firstLoad.future
          : _readiness(AdoptionStatus.awaitingVerification),
    );
    await pumpSignedInApp(
      tester,
      initialLocation: _location,
      adopterAdoptionRepository: repository,
      settle: false,
    );
    await tester.pump();
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    expect(find.byType(FilledButton), findsNothing);

    firstLoad.completeError(Exception('Offline'));
    await tester.pumpAndSettle();
    expect(
      find.text('No pudimos cargar el progreso de tu solicitud.'),
      findsOneWidget,
    );
    await _tap(tester, 'Reintentar');
    expect(calls, 2);
    expect(find.text('Continuar'), findsOneWidget);
  });
}

AdoptionRequestReadiness _readiness(
  AdoptionStatus status, {
  AdoptionIdentityStatus identityStatus = AdoptionIdentityStatus.draft,
  bool submitted = false,
  String? reason,
}) => AdoptionRequestReadiness(
  profileCompleted: true,
  identitySubmitted: submitted,
  identityVerified: identityStatus == AdoptionIdentityStatus.approved,
  requestId: _requestId,
  requestStatus: status,
  identityStatus: identityStatus,
  identityRejectionReason: reason,
);

Future<FakeAdopterAdoptionRepository> _open(
  WidgetTester tester,
  Future<AdoptionRequestReadiness> Function(String, String, String?) load,
) async {
  final repository = FakeAdopterAdoptionRepository(
    onEnsure: (accountId, petId) => load(accountId, petId, null),
    onLoadReadiness: load,
  );
  await pumpSignedInApp(
    tester,
    initialLocation: _location,
    adopterAdoptionRepository: repository,
  );
  return repository;
}

Future<void> _tap(WidgetTester tester, String label) async {
  final button = find.widgetWithText(FilledButton, label);
  await tester.ensureVisible(button);
  await tester.tap(button);
  await tester.pumpAndSettle();
}

Future<void> _back(WidgetTester tester) async {
  await tester.tap(find.byTooltip('Volver'));
  await tester.pumpAndSettle();
}

Future<void> _expectApprovalAndGoHome(WidgetTester tester) async {
  expect(find.text('Completa tus datos 👀'), findsNothing);
  expect(find.text('Periodo de prueba 🐶❤️'), findsNothing);
  final button = find.widgetWithText(FilledButton, 'Volver a inicio');
  final router = GoRouter.of(tester.element(button));

  await _tap(tester, 'Volver a inicio');
  expect(router.routeInformationProvider.value.uri.path, AppRoutes.home);
}
