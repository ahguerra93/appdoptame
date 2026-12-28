import 'dart:async';

import 'package:appdoptame/config/routing/router.dart';
import 'package:appdoptame/features/admin/presentation/admin_review_screens.dart';
import 'package:appdoptame/features/auth/domain/account_access.dart';
import 'package:appdoptame/features/auth/domain/auth_account.dart';
import 'package:appdoptame/features/auth/domain/auth_repository.dart';
import 'package:appdoptame/features/auth/presentation/login_screen.dart';
import 'package:appdoptame/features/auth/presentation/session_screen.dart';
import 'package:appdoptame/features/pets/presentation/home_screen.dart';
import 'package:appdoptame/features/shelters/presentation/shelter_requests_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import 'support/fake_auth.dart';

const _adopter = AccountAccess(permissions: {});
const _representative = AccountAccess(
  permissions: {AccountPermission.manageShelters},
);
const _admin = AccountAccess(permissions: {AccountPermission.admin});
const _both = AccountAccess(
  permissions: {AccountPermission.manageShelters, AccountPermission.admin},
);
const _account = AuthAccount(id: 'qa', email: 'qa@example.test');
const _otherAccount = AuthAccount(id: 'other', email: 'other@example.test');
const _shelterSwitch = 'Cambiar a la vista de refugio';
const _adminSwitch = 'Cambiar a la vista de administración';

