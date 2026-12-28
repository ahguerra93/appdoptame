import 'package:appdoptame/common/domain/adoption_status.dart';
import 'package:appdoptame/config/routing/router.dart';
import 'package:appdoptame/features/pets/domain/adoption_identity_verification.dart';
import 'package:appdoptame/features/pets/domain/adoption_request_readiness.dart';
import 'package:appdoptame/features/pets/presentation/adoption_overview_screen.dart';
import 'package:appdoptame/features/pets/presentation/complete_profile_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/fake_adopter_adoptions.dart';
import 'support/fake_adoption_identity.dart';
import 'support/fake_auth.dart';
import 'support/fake_pet_catalog.dart';
import 'support/fake_pet_creation.dart';

const _requestId = FakeAdopterAdoptionRepository.requestId;
const _selfie = AdoptionIdentityDocument.photoWithId;
const _id = AdoptionIdentityDocument.officialId;
final _overview = '${AppRoutes.pets}/${catalogBimba.id}/${AppRoutes.adoption}';
final _verification =
    '$_overview/${AppRoutes.completeProfile}/${AppRoutes.idVerification}'
    '?${AppRoutes.adoptionRequestId}=$_requestId';

void main() {
  testWidgets(
    'submits two photos, retries partial upload, and refreshes overview',
    (tester) async {
      var failed = false;
      var submitted = false;
      final repository = FakeAdoptionIdentityRepository(
        onAttach: (document) async {
          if (document == _id && !failed) {
            failed = true;
            throw Exception('Offline');
          }
        },
        onSubmit: () async {
          submitted = true;
          return const AdoptionIdentityAttempt(
            FakeAdoptionIdentityRepository.attemptId,
            AdoptionIdentityStatus.pending,
          );
        },
      );
      AdoptionRequestReadiness progress() => _readiness(
        submitted
            ? AdoptionIdentityStatus.pending
            : AdoptionIdentityStatus.draft,
      );
      final readiness = FakeAdopterAdoptionRepository(
        onEnsure: (_, _) async => progress(),
        onLoadReadiness: (_, _, _) async => progress(),
      );
      final picker = FakePetPhotoPicker(photos: [testPhoto('synthetic-photo')]);
      await pumpSignedInApp(
        tester,
        initialLocation: _overview,
        adopterAdoptionRepository: readiness,
        adoptionIdentityRepository: repository,
        photoPicker: picker,
      );

      await _tap(tester, find.widgetWithText(FilledButton, 'Continuar'));
      expect(repository.starts.single, (
        accountId: FakeAuthRepository.testAccount.id,
        petId: catalogBimba.id,
        requestId: _requestId,
      ));
      expect(find.text('Foto con ID'), findsOneWidget);
      expect(find.text('Identificación oficial'), findsOneWidget);
      expect(find.text('Subir archivo'), findsNWidgets(2));
      final submit = find.widgetWithText(FilledButton, 'Continuar');
      expect(tester.widget<FilledButton>(submit).onPressed, isNull);

      await _pick(tester, _selfie);
      expect(tester.widget<FilledButton>(submit).onPressed, isNull);
      expect(find.text('Cambiar foto'), findsOneWidget);

      await _pick(tester, _id);
      await _tap(tester, submit);
      expect(repository.attachments, [_selfie, _id]);
      expect(repository.submissions, isEmpty);
      expect(find.text('Archivo guardado'), findsOneWidget);

      await _tap(tester, find.widgetWithText(FilledButton, 'Reintentar'));
      expect(repository.attachments, [_selfie, _id, _id]);
      expect(repository.submissions, [
        FakeAdoptionIdentityRepository.attemptId,
      ]);
      expect(find.byType(AdoptionOverviewScreen), findsOneWidget);
      expect(
        find.text('Verificación de identidad en revisión'),
        findsOneWidget,
      );
      expect(find.text('En espera de aprobación'), findsOneWidget);
      expect(readiness.ensured, hasLength(2));
      expect(readiness.readinessLoads, hasLength(3));
    },
  );

  testWidgets(
    'requires a complete profile before opening a draft from a deep link',
    (tester) async {
      final repository = FakeAdoptionIdentityRepository();
      await _open(
        tester,
        repository,
        _readiness(AdoptionIdentityStatus.draft)
            .copyWith(profileCompleted: false),
      );

      expect(repository.starts, isEmpty);
      expect(find.text('Subir archivo'), findsNothing);
      await _tap(
        tester,
        find.widgetWithText(FilledButton, 'Completa tus datos'),
      );
      expect(find.byType(CompleteProfileScreen), findsOneWidget);
      expect(repository.starts, isEmpty);
    },
  );

  testWidgets('resumes an already saved document and locks its slot', (
    tester,
  ) async {
    final repository = FakeAdoptionIdentityRepository(
      onStart: (_) async => const AdoptionIdentityAttempt(
        FakeAdoptionIdentityRepository.attemptId,
        AdoptionIdentityStatus.draft,
        saved: {_selfie},
      ),
    );
    await _open(tester, repository, _readiness(AdoptionIdentityStatus.draft));

    expect(find.text('Archivo guardado'), findsOneWidget);
    expect(find.byKey(const ValueKey(_selfie)), findsNothing);
    expect(find.byKey(const ValueKey(_id)), findsOneWidget);
    expect(
      tester
          .widget<FilledButton>(find.widgetWithText(FilledButton, 'Continuar'))
          .onPressed,
      isNull,
    );
  });

  testWidgets('requires explicit correction before starting a new attempt', (
    tester,
  ) async {
    final repository = FakeAdoptionIdentityRepository();
    await _open(
      tester,
      repository,
      _readiness(AdoptionIdentityStatus.rejected),
    );

    expect(find.text('La identificación está borrosa.'), findsOneWidget);
    expect(find.text('Subir archivo'), findsNothing);
    expect(repository.starts, isEmpty);
    await _tap(
      tester,
      find.widgetWithText(FilledButton, 'Corregir documentos'),
    );
    expect(repository.starts.single.requestId, _requestId);
    expect(find.text('Subir archivo'), findsNWidgets(2));
  });

  for (final requestId in [null, 'different-request']) {
    testWidgets(
      'blocks capture when readiness returns ${requestId ?? 'no request'}',
      (tester) async {
        final repository = FakeAdoptionIdentityRepository();
        await _open(
          tester,
          repository,
          _readiness(AdoptionIdentityStatus.draft)
              .copyWith(requestId: requestId),
        );

        expect(
          find.text('Esta solicitud de adopción no está disponible.'),
          findsOneWidget,
        );
        expect(find.text('Subir archivo'), findsNothing);
        expect(repository.starts, isEmpty);
      },
    );
  }

  for (final status in [
    AdoptionIdentityStatus.pending,
    AdoptionIdentityStatus.approved,
  ]) {
    testWidgets('offers status instead of capture for ${status.name}', (
      tester,
    ) async {
      final repository = FakeAdoptionIdentityRepository();
      await _open(tester, repository, _readiness(status));

      expect(find.text('Ver estado'), findsOneWidget);
      expect(find.text('Subir archivo'), findsNothing);
      expect(repository.starts, isEmpty);
      if (status == AdoptionIdentityStatus.pending) {
        expect(
          find.textContaining('Tu identidad está en revisión'),
          findsOneWidget,
        );
      }
    });
  }
}

