import 'dart:async';
import 'dart:ui' show Tristate;

import 'package:appdoptame/common/domain/bolivian_department.dart';
import 'package:appdoptame/config/routing/router.dart';
import 'package:appdoptame/features/shelters/domain/shelter_identity_verification.dart';
import 'package:appdoptame/features/shelters/domain/shelter_registration.dart';
import 'package:appdoptame/features/shelters/presentation/pet_photo_picker.dart';
import 'package:appdoptame/features/shelters/presentation/shelter_identity_screen.dart';
import 'package:appdoptame/features/shelters/domain/shelter_registration_readiness.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/complete_profile_form.dart';
import 'support/fake_auth.dart';
import 'support/fake_pet_creation.dart';
import 'support/fake_shelter_identity.dart';
import 'support/fake_shelter_registration.dart';

void main() {
  testWidgets('Shows completed steps and refreshes readiness on return', (
    tester,
  ) async {
    var readiness = _pending.copyWith(shelterPhotosCompleted: false);
    var loads = 0;
    final router = await pumpSignedInApp(
      tester,
      initialLocation: _overviewLocation,
      readinessRepository: FakeShelterRegistrationReadinessRepository(() async {
        loads++;
        return readiness;
      }),
    );

    expect(loads, 1);
    expect(find.byIcon(Icons.check), findsNWidgets(2));
    expect(
      _stepSemantics(tester, 'Completa tu perfil').label,
      contains('Completado'),
    );
    expect(
      _stepSemantics(tester, 'Verifica tu identidad').label,
      contains('Completado'),
    );
    expect(
      _stepSemantics(
        tester,
        'Completa los datos y fotos del refugio',
      ).flagsCollection.isSelected,
      Tristate.isTrue,
    );
    expect(find.text('Espera la aprobación'), findsOneWidget);
    expect(find.text('En espera de aprobación'), findsNothing);

    expect(find.text('Comenzar'), findsNothing);
    await tapAction(tester, 'Continuar');
    expect(find.text('Datos del refugio'), findsOneWidget);
    expect(find.text('Completa tus datos', skipOffstage: false), findsNothing);
    readiness = _pending.copyWith(readyForReview: true);
    await tester.tap(find.byTooltip('Volver'));
    await tester.pumpAndSettle();

    expect(loads, 2);
    expect(find.byIcon(Icons.check), findsNWidgets(3));
    expect(find.text('En espera de aprobación'), findsOneWidget);

    await tapAction(tester, 'Continuar');
    expect(router.routeInformationProvider.value.uri.path, AppRoutes.home);
    expect(find.byKey(const Key('homeShelterTile')), findsOneWidget);
    expect(find.text('Registra tu refugio', skipOffstage: false), findsNothing);
  });

  testWidgets('Continue opens identity verification when it is the next step', (
    tester,
  ) async {
    final identity = FakeShelterIdentityRepository();
    final scopes = <String?>[];
    await pumpSignedInApp(
      tester,
      initialLocation: _overviewLocation,
      readinessRepository: FakeShelterRegistrationReadinessRepository(
        () async => _pending.copyWith(identityVerified: false),
        onLoad: scopes.add,
      ),
      shelterIdentityRepository: identity,
    );

    await tapAction(tester, 'Continuar');
    expect(find.text('Sube tus documentos'), findsOneWidget);
    expect(scopes, [null, 'shelter-id']);
    expect(identity.starts, ['shelter-id']);
    expect(find.text('Completa tus datos', skipOffstage: false), findsNothing);
    expect(find.text('Datos del refugio', skipOffstage: false), findsNothing);

    await tester.tap(find.byTooltip('Volver'));
    await tester.pumpAndSettle();
    expect(find.text('Registra tu refugio'), findsOneWidget);
  });

  testWidgets(
    'Reopening registration with a submitted identity shows approval',
    (tester) async {
      final identity = FakeShelterIdentityRepository();
      final router = await pumpSignedInApp(
        tester,
        initialLocation: _overviewLocation,
        readinessRepository: FakeShelterRegistrationReadinessRepository(
          () async => _pending.copyWith(
            identityVerified: false,
            identityUnderReview: true,
          ),
        ),
        shelterIdentityRepository: identity,
      );

      expect(find.text('En espera de aprobación'), findsOneWidget);
      expect(
        find.textContaining('Ya recibimos tus documentos'),
        findsOneWidget,
      );
      expect(
        find.byType(ShelterIdentityScreen, skipOffstage: false),
        findsNothing,
      );
      expect(identity.starts, isEmpty);

      await tester.tap(find.byTooltip('Volver'));
      await tester.pumpAndSettle();
      expect(router.routeInformationProvider.value.uri.path, AppRoutes.home);
      expect(find.byKey(const Key('homeShelterTile')), findsOneWidget);
    },
  );

  for (final (status, label) in [
    (ShelterRegistrationStatus.approved, 'Refugio aprobado'),
    (ShelterRegistrationStatus.rejected, 'Solicitud rechazada'),
  ]) {
    testWidgets('Shows final shelter status ${status.name}', (tester) async {
      await pumpSignedInApp(
        tester,
        initialLocation: _overviewLocation,
        readinessRepository: FakeShelterRegistrationReadinessRepository(
          () async =>
              _pending.copyWith(shelterStatus: status, identityVerified: false),
        ),
      );

      expect(find.text(label), findsOneWidget);
      expect(find.text('En espera de aprobación'), findsNothing);
      expect(
        _stepSemantics(
          tester,
          'Verifica tu identidad',
        ).flagsCollection.isSelected,
        Tristate.none,
      );
    });
  }

  testWidgets('Shows loading and retries a failed readiness request', (
    tester,
  ) async {
    final response = Completer<ShelterRegistrationReadiness>();
    var loads = 0;
    await pumpSignedInApp(
      tester,
      initialLocation: _overviewLocation,
      settle: false,
      readinessRepository: FakeShelterRegistrationReadinessRepository(() {
        loads++;
        return loads == 1
            ? response.future
            : Future.value(_pending.copyWith(readyForReview: true));
      }),
    );
    await tester.pump();
    expect(find.text('Cargando el progreso de tu registro…'), findsOneWidget);
    expect(find.text('Comenzar'), findsNothing);

    response.completeError(const FormatException('Invalid response'));
    await tester.pumpAndSettle();
    expect(
      find.text('No pudimos cargar el progreso de tu registro.'),
      findsOneWidget,
    );
    await tapAction(tester, 'Reintentar');
    expect(loads, 2);
    expect(find.text('En espera de aprobación'), findsOneWidget);
  });

  testWidgets(
    'Saves the shelter and submits identity before opening approval',
    (tester) async {
      var failOfficialId = true;
      var failSubmit = true;
      final identity = FakeShelterIdentityRepository()
        ..beforeAttach = (document) async {
          if (document == ShelterIdentityDocument.officialId &&
              failOfficialId) {
            throw TimeoutException('upload');
          }
        }
        ..beforeSubmit = () async {
          if (failSubmit) throw TimeoutException('submit');
        };
      final picker = FakePetPhotoPicker(photos: [testPhoto('selected-photo')]);
      await pumpSignedInApp(
        tester,
        initialLocation: AppRoutes.home,
        photoPicker: picker,
        shelterIdentityRepository: identity,
      );

      final shelterTile = find.byKey(const Key('homeShelterTile'));
      final shelterAction = find.descendant(
        of: shelterTile,
        matching: find.text('Ver Más'),
      );
      await tester.ensureVisible(shelterAction);
      await tester.tap(shelterAction);
      await tester.pumpAndSettle();
      expect(find.text('Registra tu refugio'), findsOneWidget);
      expect(find.bySemanticsLabel('Adopta'), findsNothing);

      final steps = [
        'Completa tu perfil',
        'Completa los datos y fotos del refugio',
        'Verifica tu identidad',
        'Espera la aprobación',
      ];
      var previousTop = double.negativeInfinity;
      for (final step in steps) {
        final label = find.text(step);
        expect(label, findsOneWidget);
        final top = tester.getTopLeft(label).dy;
        expect(top, greaterThan(previousTop));
        previousTop = top;
      }

      await tapAction(tester, 'Comenzar');
      expect(find.text('Completa tus datos'), findsOneWidget);
      expect(find.text('Primer apellido'), findsOneWidget);
      expect(find.textContaining('visite mi domicilio'), findsNothing);
      expect(find.byType(EditableText), findsNWidgets(7));

      await enterProfileFields(tester, requiredProfileFields);
      await selectProfileBirthDate(tester);
      await tapAction(tester, 'Guardar');
      expect(find.text('Datos del refugio'), findsOneWidget);
      for (final label in [
        'Nombre del refugio',
        'Número celular',
        'Correo de contacto (opcional)',
        'Dirección',
        'Departamento',
        'Ciudad',
      ]) {
        expect(find.text(label), findsOneWidget);
      }
      expect(find.textContaining('Código postal'), findsNothing);
      expect(find.byType(EditableText), findsNWidgets(5));
      expect(
        tester.getTopLeft(find.byType(DropdownButton<BolivianDepartment>)).dy,
        lessThan(tester.getTopLeft(profileField('Ciudad')).dy),
      );
      await enterProfileFields(tester, _requiredShelterFields);

      await tapAction(tester, 'Continuar');
      expect(find.text('Sube tus documentos'), findsOneWidget);
      expect(
        tester
            .widget<ShelterIdentityScreen>(find.byType(ShelterIdentityScreen))
            .shelterId,
        'shelter-id',
      );
      expect(identity.starts, ['shelter-id']);
      expect(find.text('Subir archivo'), findsNWidgets(2));
      expect(find.text('Foto con ID'), findsOneWidget);
      expect(find.text('Identificación oficial'), findsOneWidget);
      expect(find.text('Comprobante de domicilio'), findsNothing);
      final continueButton = find.widgetWithText(FilledButton, 'Continuar');
      expect(tester.widget<FilledButton>(continueButton).onPressed, isNull);
      await pickIdentityPhoto(
        tester,
        ShelterIdentityDocument.photoWithId,
        source: PetPhotoSource.camera,
      );
      expect(tester.widget<FilledButton>(continueButton).onPressed, isNull);
      await pickIdentityPhoto(tester, ShelterIdentityDocument.officialId);
      expect(picker.picks, [
        (PetPhotoSource.camera, 1),
        (PetPhotoSource.gallery, 1),
      ]);
      expect(identity.attachments, isEmpty);

      await tapAction(tester, 'Continuar');
      expect(identity.submissions, isEmpty);
      expect(find.text('En espera de aprobación'), findsNothing);
      failOfficialId = false;
      await tapAction(tester, 'Reintentar');
      expect(identity.submissions, [('shelter-id', 'attempt-id')]);
      expect(find.text('En espera de aprobación'), findsNothing);
      failSubmit = false;
      await tapAction(tester, 'Reintentar');
      expect(identity.attachments, [
        (ShelterIdentityDocument.photoWithId, 'selected-photo'),
        (ShelterIdentityDocument.officialId, 'selected-photo'),
        (ShelterIdentityDocument.officialId, 'selected-photo'),
      ]);
      expect(
        identity.submissions,
        List.filled(2, ('shelter-id', 'attempt-id')),
      );
      expect(find.text('En espera de aprobación'), findsOneWidget);
      expect(
        find.textContaining('Ya recibimos tus documentos'),
        findsOneWidget,
      );
      expect(
        find.byType(ShelterIdentityScreen, skipOffstage: false),
        findsNothing,
      );
      await tester.tap(find.byTooltip('Volver'));
      await tester.pumpAndSettle();
      expect(find.text('Completa tus datos'), findsOneWidget);
      expect(find.text('Datos del refugio', skipOffstage: false), findsNothing);
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(find.text('Registra tu refugio'), findsOneWidget);
      await tester.tap(find.byTooltip('Volver'));
      await tester.pumpAndSettle();
      expect(shelterTile, findsOneWidget);
    },
  );

  testWidgets('Direct verification restores a saved document', (tester) async {
    final identity = FakeShelterIdentityRepository(
      documents: {ShelterIdentityDocument.photoWithId},
    );
    await pumpSignedInApp(
      tester,
      initialLocation: _verificationLocation,
      readinessRepository: FakeShelterRegistrationReadinessRepository(
        () async => _pending,
      ),
      shelterIdentityRepository: identity,
      photoPicker: FakePetPhotoPicker(photos: [testPhoto('official-id')]),
    );

    expect(identity.starts, ['shelter-id']);
    expect(find.text('Archivo guardado'), findsOneWidget);
    expect(find.text('Subir archivo'), findsOneWidget);
    await pickIdentityPhoto(tester, ShelterIdentityDocument.officialId);
    await tapAction(tester, 'Continuar');
    expect(identity.attachments, [
      (ShelterIdentityDocument.officialId, 'official-id'),
    ]);
    expect(find.text('En espera de aprobación'), findsOneWidget);
  });

  for (final status in [
    ShelterIdentityStatus.pending,
    ShelterIdentityStatus.approved,
  ]) {
    testWidgets(
      'Direct verification opens approval for an existing ${status.name} attempt',
      (tester) async {
        final identity = FakeShelterIdentityRepository(status: status);
        await pumpSignedInApp(
          tester,
          initialLocation: _verificationLocation,
          readinessRepository: FakeShelterRegistrationReadinessRepository(
            () async => _pending,
          ),
          shelterIdentityRepository: identity,
        );
        expect(find.text('En espera de aprobación'), findsOneWidget);
        expect(
          find.byType(ShelterIdentityScreen, skipOffstage: false),
          findsNothing,
        );
        expect(identity.submissions, isEmpty);
      },
    );
  }

  testWidgets(
    'Direct verification without a pending shelter can return to registration',
    (tester) async {
      final identity = FakeShelterIdentityRepository();
      await pumpSignedInApp(
        tester,
        initialLocation: _verificationLocation,
        shelterIdentityRepository: identity,
      );
      expect(identity.starts, isEmpty);
      await tapAction(tester, 'Volver al registro');
      expect(find.text('Registra tu refugio'), findsOneWidget);
    },
  );

  testWidgets('stages photos like Add Pet and retries only the failed upload', (
    tester,
  ) async {
    final picker = FakePetPhotoPicker(
      photos: [
        testPhoto('first'),
        testPhoto('second'),
        testPhoto('does-not-fit'),
      ],
    );
    var failSecond = true;
    final backend =
        FakeShelterRegistrationRepository(
            registration: const ShelterRegistration(
              id: 'shelter-id',
              status: ShelterRegistrationStatus.pending,
              details: ShelterRegistrationDetails(
                name: 'Huellitas',
                phone: '+12025550101',
                address: 'Av. Central',
                city: 'La Paz',
                postalCode: '101',
              ),
            ),
            photos: [
              for (var index = 0; index < 3; index++)
                ShelterRegistrationPhoto(
                  objectKey: 'shelter-id/saved-$index.jpg',
                  position: index,
                ),
            ],
          )
          ..beforeAttach = (photo) async {
            if (photo.id == 'second' && failSecond) {
              throw TimeoutException('upload');
            }
          };
    await pumpSignedInApp(
      tester,
      initialLocation: '$_overviewLocation/completar-perfil/datos-del-refugio',
      photoPicker: picker,
      shelterRegistrationRepository: backend,
    );

    final cellphone = profileField('Número celular');
    final email = profileField('Correo de contacto (opcional)');
    expect(
      tester.getTopLeft(cellphone).dy,
      lessThan(tester.getTopLeft(email).dy),
    );
    expect(
      tester.widget<TextField>(cellphone).controller!.text,
      '+12025550101',
    );

    final replace = find.text('Cambiar número celular');
    await tester.ensureVisible(replace);
    await tester.tap(replace);
    await tester.pumpAndSettle();
    await enterProfileFields(tester, {'Número celular': '+59171234567'});
    expect(tester.widget<TextField>(cellphone).controller!.text, '712-34567');

    final dropdown = find.byType(DropdownButton<BolivianDepartment>);
    await tester.ensureVisible(dropdown);
    await tester.tap(dropdown);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Potosí').last);
    await tester.pumpAndSettle();

    final pick = find.widgetWithText(OutlinedButton, 'Subir foto');
    await tester.ensureVisible(pick);
    await tester.tap(pick);
    await tester.pumpAndSettle();
    expect(find.text('Tomar foto'), findsOneWidget);
    await tester.tap(find.text('Elegir de la galería'));
    await tester.pumpAndSettle();
    expect(picker.picks, [(PetPhotoSource.gallery, 2)]);
    expect(find.byTooltip('Quitar foto 5'), findsOneWidget);
    expect(tester.widget<OutlinedButton>(pick).onPressed, isNull);
    expect(find.text('Portada'), findsOneWidget);
    expect(backend.attachAttempts, isEmpty);

    await tapAction(tester, 'Continuar');
    expect(backend.saves.single.phone, '+59171234567');
    expect(backend.saves.single.contactEmail, isNull);
    expect(backend.saves.single.postalCode, '101');
    expect(backend.saves.single.department, BolivianDepartment.potosi);
    expect(backend.attachAttempts, ['first', 'second']);
    expect(find.text('Sube tus documentos'), findsNothing);
    expect(find.byTooltip('Quitar foto 5'), findsOneWidget);
    expect(tester.widget<TextField>(cellphone).enabled, isFalse);

    failSecond = false;
    await tapAction(tester, 'Reintentar');
    expect(backend.saves, hasLength(1));
    expect(backend.attachAttempts, ['first', 'second', 'second']);
    expect(backend.photos, hasLength(5));
    expect(backend.readinessScopes, everyElement('shelter-id'));
    expect(find.text('Sube tus documentos'), findsOneWidget);
    expect(find.text('Datos del refugio', skipOffstage: false), findsNothing);

    await tester.tap(find.byTooltip('Volver'));
    await tester.pumpAndSettle();
    expect(find.text('Completa tus datos'), findsOneWidget);
  });

  for (final mode in [ThemeMode.light, ThemeMode.dark]) {
    testWidgets('Shelter routes support enlarged text in ${mode.name}', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(320, 640);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final router = await pumpSignedInApp(
        tester,
        initialLocation:
            '/inicio/refugio/completar-perfil/datos-del-refugio/'
            'verificar-identidad/aprobacion',
        themeMode: mode,
        shelterIdentityRepository: FakeShelterIdentityRepository(
          status: ShelterIdentityStatus.pending,
        ),
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context)
              .copyWith(textScaler: const TextScaler.linear(1.6)),
          child: child!,
        ),
      );

      for (final screen in <(String, String)>[
        ('En espera de aprobación', 'Volver a inicio'),
        ('Completa tus datos', 'Guardar'),
        ('Registra tu refugio', 'Comenzar'),
      ]) {
        final (title, action) = screen;
        expect(find.text(title), findsOneWidget);
        final button = find.widgetWithText(FilledButton, action);
        await tester.ensureVisible(button);
        await tester.pumpAndSettle();
        expect(button.hitTestable(), findsOneWidget);
        expect(tester.takeException(), isNull);
        if (action != 'Comenzar') {
          await tester.tap(find.byTooltip('Volver'));
          await tester.pumpAndSettle();
        }
      }

      await tapAction(tester, 'Comenzar');
      await enterProfileFields(tester, requiredProfileFields);
      await selectProfileBirthDate(tester);
      await tapAction(tester, 'Guardar');
      expect(find.text('Datos del refugio'), findsOneWidget);
      final continueButton = find.widgetWithText(FilledButton, 'Continuar');
      await tester.ensureVisible(continueButton);
      await tester.pumpAndSettle();
      expect(continueButton.hitTestable(), findsOneWidget);
      expect(tester.takeException(), isNull);
      await enterProfileFields(tester, _requiredShelterFields);
      await tapAction(tester, 'Continuar');
      expect(find.text('En espera de aprobación'), findsOneWidget);
      await tapAction(tester, 'Volver a inicio');
      expect(router.routeInformationProvider.value.uri.path, AppRoutes.home);
      expect(find.byKey(const Key('homeShelterTile')), findsOneWidget);
    });
  }
}

