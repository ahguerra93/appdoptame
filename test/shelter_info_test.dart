import 'dart:async';

import 'package:appdoptame/common/domain/bolivian_department.dart';
import 'package:appdoptame/config/routing/router.dart';
import 'package:appdoptame/di/di.dart';
import 'package:appdoptame/features/auth/domain/account_access.dart';
import 'package:appdoptame/features/shelters/domain/shelter_info.dart';
import 'package:appdoptame/features/shelters/domain/shelter_registration.dart';
import 'package:appdoptame/features/shelters/domain/shelter_registration_readiness.dart';
import 'package:appdoptame/features/shelters/presentation/cubit/shelter_info_cubit.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/fake_auth.dart';
import 'support/fake_personal_profile.dart';
import 'support/fake_shelter_registration.dart';

const registration = ShelterRegistration(
  id: 'shelter',
  status: ShelterRegistrationStatus.approved,
  details: ShelterRegistrationDetails(
    name: 'Huellas',
    phone: '71234567',
    address: 'Calle 1',
    city: 'La Paz',
    department: BolivianDepartment.laPaz,
  ),
);

class FakeInfo implements ShelterInfoRepository {
  Future<ShelterInfo?> Function(String accountId) respond = (_) async => null;
  final accounts = <String>[];
  @override
  Future<ShelterInfo?> load(String accountId) {
    accounts.add(accountId);
    return respond(accountId);
  }
}

Future<void> openInfo(WidgetTester tester, FakeInfo fake) async {
  await pumpSignedInApp(tester, initialLocation: AppRoutes.shelterRequests);
  getIt.registerFactoryParam<ShelterInfoCubit, String, void>(
    (id, _) => ShelterInfoCubit(LoadShelterInfo(fake), id),
  );
  await tester.tap(find.byTooltip('Perfil'));
  await tester.pumpAndSettle();
  await tester.tap(find.text('Información del refugio'));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets(
    'drawer shows the account and shelter names with navigation above bottom actions',
    (tester) async {
      await pumpSignedInApp(
        tester,
        initialLocation: AppRoutes.shelterRequests,
        personalProfileRepository: FakePersonalProfileRepository(
          onLoad: (_) async => completedPersonalProfile,
        ),
        shelterRegistrationRepository: FakeShelterRegistrationRepository(
          registration: registration,
        ),
      );
      await tester.tap(find.byTooltip('Perfil'));
      await tester.pumpAndSettle();
      expect(find.text('Ana Pérez López'), findsOneWidget);
      expect(find.text('Huellas'), findsOneWidget);
      final tile = find.widgetWithText(ListTile, 'Información del refugio');
      expect(tile, findsOneWidget);
      expect(
        find.descendant(of: tile, matching: find.byIcon(Icons.chevron_right)),
        findsOneWidget,
      );
      expect(
        tester.getTopLeft(find.text('Ana Pérez López')).dy,
        lessThan(tester.getTopLeft(find.text('Huellas')).dy),
      );
      expect(
        tester.getTopLeft(find.text('Huellas')).dy,
        lessThan(tester.getTopLeft(tile).dy),
      );
      expect(
        tester.getTopLeft(tile).dy,
        lessThan(
          tester.getTopLeft(find.text('Cambiar a la vista de adopción')).dy,
        ),
      );
      expect(
        tester.getTopLeft(find.text('Cambiar a la vista de adopción')).dy,
        lessThan(tester.getTopLeft(find.text('Cerrar sesión')).dy),
      );
    },
  );

  testWidgets(
    'drawer opens approved shelter details and back returns to prior view',
    (tester) async {
      final fake = FakeInfo()
        ..respond = (_) async => (
          registration: registration,
          photos: [
            const ShelterRegistrationPhoto(
              objectKey: 'shelter/photo',
              position: 0,
            ),
          ],
        );
      await openInfo(tester, fake);
      expect(find.text('Huellas'), findsOneWidget);
      expect(find.text('71234567'), findsOneWidget);
      expect(find.text('Sin correo'), findsOneWidget);
      expect(find.text('Calle 1'), findsOneWidget);
      expect(find.text('La Paz'), findsNWidgets(2));
      expect(find.byIcon(Icons.image_outlined), findsOneWidget);
      expect(fake.accounts, ['test-user']);
      await tester.pageBack();
      await tester.pumpAndSettle();
      expect(find.text('Huellas'), findsNothing);
      expect(find.byTooltip('Perfil'), findsOneWidget);
    },
  );

  testWidgets('loading, failure, retry and missing shelter are visible', (
    tester,
  ) async {
    final pending = Completer<ShelterInfo?>();
    final fake = FakeInfo()..respond = (_) => pending.future;
    await pumpSignedInApp(tester, initialLocation: AppRoutes.shelterRequests);
    getIt.registerFactoryParam<ShelterInfoCubit, String, void>(
      (id, _) => ShelterInfoCubit(LoadShelterInfo(fake), id),
    );
    await tester.tap(find.byTooltip('Perfil'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Información del refugio'));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    expect(
      find.bySemanticsLabel('Cargando información del refugio'),
      findsOneWidget,
    );
    pending.completeError(Exception('offline'));
    await tester.pumpAndSettle();
    expect(
      find.text('No pudimos cargar la información del refugio.'),
      findsOneWidget,
    );
    fake.respond = (_) async => null;
    await tester.tap(find.text('Reintentar'));
    await tester.pumpAndSettle();
    expect(
      find.text('No encontramos un refugio con el registro completo.'),
      findsOneWidget,
    );
  });

  testWidgets('opening from dogs returns there and reloads on reopening', (
    tester,
  ) async {
    final fake = FakeInfo()
      ..respond = (_) async =>
          (registration: registration, photos: <ShelterRegistrationPhoto>[]);
    final router = await pumpSignedInApp(
      tester,
      initialLocation: AppRoutes.shelterDogs,
    );
    getIt.registerFactoryParam<ShelterInfoCubit, String, void>(
      (id, _) => ShelterInfoCubit(LoadShelterInfo(fake), id),
    );
    for (var i = 0; i < 2; i++) {
      await tester.tap(find.byTooltip('Perfil'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Información del refugio'));
      await tester.pumpAndSettle();
      expect(find.text('Sin fotos'), findsOneWidget);
      await tester.pageBack();
      await tester.pumpAndSettle();
      expect(router.state.uri.path, AppRoutes.shelterDogs);
    }
    expect(fake.accounts, ['test-user', 'test-user']);
  });

  testWidgets('shelter info route rejects accounts without permission', (
    tester,
  ) async {
    final auth = FakeAuthRepository.signedIn()
      ..checkAccess = (_) async => const AccountAccess(permissions: {});
    final router = await pumpSignedInApp(
      tester,
      initialLocation: '${AppRoutes.shelterRequests}/${AppRoutes.shelterInfo}',
      auth: auth,
    );
    expect(router.state.uri.path, AppRoutes.home);
    expect(find.text('Información del refugio'), findsNothing);
  });
}