AdoptionRequestReadiness _readiness(AdoptionIdentityStatus status) =>
    AdoptionRequestReadiness(
      profileCompleted: true,
      requestId: _requestId,
      requestStatus: status == AdoptionIdentityStatus.approved
          ? AdoptionStatus.pending
          : AdoptionStatus.awaitingVerification,
      identityStatus: status,
      identitySubmitted: status != AdoptionIdentityStatus.draft,
      identityVerified: status == AdoptionIdentityStatus.approved,
      identityRejectionReason: status == AdoptionIdentityStatus.rejected
          ? 'La identificación está borrosa.'
          : null,
    );

Future<void> _open(
  WidgetTester tester,
  FakeAdoptionIdentityRepository repository,
  AdoptionRequestReadiness readiness,
) async {
  await pumpSignedInApp(
    tester,
    initialLocation: _verification,
    adoptionIdentityRepository: repository,
    adopterAdoptionRepository: FakeAdopterAdoptionRepository(
      onLoadReadiness: (_, _, _) async => readiness,
    ),
  );
}

Future<void> _pick(
  WidgetTester tester,
  AdoptionIdentityDocument document,
) async {
  await _tap(tester, find.byKey(ValueKey(document)));
  await _tap(tester, find.text('Tomar foto'));
}

Future<void> _tap(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.tap(finder);
  await tester.pumpAndSettle();
}