const _requiredShelterFields = {
  'Nombre del refugio': 'Refugio Patitas',
  'Número celular': '+59171234567',
  'Dirección': 'Av. Central 12',
  'Ciudad': 'La Paz',
};

const _overviewLocation = '${AppRoutes.home}/${AppRoutes.shelter}';
const _verificationLocation =
    '$_overviewLocation/${AppRoutes.completeProfile}/'
    '${AppRoutes.shelterData}/${AppRoutes.idVerification}';

const _pending = ShelterRegistrationReadiness(
  shelterId: 'shelter-id',
  shelterStatus: ShelterRegistrationStatus.pending,
  profileCompleted: true,
  shelterDataCompleted: true,
  shelterPhotosCompleted: true,
  identityVerified: true,
  readyForReview: false,
);

SemanticsData _stepSemantics(WidgetTester tester, String label) => tester
    .getSemantics(find.bySemanticsLabel(RegExp(RegExp.escape(label))))
    .getSemanticsData();

Future<void> tapAction(WidgetTester tester, String label) async {
  final button = find.widgetWithText(FilledButton, label);
  await tester.ensureVisible(button);
  await tester.pumpAndSettle();
  await tester.tap(button);
  await tester.pumpAndSettle();
}

Future<void> pickIdentityPhoto(
  WidgetTester tester,
  ShelterIdentityDocument document, {
  PetPhotoSource source = PetPhotoSource.gallery,
}) async {
  final button = find.byKey(ValueKey(document));
  await tester.ensureVisible(button);
  await tester.tap(button);
  await tester.pumpAndSettle();
  expect(find.text('Tomar foto'), findsOneWidget);
  expect(find.text('Elegir de la galería'), findsOneWidget);
  await tester.tap(
    find.text(switch (source) {
      PetPhotoSource.camera => 'Tomar foto',
      PetPhotoSource.gallery => 'Elegir de la galería',
    }),
  );
  await tester.pumpAndSettle();
}
