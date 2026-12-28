import 'dart:async';
import 'dart:ui' show Tristate;

import 'package:appdoptame/common/domain/bolivian_department.dart';
import 'package:appdoptame/config/routing/router.dart';
import 'package:appdoptame/features/auth/domain/account_access.dart';
import 'package:appdoptame/features/shelters/domain/shelter_identity_verification.dart';
import 'package:appdoptame/features/shelters/domain/shelter_registration.dart';
import 'package:appdoptame/features/shelters/presentation/pet_photo_picker.dart';
import 'package:appdoptame/features/shelters/presentation/shelter_identity_screen.dart';
import 'package:appdoptame/features/shelters/domain/shelter_registration_readiness.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'support/complete_profile_form.dart';
import 'support/fake_auth.dart';
import 'support/fake_pet_creation.dart';
import 'support/fake_personal_profile.dart';
import 'support/fake_shelter_identity.dart';
import 'support/fake_shelter_registration.dart';

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));
  testWidgets('Shows completed steps and refreshes readiness on return', (
    tester,
  ) async {
    var readiness = _pending.copyWith(
      shelterPhotosCompleted: false,
      registrationComplete: false,
    );
    var loads = 0;
    await pumpSignedInApp(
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
      _stepSemantics(tester, 'Datos de contacto').label,
      contains('Completado'),
    );
    expect(find.text('Verifica tu identidad'), findsNothing);
    expect(
      _stepSemantics(
        tester,
        'Agrega fotos del refugio',
      ).flagsCollection.isSelected,
      Tristate.isTrue,
    );
    expect(find.text('Completa el registro'), findsOneWidget);
    expect(find.text('Tu refugio está activo'), findsNothing);

    expect(find.text('Comenzar'), findsNothing);
    await tapAction(tester, 'Continuar');
    expect(find.text('Fotos del refugio'), findsOneWidget);
    expect(find.text('Completa tus datos', skipOffstage: false), findsNothing);
    readiness = _pending.copyWith(registrationComplete: true);
    await tester.tap(find.byTooltip('Volver'));
    await tester.pumpAndSettle();

    expect(loads, 2);
    expect(find.byIcon(Icons.check), findsOneWidget);
    expect(find.text('Tu refugio está activo'), findsOneWidget);

    await tapAction(tester, 'Ver estado');
    expect(find.text('Tu refugio está activo'), findsOneWidget);
    expect(find.widgetWithText(FilledButton, 'Continuar'), findsOneWidget);
  });

  testWidgets(
    'A complete registration can open approval without starting verification',
    (tester) async {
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

      await tapAction(tester, 'Ver estado');
      expect(find.text('Tu refugio está activo'), findsOneWidget);
      expect(
        find.textContaining('Ya apareces en el directorio'),
        findsOneWidget,
      );
      expect(find.text('Pendiente: verificar identidad'), findsOneWidget);
      expect(scopes, [null, 'shelter-id']);
      expect(identity.starts, isEmpty);
    },
  );

  testWidgets('Identity under review does not skip incomplete shelter photos', (
    tester,
  ) async {
    await pumpSignedInApp(
      tester,
      initialLocation: _overviewLocation,
      readinessRepository: FakeShelterRegistrationReadinessRepository(
        () async => _pending.copyWith(
          shelterPhotosCompleted: false,
          identityVerified: false,
          identityStatus: ShelterIdentityStatus.pending,
          registrationComplete: false,
        ),
      ),
    );

    expect(find.text('Registra tu refugio'), findsOneWidget);
    expect(find.text('Tu refugio está activo'), findsNothing);
    await tapAction(tester, 'Continuar');
    expect(find.text('Fotos del refugio'), findsOneWidget);
  });

  for (final (status, label) in [
    (ShelterRegistrationStatus.approved, 'Tu refugio está activo'),
    (ShelterRegistrationStatus.rejected, 'Solicitud rechazada'),
  ]) {
    testWidgets('Shows final shelter status ${status.name}', (tester) async {
      await pumpSignedInApp(
        tester,
        initialLocation: _overviewLocation,
        readinessRepository: FakeShelterRegistrationReadinessRepository(
          () async => _pending.copyWith(
            shelterStatus: status,
            identityVerified: false,
            registrationComplete: status == ShelterRegistrationStatus.approved,
          ),
        ),
      );

      expect(find.text(label), findsOneWidget);
      expect(
        find.text('Continuar'),
        status == ShelterRegistrationStatus.approved
            ? findsNothing
            : findsOneWidget,
      );
      if (status == ShelterRegistrationStatus.approved) {
        expect(_stepSemantics(tester, label).label, contains('Completado'));
        expect(find.text('Verifica tu identidad'), findsNothing);
        expect(find.text('Datos de contacto'), findsNothing);
        expect(find.text('Completa los datos del refugio'), findsNothing);
        expect(find.text('Agrega fotos del refugio'), findsNothing);
      } else {
        expect(
          _stepSemantics(
            tester,
            'Datos de contacto',
          ).flagsCollection.isSelected,
          Tristate.none,
        );
      }
    });
  }

  testWidgets('Rejected requests return to shelter data for resubmission', (
    tester,
  ) async {
    await pumpSignedInApp(
      tester,
      initialLocation: _overviewLocation,
      readinessRepository: FakeShelterRegistrationReadinessRepository(
        () async => _pending.copyWith(
          shelterStatus: ShelterRegistrationStatus.rejected,
          shelterPhotosCompleted: false,
          registrationComplete: false,
        ),
      ),
    );
    await tapAction(tester, 'Continuar');
    expect(find.text('Datos del refugio'), findsOneWidget);
  });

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
            : Future.value(_pending.copyWith(registrationComplete: true));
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
    expect(find.text('Tu refugio está activo'), findsOneWidget);
  });

  testWidgets('Submits a pending shelter and opens its full dashboard', (
    tester,
  ) async {
    final identity = FakeShelterIdentityRepository();
    final registration = FakeShelterRegistrationRepository();
    var contactSaved = false;
    final picker = FakePetPhotoPicker(photos: [testPhoto('selected-photo')]);
    final auth = FakeAuthRepository.signedIn()
      ..checkAccess = (_) async => AccountAccess(
        permissions: {if (contactSaved) AccountPermission.manageShelters},
        incompleteShelterId: contactSaved
            ? null
            : registration.registration?.id,
      );
    final router = await pumpSignedInApp(
      tester,
      auth: auth,
      initialLocation: AppRoutes.home,
      photoPicker: picker,
      shelterIdentityRepository: identity,
      shelterRegistrationRepository: registration,
      personalProfileRepository: FakePersonalProfileRepository(
        onSave: (_, profile) async {
          expect(profile.phone, '+59171234567');
          contactSaved = true;
          return profile;
        },
      ),
      readinessRepository: FakeShelterRegistrationReadinessRepository(() async {
        final readiness = await registration.load();
        return readiness.copyWith(
          profileCompleted: contactSaved,
          registrationComplete:
              contactSaved && readiness.shelterPhotosCompleted,
        );
      }),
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
      'Completa los datos del refugio',
      'Agrega fotos del refugio',
      'Datos de contacto',
      'Completa el registro',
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
    expect(find.text('Fotos del refugio'), findsOneWidget);
    await tester.tap(find.widgetWithText(OutlinedButton, 'Subir foto'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Elegir de la galería'));
    await tester.pumpAndSettle();
    await tapAction(tester, 'Continuar');
    expect(find.text('Registra tu refugio'), findsOneWidget);
    await tapAction(tester, 'Continuar');
    expect(find.text('Datos de contacto'), findsOneWidget);
    expect(profileField('Dirección'), findsNothing);
    expect(profileField('Ciudad'), findsNothing);
    expect(find.byType(DropdownButton<BolivianDepartment>), findsNothing);
    expect(
      tester.widget<TextField>(profileField('Número celular')).controller!.text,
      '712-34567',
    );
    expect(registration.phoneLoads, [
      (FakeAuthRepository.testAccount.id, 'shelter-id'),
    ]);
    await enterProfileFields(tester, {
      'Nombre': 'Ana',
      'Primer apellido': 'Pérez',
    });
    await selectProfileBirthDate(tester);
    await tapAction(tester, 'Guardar');
    expect(find.text('Tu refugio está activo'), findsOneWidget);
    expect(identity.starts, isEmpty);

    await _openVerificationInfo(tester);
    await tester.tap(find.widgetWithText(TextButton, 'Verificar identidad'));
    await tester.pumpAndSettle();
    expect(find.text('Sube tus documentos'), findsOneWidget);
    expect(identity.starts, ['shelter-id']);

    await tester.tap(find.byTooltip('Volver'));
    await tester.pumpAndSettle();
    expect(find.text('Tu refugio está activo'), findsOneWidget);
    await tapAction(tester, 'Continuar');
    expect(
      router.routeInformationProvider.value.uri.path,
      AppRoutes.shelterRequests,
    );
    expect(find.text('Solicitudes de adopción'), findsOneWidget);
    final success = find.widgetWithText(
      SnackBar,
      'Tu refugio está activo. Ya puedes publicar mascotas.',
    );
    expect(success, findsOneWidget);
    expect(find.text('Tu refugio está activo'), findsNothing);
    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();
    expect(success, findsNothing);
    expect(find.bySemanticsLabel('Perros'), findsOneWidget);
    expect(picker.picks, [(PetPhotoSource.gallery, 5)]);
  });

  testWidgets(
    'An approved shelter can replace a missing photo and return to its dashboard',
    (tester) async {
      final registration = FakeShelterRegistrationRepository(
        registration: const ShelterRegistration(
          id: 'shelter-id',
          status: ShelterRegistrationStatus.approved,
          details: ShelterRegistrationDetails(
            name: 'Refugio Patitas',
            phone: '+59171234567',
            address: 'Av. Central 12',
            city: 'La Paz',
          ),
        ),
      );
      final picker = FakePetPhotoPicker(photos: [testPhoto('new-cover')]);
      final auth = FakeAuthRepository.signedIn()
        ..checkAccess = (_) async => AccountAccess(
          permissions: {
            if (registration.photos.isNotEmpty)
              AccountPermission.manageShelters,
          },
          incompleteShelterId: registration.photos.isEmpty
              ? 'shelter-id'
              : null,
        );
      final router = await pumpSignedInApp(
        tester,
        auth: auth,
        initialLocation: AppRoutes.shelterRequests,
        shelterRegistrationRepository: registration,
        photoPicker: picker,
        readinessRepository: FakeShelterRegistrationReadinessRepository(
          () async => _pending.copyWith(
            shelterStatus: ShelterRegistrationStatus.approved,
            shelterPhotosCompleted: registration.photos.isNotEmpty,
            registrationComplete: registration.photos.isNotEmpty,
          ),
        ),
      );

      expect(find.text('Registra tu refugio'), findsOneWidget);
      await tapAction(tester, 'Continuar');
      expect(find.text('Fotos del refugio'), findsOneWidget);
      await tester.tap(find.widgetWithText(OutlinedButton, 'Subir foto'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Elegir de la galería'));
      await tester.pumpAndSettle();
      await tapAction(tester, 'Continuar');
      expect(find.text('Tu refugio está activo'), findsOneWidget);
      expect(registration.photos.single.objectKey, 'shelter-id/new-cover.jpg');
      await tapAction(tester, 'Continuar');
      expect(
        router.routeInformationProvider.value.uri.path,
        AppRoutes.shelterRequests,
      );
      expect(find.text('Solicitudes de adopción'), findsOneWidget);
    },
  );

  testWidgets(
    'Approved shelter can verify from Solicitudes and retry uploads',
    (tester) async {
      var failOfficialId = true;
      var failSubmit = true;
      final identity = FakeShelterIdentityRepository()
        ..beforeAttach = (document) async {
          if (document == ShelterIdentityDocument.officialId &&
              failOfficialId) {
            throw TimeoutException('attach');
          }
        }
        ..beforeSubmit = () async {
          if (failSubmit) throw TimeoutException('submit');
        };
      final picker = FakePetPhotoPicker(photos: [testPhoto('selected-photo')]);
      await pumpSignedInApp(
        tester,
        initialLocation: AppRoutes.shelterRequests,
        shelterIdentityRepository: identity,
        photoPicker: picker,
        readinessRepository: FakeShelterRegistrationReadinessRepository(
          () async => _pending.copyWith(
            shelterStatus: ShelterRegistrationStatus.approved,
            registrationComplete: true,
            identityVerified: identity.status == ShelterIdentityStatus.approved,
            identityStatus: identity.status,
          ),
        ),
      );

      expect(find.byType(SnackBar), findsNothing);
      expect(find.text('Tu refugio está activo'), findsNothing);
      final label = find.text('Pendiente: verificar identidad');
      expect(tester.widget<Text>(label).maxLines, 1);
      final verify = find.widgetWithText(TextButton, 'Verificar identidad');
      expect(verify, findsNothing);
      await _openVerificationInfo(tester);
      expect(find.byType(AlertDialog), findsOneWidget);
      expect(find.textContaining('ayudar a que más mascotas'), findsOneWidget);
      await tester.tap(verify);
      await tester.pumpAndSettle();
      expect(find.text('Sube tus documentos'), findsOneWidget);
      expect(identity.starts, ['shelter-id']);
      expect(find.text('Subir archivo'), findsNWidgets(2));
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

      await tapAction(tester, 'Continuar');
      expect(identity.submissions, isEmpty);
      failOfficialId = false;
      await tapAction(tester, 'Reintentar');
      expect(identity.submissions, [('shelter-id', 'attempt-id')]);
      failSubmit = false;
      await tapAction(tester, 'Reintentar');
      expect(identity.attachments, [
        (ShelterIdentityDocument.photoWithId, 'selected-photo'),
        (ShelterIdentityDocument.officialId, 'selected-photo'),
        (ShelterIdentityDocument.officialId, 'selected-photo'),
      ]);
      await tapAction(tester, 'Volver a solicitudes');
      expect(find.text('Solicitudes de adopción'), findsOneWidget);
      expect(find.text('Identidad en revisión'), findsOneWidget);
      expect(find.textContaining('Recibimos tus documentos'), findsNothing);
      await _openVerificationInfo(tester);
      expect(
        find.text('Recibimos tus documentos. Tu identidad está en revisión.'),
        findsOneWidget,
      );
      expect(verify, findsNothing);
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
    expect(find.text('Tu refugio está activo'), findsOneWidget);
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
        expect(find.text('Tu refugio está activo'), findsOneWidget);
        expect(
          find.byType(ShelterIdentityScreen, skipOffstage: false),
          findsNothing,
        );
        expect(identity.submissions, isEmpty);
      },
    );
  }

  testWidgets(
    'Direct verification without a pending shelter can leave the verification screen',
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

    await tapAction(tester, 'Continuar');
    expect(backend.saves.single.phone, '+59171234567');
    expect(backend.saves.single.contactEmail, isNull);
    expect(backend.saves.single.postalCode, '101');
    expect(backend.saves.single.department, BolivianDepartment.potosi);
    expect(find.text('Fotos del refugio'), findsOneWidget);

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
    expect(backend.attachAttempts, ['first', 'second']);
    expect(find.text('Sube tus documentos'), findsNothing);
    expect(find.byTooltip('Quitar foto 5'), findsOneWidget);

    failSecond = false;
    await tapAction(tester, 'Reintentar');
    expect(backend.saves, hasLength(1));
    expect(backend.attachAttempts, ['first', 'second', 'second']);
    expect(backend.photos, hasLength(5));
    expect(
      backend.readinessScopes.whereType<String>(),
      everyElement('shelter-id'),
    );
    expect(find.text('Registra tu refugio'), findsOneWidget);
    await tapAction(tester, 'Continuar');
    expect(find.text('Datos de contacto'), findsOneWidget);
  });

  for (final mode in [ThemeMode.light, ThemeMode.dark]) {
    testWidgets('Shelter routes support enlarged text in ${mode.name}', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(320, 640);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      String? checkedShelter;
      final router = await pumpSignedInApp(
        tester,
        initialLocation:
            '$_verificationLocation/aprobacion?shelterId=shelter-id',
        themeMode: mode,
        readinessRepository: FakeShelterRegistrationReadinessRepository(
          () async => checkedShelter != null
              ? _pending
              : _pending.copyWith(
                  shelterId: null,
                  shelterStatus: null,
                  shelterDataCompleted: false,
                  shelterPhotosCompleted: false,
                  profileCompleted: false,
                  registrationComplete: false,
                ),
          onLoad: (id) => checkedShelter = id,
        ),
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
        ('Tu refugio está activo', 'Continuar'),
        ('Datos de contacto', 'Guardar'),
        ('Registra tu refugio', 'Ver estado'),
      ]) {
        final (title, action) = screen;
        expect(find.text(title), findsOneWidget);
        final button = find.widgetWithText(FilledButton, action);
        await tester.ensureVisible(button);
        await tester.pumpAndSettle();
        expect(button.hitTestable(), findsOneWidget);
        expect(tester.takeException(), isNull);
        if (action != 'Ver estado') {
          await tester.tap(find.byTooltip('Volver'));
          await tester.pumpAndSettle();
        }
      }

      router.goNamed(AppRoutes.shelterDataName);
      await tester.pumpAndSettle();
      expect(find.text('Datos del refugio'), findsOneWidget);
      final continueButton = find.widgetWithText(FilledButton, 'Continuar');
      await tester.ensureVisible(continueButton);
      await tester.pumpAndSettle();
      expect(continueButton.hitTestable(), findsOneWidget);
      expect(tester.takeException(), isNull);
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
  registrationComplete: true,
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

Future<void> _openVerificationInfo(WidgetTester tester) async {
  final info = find.byTooltip('Información sobre la verificación');
  await tester.ensureVisible(info);
  await tester.tap(info);
  await tester.pumpAndSettle();
}