void main() {
  for (final (label, access, landing, content) in [
    ('adopter', _adopter, AppRoutes.home, HomeScreen),
    (
      'shelter representative',
      _representative,
      AppRoutes.shelterRequests,
      ShelterRequestsScreen,
    ),
    ('admin', _admin, AppRoutes.adminShelters, AdminRequestsScreen),
    (
      'admin and shelter representative',
      _both,
      AppRoutes.adminShelters,
      AdminRequestsScreen,
    ),
  ]) {
    testWidgets('$label lands in the matching view after sign-in', (
      tester,
    ) async {
      final pending = Completer<AccountAccess>();
      final auth = FakeAuthRepository()..checkAccess = (_) => pending.future;
      auth.authenticate = (_, _) async => _account;
      final router = await _openApp(tester, auth);
      await tester.enterText(
        find.byKey(const Key('emailField')),
        _account.email,
      );
      await tester.enterText(
        find.byKey(const Key('passwordField')),
        'password',
      );
      FocusManager.instance.primaryFocus?.unfocus();
      await tester.pumpAndSettle();
      final login = find.byKey(const Key('loginButton'));
      await tester.ensureVisible(login);
      await tester.tap(login);
      await tester.pump();
      await tester.pump();
      expect(_path(router), AppRoutes.session);
      expect(find.byType(SessionScreen), findsOneWidget);
      expect(find.byType(HomeScreen), findsNothing);

      pending.complete(access);
      await tester.pumpAndSettle();

      expect(_path(router), landing);
      expect(find.byType(content), findsOneWidget);
      expect(find.byType(SnackBar), findsNothing);
    });

    testWidgets('$label gets the matching drawer controls and routes', (
      tester,
    ) async {
      final auth = FakeAuthRepository(account: _account)
        ..checkAccess = (_) async => access;
      final router = await _openApp(tester, auth);
      expect(_path(router), landing);
      expect(find.byType(content), findsOneWidget);
      if (landing != AppRoutes.home) {
        await tester.tap(find.byTooltip('Perfil'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Cambiar a la vista de adopción'));
        await tester.pumpAndSettle();
        expect(_path(router), AppRoutes.home);
      }
      final canManageShelters = access.allows(AccountPermission.manageShelters);
      final isAdmin = access.allows(AccountPermission.admin);
      await _openHomeDrawer(tester);
      expect(
        find.text(_shelterSwitch),
        canManageShelters ? findsOneWidget : findsNothing,
      );
      expect(find.text(_adminSwitch), isAdmin ? findsOneWidget : findsNothing);
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();

      for (final (path, allowed, content) in [
        (
          AppRoutes.shelterRequests,
          canManageShelters,
          'Solicitudes de adopción',
        ),
        (
          '${AppRoutes.shelterDogs}/${AppRoutes.shelterAddDog}',
          canManageShelters,
          'Agregar perro',
        ),
        (
          '${AppRoutes.shelterDogs}/ficha/unknown',
          canManageShelters,
          'La ficha del perro no está disponible.',
        ),
        (
          '${AppRoutes.adminShelters}/unknown',
          isAdmin,
          'Esta solicitud ya no está disponible.',
        ),
      ]) {
        router.go(path);
        await tester.pumpAndSettle();
        expect(_path(router), allowed ? path : AppRoutes.home);
        expect(find.text(content), allowed ? findsWidgets : findsNothing);
      }

      for (final path in [
        '/administracion/adopciones',
        '/administracion/adopciones/yali',
      ]) {
        router.go(path);
        await tester.pumpAndSettle();
        expect(
          _path(router),
          isAdmin ? AppRoutes.adminShelters : AppRoutes.home,
        );
        expect(
          find.text('Refugio Huellas'),
          isAdmin ? findsOneWidget : findsNothing,
        );
      }

      final onboarding = '${AppRoutes.home}/${AppRoutes.shelter}';
      router.go(onboarding);
      await tester.pumpAndSettle();
      expect(_path(router), onboarding);
      expect(find.text('Registra tu refugio'), findsOneWidget);
    });
  }

  testWidgets(
    'incomplete registrations return to their checklist from the dashboard',
    (tester) async {
      var access = _representative;
      final auth = FakeAuthRepository(account: _account)
        ..checkAccess = (_) async => access;
      final router = await _openApp(tester, auth);
      expect(_path(router), AppRoutes.shelterRequests);
      expect(find.text('Solicitudes de adopción'), findsOneWidget);

      access = const AccountAccess(
        permissions: {},
        incompleteShelterId: 'repair-shelter',
      );
      _resume(tester);
      await tester.pumpAndSettle();
      const overview = '${AppRoutes.home}/${AppRoutes.shelter}';
      expect(_path(router), overview);
      expect(router.routeInformationProvider.value.uri.queryParameters, {
        AppRoutes.shelterRegistrationId: 'repair-shelter',
      });
      expect(find.text('Registra tu refugio'), findsOneWidget);
      expect(find.bySemanticsLabel('Perros'), findsNothing);
      for (final path in [
        '${AppRoutes.shelterDogs}/${AppRoutes.shelterAddDog}',
        '${AppRoutes.shelterRequests}/an-adoption',
      ]) {
        router.go(path);
        await tester.pumpAndSettle();
        expect(_path(router), overview);
      }

      access = _representative;
      _resume(tester);
      await tester.pumpAndSettle();
      router.go(AppRoutes.shelterRequests);
      await tester.pumpAndSettle();
      expect(find.text('Solicitudes de adopción'), findsOneWidget);
      expect(find.bySemanticsLabel('Perros'), findsOneWidget);
    },
  );

  testWidgets('initial access stays closed and a failed check can be retried', (
    tester,
  ) async {
    final pending = Completer<AccountAccess>();
    final auth = FakeAuthRepository(account: _account)
      ..checkAccess = (_) => pending.future;
    final router = await _openApp(tester, auth, settle: false);
    expect(_path(router), AppRoutes.session);
    expect(find.byType(SessionScreen), findsOneWidget);
    expect(find.byType(HomeScreen), findsNothing);

    pending.completeError(AuthFailure.connection);
    await tester.pumpAndSettle();
    expect(_path(router), AppRoutes.home);
    await _openHomeDrawer(tester);
    expect(find.text(_shelterSwitch), findsNothing);
    expect(find.text('Reintentar'), findsOneWidget);
    expect(find.text('No pudimos comprobar tu acceso.'), findsOneWidget);
    auth.checkAccess = (_) async => _representative;
    await tester.tap(find.text('Reintentar'));
    await tester.pumpAndSettle();
    expect(find.text('Reintentar'), findsNothing);
    await tester.tap(find.text(_shelterSwitch));
    await tester.pumpAndSettle();
    expect(_path(router), AppRoutes.shelterRequests);
  });

  testWidgets('foreground refresh revokes an open shelter preview', (
    tester,
  ) async {
    final auth = FakeAuthRepository(account: _account)
      ..checkAccess = (_) async => _representative;
    final router = await _openApp(tester, auth);
    router.go(AppRoutes.shelterDogs);
    await tester.pumpAndSettle();
    unawaited(router.pushNamed<void>(AppRoutes.shelterAddDogName));
    await tester.pumpAndSettle();
    expect(find.text('Agregar perro'), findsOneWidget);

    final pending = Completer<AccountAccess>();
    auth.checkAccess = (_) => pending.future;
    _resume(tester);
    await tester.pumpAndSettle();
    expect(find.text('Agregar perro'), findsOneWidget);

    pending.complete(_adopter);
    await tester.pumpAndSettle();
    expect(_path(router), AppRoutes.home);
    expect(find.text('Agregar perro'), findsNothing);
  });

  testWidgets('foreground refresh expires previous access after 10 seconds', (
    tester,
  ) async {
    final auth = FakeAuthRepository(account: _account)
      ..checkAccess = (_) async => _admin;
    final router = await _openApp(tester, auth);
    router.go(AppRoutes.adminShelters);
    await tester.pumpAndSettle();

    final pending = Completer<AccountAccess>();
    auth.checkAccess = (_) => pending.future;
    _resume(tester);
    await tester.pump(const Duration(seconds: 9));
    expect(_path(router), AppRoutes.adminShelters);

    await tester.pump(const Duration(seconds: 1));
    await tester.pumpAndSettle();
    expect(_path(router), AppRoutes.home);
    pending.complete(_admin);
    await tester.pumpAndSettle();
    await _openHomeDrawer(tester);
    expect(find.text(_adminSwitch), findsNothing);
    expect(find.text('Reintentar'), findsOneWidget);
  });

  testWidgets(
    'an earlier account lookup cannot grant access to the next account',
    (tester) async {
      final pending = Completer<AccountAccess>();
      final auth = FakeAuthRepository(account: _account)
        ..checkAccess = (account) =>
            account == _account ? pending.future : Future.value(_adopter);
      final router = await _openApp(tester, auth, settle: false);

      auth.setAccount(null);
      await tester.pumpAndSettle();
      auth.setAccount(_otherAccount);
      await tester.pumpAndSettle();
      pending.complete(_both);
      await tester.pumpAndSettle();

      router.go(AppRoutes.adminShelters);
      await tester.pumpAndSettle();
      expect(_path(router), AppRoutes.home);
      await _openHomeDrawer(tester);
      expect(find.text(_shelterSwitch), findsNothing);
      expect(find.text(_adminSwitch), findsNothing);
      expect(find.text('Reintentar'), findsNothing);
    },
  );

  testWidgets('a failed sign-out shows feedback and keeps the current route', (
    tester,
  ) async {
    final auth = FakeAuthRepository(account: _account)
      ..signOutFailure = AuthFailure.connection
      ..checkAccess = (_) async => _admin;
    final router = await _openApp(tester, auth);
    router.go(AppRoutes.adminShelters);
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Perfil'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Cerrar sesión'));
    await tester.pumpAndSettle();

    expect(auth.signOutCalls, 1);
    expect(_path(router), AppRoutes.adminShelters);
    expect(
      find.text('No pudimos cerrar sesión. Inténtalo de nuevo.'),
      findsOne,
    );
  });

  for (final (label, path) in [
    ('adopter view', AppRoutes.home),
    ('shelter view', AppRoutes.shelterRequests),
    ('admin view', AppRoutes.adminShelters),
  ]) {
    testWidgets('sign-out ends the auth session from the $label', (
      tester,
    ) async {
      final auth = FakeAuthRepository(account: _account)
        ..checkAccess = (_) async => _both;
      final router = await _openApp(tester, auth);
      if (path == AppRoutes.home) {
        router.go(path);
        await tester.pumpAndSettle();
        await _openHomeDrawer(tester);
      } else {
        router.go(path);
        await tester.pumpAndSettle();
        await tester.tap(find.byTooltip('Perfil'));
        await tester.pumpAndSettle();
        if (path == AppRoutes.shelterRequests) {
          expect(find.text(_adminSwitch), findsOneWidget);
        }
      }

      await tester.tap(find.text('Cerrar sesión'));
      await tester.pumpAndSettle();
      expect(auth.signOutCalls, 1);
      expect(_path(router), AppRoutes.login);
      expect(find.byType(LoginScreen), findsOneWidget);
    });
  }
}

Future<GoRouter> _openApp(
  WidgetTester tester,
  FakeAuthRepository auth, {
  bool settle = true,
}) async {
  tester.view.physicalSize = const Size(390, 740);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
  addTearDown(auth.dispose);

  await tester.pumpWidget(auth.buildApp());
  if (settle) {
    await tester.pumpAndSettle();
  } else {
    await tester.pump();
  }
  return tester.widget<MaterialApp>(find.byType(MaterialApp)).routerConfig!
      as GoRouter;
}

Future<void> _openHomeDrawer(WidgetTester tester) async {
  await tester.tap(find.bySemanticsLabel('Perfil'));
  await tester.pumpAndSettle();
}

void _resume(WidgetTester tester) {
  tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
  tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
}

String _path(GoRouter router) => router.routeInformationProvider.value.uri.path;
