import 'dart:async';

import 'package:appdoptame/config/routing/router.dart';
import 'package:appdoptame/features/auth/domain/auth_account.dart';
import 'package:appdoptame/features/pets/domain/bolivian_department.dart';
import 'package:appdoptame/features/pets/domain/personal_profile.dart';
import 'package:appdoptame/features/pets/domain/personal_profile_use_cases.dart';
import 'package:appdoptame/features/pets/presentation/id_verification_screen.dart';
import 'package:appdoptame/features/shelters/domain/shelter_registration.dart';
import 'package:appdoptame/features/shelters/domain/shelter_registration_readiness.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import 'support/complete_profile_form.dart';
import 'support/fake_adopter_adoptions.dart';
import 'support/fake_auth.dart';
import 'support/fake_personal_profile.dart';
import 'support/fake_pet_catalog.dart';
import 'support/fake_shelter_registration.dart';

final _adoptionProfile =
    '${AppRoutes.pets}/${catalogBimba.id}/${AppRoutes.adoption}/'
    '${AppRoutes.completeProfile}';
const _shelterProfile =
    '${AppRoutes.home}/${AppRoutes.shelter}/${AppRoutes.completeProfile}';

void main() {
  testWidgets(
    'validates both formats and submits normalized profile and consent',
    (tester) async {
      final saves = <PersonalProfile>[];
      final consents = <bool>[];
      await pumpSignedInApp(
        tester,
        initialLocation: _adoptionProfile,
        personalProfileRepository: FakePersonalProfileRepository(
          onSave: (accountId, profile) async {
            expect(accountId, FakeAuthRepository.testAccount.id);
            saves.add(profile);
            return profile;
          },
        ),
        adopterAdoptionRepository: FakeAdopterAdoptionRepository(
          onSubmit: (accountId, petId, consent) async {
            expect(accountId, FakeAuthRepository.testAccount.id);
            expect(petId, catalogBimba.id);
            expect(saves, hasLength(1));
            consents.add(consent);
            return FakeAdopterAdoptionRepository.requestId;
          },
        ),
      );

      await _tap(tester, 'Guardar');
      expect(find.text('Completa este campo.'), findsNWidgets(5));
      expect(saves, isEmpty);
      expect(consents, isEmpty);

      await enterProfileFields(tester, {
        ...requiredProfileFields,
        'Número celular': '21234567',
      });
      final birthDate = await selectProfileBirthDate(tester);
      await _tap(tester, 'Guardar');
      expect(
        find.textContaining('Ingresa un celular boliviano de 8 dígitos'),
        findsOneWidget,
      );
      expect(saves, isEmpty);

      await enterProfileFields(tester, {
        'Nombre': ' Ana ',
        'Primer apellido': ' Pérez ',
        'Segundo apellido': '  ',
        'Número celular': ' +591 (7123)-4567 ',
        'Dirección': ' Av. Central 12 ',
        'Ciudad': ' La Paz ',
      });
      final phone = tester.widget<TextField>(profileField('Número celular'));
      expect(
        '${phone.decoration!.prefixText}${phone.controller!.text}',
        '+591-712-34567',
      );
      await _selectDepartment(tester, 'La Paz');
      final checkbox = find.byType(CheckboxListTile);
      await tester.ensureVisible(checkbox);
      expect(tester.widget<CheckboxListTile>(checkbox).value, isFalse);
      await tester.tap(checkbox);
      await tester.pumpAndSettle();
      await _tap(tester, 'Guardar');

      expect(
        saves.single,
        completedPersonalProfile.copyWith(
          secondSurname: null,
          birthDate: birthDate,
        ),
      );
      expect(consents.single, isTrue);
      final verification = find.byType(IdVerificationScreen);
      expect(
        GoRouterState.of(tester.element(verification)).uri.queryParameters,
        {AppRoutes.adoptionRequestId: FakeAdopterAdoptionRepository.requestId},
      );
      expect(
        tester.widget<IdVerificationScreen>(verification).requestId,
        FakeAdopterAdoptionRepository.requestId,
      );
    },
  );

  testWidgets('loads and retries saving shelter contact details', (
    tester,
  ) async {
    var loads = 0;
    final saves = <PersonalProfile>[];
    final pending = Completer<PersonalProfile?>();
    await pumpSignedInApp(
      tester,
      initialLocation: _shelterProfile,
      personalProfileRepository: FakePersonalProfileRepository(
        onLoad: (_) async {
          if (++loads == 1) throw PersonalProfileFailure.unavailable;
          return completedPersonalProfile;
        },
        onSave: (_, profile) async {
          saves.add(profile);
          return saves.length == 1 ? pending.future : profile;
        },
      ),
      adopterAdoptionRepository: FakeAdopterAdoptionRepository(
        onSubmit: (_, _, _) => throw StateError('Shelter must not apply'),
      ),
    );

    expect(find.text('No pudimos cargar tus datos.'), findsOneWidget);
    await tester.tap(find.widgetWithText(OutlinedButton, 'Reintentar'));
    await tester.pumpAndSettle();
    expect(_fieldValue(tester, 'Segundo apellido'), 'López');
    expect(_fieldValue(tester, 'Fecha de nacimiento'), '29/02/1996');
    expect(profileField('Dirección'), findsNothing);
    expect(profileField('Ciudad'), findsNothing);
    expect(_departmentDropdown, findsNothing);
    expect(find.text('Código postal'), findsNothing);
    final birthDate = profileField('Fecha de nacimiento');
    await tester.ensureVisible(birthDate);
    expect(tester.widget<TextField>(birthDate).readOnly, isTrue);
    await tester.tap(birthDate);
    await tester.pumpAndSettle();
    final picker = tester.widget<DatePickerDialog>(
      find.byType(DatePickerDialog),
    );
    expect(picker.initialDate, DateTime(1996, 2, 29));
    expect(picker.initialCalendarMode, DatePickerMode.year);
    expect(picker.lastDate, DateUtils.dateOnly(DateTime.now()));
    final pickerContext = tester.element(find.byType(CalendarDatePicker));
    expect(Localizations.localeOf(pickerContext), const Locale('es', 'BO'));
    await tester.tap(
      find.text(MaterialLocalizations.of(pickerContext).cancelButtonLabel),
    );
    await tester.pumpAndSettle();
    expect(_fieldValue(tester, 'Fecha de nacimiento'), '29/02/1996');
    expect(find.byType(CheckboxListTile), findsNothing);
    await enterProfileFields(tester, {'Nombre': ' Lucía '});

    final save = find.widgetWithText(FilledButton, 'Guardar');
    await tester.ensureVisible(save);
    await tester.tap(save);
    await tester.tap(save);
    await tester.pumpAndSettle();
    final saving = find.widgetWithText(FilledButton, 'Guardando…');
    expect(tester.widget<FilledButton>(saving).onPressed, isNull);
    expect(saves, hasLength(1));
    expect(find.text('Datos del refugio'), findsNothing);

    pending.complete(null);
    await tester.pumpAndSettle();
    expect(
      find.text('No pudimos guardar tus datos. Inténtalo de nuevo.'),
      findsOneWidget,
    );
    expect(_fieldValue(tester, 'Nombre'), ' Lucía ');
    await _tap(tester, 'Reintentar');

    expect(saves, hasLength(2));
    expect(saves.first, saves.last);
    expect(saves.last.firstName, 'Lucía');
    expect(saves.last.city, isNull);
    expect(saves.last.department, isNull);
    expect(find.text('Datos del refugio'), findsOneWidget);
  });

  testWidgets('retry after adoption failure preserves the draft and resumes', (
    tester,
  ) async {
    var saves = 0;
    final consents = <bool>[];
    await pumpSignedInApp(
      tester,
      initialLocation: _adoptionProfile,
      personalProfileRepository: FakePersonalProfileRepository(
        onLoad: (_) async => completedPersonalProfile,
        onSave: (_, draft) async {
          saves++;
          expect(draft.firstName, 'Lucía');
          return draft;
        },
      ),
      adopterAdoptionRepository: FakeAdopterAdoptionRepository(
        onSubmit: (_, _, consent) async {
          consents.add(consent);
          if (consents.length == 1) {
            throw const FormatException('Response interrupted');
          }
          return FakeAdopterAdoptionRepository.requestId;
        },
      ),
    );

    await enterProfileFields(tester, {'Nombre': 'Lucía'});
    await _tap(tester, 'Guardar');
    expect(find.byType(IdVerificationScreen), findsNothing);
    expect(find.textContaining('Guardamos tus datos'), findsOneWidget);
    expect(_fieldValue(tester, 'Nombre'), 'Lucía');
    await _tap(tester, 'Reintentar');

    expect(consents, [false, false]);
    expect(saves, 2);
    expect(find.byType(IdVerificationScreen), findsOneWidget);
  });

  testWidgets('shows a field error for each incomplete location pair', (
    tester,
  ) async {
    final saves = <PersonalProfile>[];
    await pumpSignedInApp(
      tester,
      initialLocation: _adoptionProfile,
      personalProfileRepository: FakePersonalProfileRepository(
        onLoad: (_) async =>
            completedPersonalProfile.copyWith(department: null),
        onSave: (_, draft) async {
          saves.add(draft);
          return draft;
        },
      ),
    );
    await _tap(tester, 'Guardar');
    expect(
      find.text('Selecciona el departamento o deja ambos campos vacíos.'),
      findsOneWidget,
    );
    expect(saves, isEmpty);

    await _selectDepartment(tester, 'Potosí');
    await enterProfileFields(tester, {'Ciudad': '   '});
    await _tap(tester, 'Guardar');
    expect(
      find.text('Ingresa la ciudad o deja ambos campos vacíos.'),
      findsOneWidget,
    );
    expect(saves, isEmpty);

    await enterProfileFields(tester, {'Ciudad': ' Potosí '});
    await _tap(tester, 'Guardar');
    expect(saves.single.city, 'Potosí');
    expect(saves.single.department, BolivianDepartment.potosi);
  });

  testWidgets('keeps a previously saved foreign number until it is replaced', (
    tester,
  ) async {
    const foreignPhone = '+14155552671';
    final saves = <PersonalProfile>[];
    final registration = FakeShelterRegistrationRepository(
      registration: const ShelterRegistration(
        id: 'shelter-id',
        status: ShelterRegistrationStatus.pending,
        details: ShelterRegistrationDetails(
          name: 'Refugio Patitas',
          phone: '+59161234567',
          address: 'Av. Central 12',
          city: 'La Paz',
        ),
      ),
    );
    await pumpSignedInApp(
      tester,
      initialLocation: '$_shelterProfile?shelterId=shelter-id',
      shelterRegistrationRepository: registration,
      personalProfileRepository: FakePersonalProfileRepository(
        onLoad: (_) async =>
            completedPersonalProfile.copyWith(phone: foreignPhone),
        onSave: (_, draft) async {
          saves.add(draft);
          return draft;
        },
      ),
    );
    await enterProfileFields(tester, {'Nombre': 'Lucía'});
    expect(_fieldValue(tester, 'Número celular'), foreignPhone);
    expect(registration.phoneLoads, isEmpty);
    await _tap(tester, 'Guardar');
    expect(saves.single.phone, foreignPhone);

    await tester.tap(find.byTooltip('Volver'));
    await tester.pumpAndSettle();
    final changePhone = find.widgetWithText(TextButton, 'Cambiar número');
    await tester.ensureVisible(changePhone);
    await tester.tap(changePhone);
    await tester.pumpAndSettle();
    await enterProfileFields(tester, {'Número celular': '612-34567'});
    await _tap(tester, 'Guardar');
    expect(saves.last.phone, '+59161234567');
  });

  testWidgets('changing accounts discards the draft and pending continuation', (
    tester,
  ) async {
    final auth = FakeAuthRepository.signedIn();
    final oldSave = Completer<PersonalProfile?>();
    final router = await pumpSignedInApp(
      tester,
      auth: auth,
      initialLocation: _adoptionProfile,
      personalProfileRepository: FakePersonalProfileRepository(
        onLoad: (accountId) async => PersonalProfile(firstName: accountId),
        onSave: (_, _) => oldSave.future,
      ),
      adopterAdoptionRepository: FakeAdopterAdoptionRepository(
        onSubmit: (_, _, _) => throw StateError('Stale adoption submission'),
      ),
    );

    await enterProfileFields(tester, {
      ...requiredProfileFields,
      'Nombre': 'Borrador anterior',
    });
    await selectProfileBirthDate(tester);
    await _tap(tester, 'Guardar');
    expect(find.text('Guardando…'), findsOneWidget);
    auth.setAccount(
      const AuthAccount(id: 'new-account', email: 'new@example.test'),
    );
    await tester.pumpAndSettle();

    router.go(_adoptionProfile);
    await tester.pumpAndSettle();
    expect(_fieldValue(tester, 'Nombre'), 'new-account');
    expect(_fieldValue(tester, 'Dirección'), isEmpty);

    oldSave.complete(completedPersonalProfile);
    await tester.pumpAndSettle();
    expect(find.byType(IdVerificationScreen), findsNothing);
    expect(_fieldValue(tester, 'Nombre'), 'new-account');
  });

  testWidgets(
    'verification deep link without an application returns to profile',
    (tester) async {
      final router = await pumpSignedInApp(
        tester,
        initialLocation: '$_adoptionProfile/${AppRoutes.idVerification}',
      );
      expect(find.text('Completa tus datos'), findsOneWidget);
      expect(find.byType(IdVerificationScreen), findsNothing);
      expect(router.routeInformationProvider.value.uri.path, _adoptionProfile);
    },
  );

  testWidgets('the legacy Bimba adoption link returns to the preview', (
    tester,
  ) async {
    const preview = '${AppRoutes.pets}/${AppRoutes.bimba}';
    final router = await pumpSignedInApp(
      tester,
      initialLocation:
          '$preview/${AppRoutes.adoption}/${AppRoutes.completeProfile}',
    );
    expect(router.routeInformationProvider.value.uri.path, preview);
    expect(find.text('Completa tus datos'), findsNothing);
    expect(find.text('Adoptar'), findsNothing);
  });
}

String _fieldValue(WidgetTester tester, String label) =>
    tester.widget<TextField>(profileField(label)).controller!.text;

Future<void> _tap(WidgetTester tester, String label) async {
  final button = find.widgetWithText(FilledButton, label);
  await tester.ensureVisible(button);
  await tester.tap(button);
  await tester.pumpAndSettle();
}

Finder get _departmentDropdown =>
    find.byType(DropdownButton<BolivianDepartment>);

Future<void> _selectDepartment(WidgetTester tester, String label) async {
  await tester.ensureVisible(_departmentDropdown);
  await tester.tap(_departmentDropdown);
  await tester.pumpAndSettle();
  final option = find.text(label).hitTestable().last;
  await tester.tap(option);
  await tester.pumpAndSettle();
}
