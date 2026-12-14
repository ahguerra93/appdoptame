import 'dart:async';

import 'package:appdoptame/config/routing/router.dart';
import 'package:appdoptame/config/supabase_config.dart';
import 'package:appdoptame/features/auth/domain/auth_account.dart';
import 'package:appdoptame/features/auth/domain/auth_repository.dart';
import 'package:appdoptame/features/auth/presentation/login_screen.dart';
import 'package:appdoptame/features/pets/presentation/home_screen.dart';
import 'package:appdoptame/main.dart' as app;
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import 'support/fake_auth.dart';

const _firstAccount = AuthAccount(id: 'first', email: 'first@example.test');
const _secondAccount = AuthAccount(id: 'second', email: 'second@example.test');
final _loginButton = find.byKey(const Key('loginButton'));

void main() {
  test('configuration requires HTTPS and a publishable key', () {
    expect(
      const SupabaseConfig(
        url: 'https://appdoptame.example.test',
        publishableKey: 'sb_publishable_example',
      ).isValid,
      isTrue,
    );
    expect(
      const SupabaseConfig(
        url: 'http://appdoptame.example.test',
        publishableKey: 'sb_publishable_example',
      ).isValid,
      isFalse,
    );
    expect(
      const SupabaseConfig(
        url: 'https://appdoptame.example.test',
        publishableKey: 'sb_secret_example',
      ).isValid,
      isFalse,
    );
  });

  testWidgets('missing configuration shows a Spanish startup error', (
    tester,
  ) async {
    await app.bootstrap(const SupabaseConfig(url: '', publishableKey: ''));
    await tester.pumpAndSettle();
    expect(
      find.text('Configura la URL y la clave publicable de Supabase en .env.'),
      findsOneWidget,
    );
    expect(find.byType(LoginScreen), findsNothing);
  });

  testWidgets('sign-in trims email, preserves password and retries safely', (
    tester,
  ) async {
    final auth = FakeAuthRepository();
    final pending = Completer<AuthAccount>();
    var attempts = 0;
    auth.authenticate = (email, password) {
      expect(email, _firstAccount.email);
      expect(password, '  my password  ');
      attempts++;
      return pending.future;
    };
    await _openApp(tester, auth);
    await _fillLogin(tester, '  ${_firstAccount.email}  ', '  my password  ');
    await tester.tap(_loginButton);
    await tester.pumpAndSettle();
    expect(tester.widget<FilledButton>(_loginButton).onPressed, isNull);
    expect(find.text('Iniciando sesión…'), findsOneWidget);
    await tester.tap(_loginButton);
    expect(attempts, 1);

    pending.completeError(AuthFailure.invalidCredentials);
    await tester.pumpAndSettle();
    expect(
      find.text('Revisa tu correo y contraseña e inténtalo de nuevo.'),
      findsOneWidget,
    );
    expect(find.byType(HomeScreen), findsNothing);

    auth.authenticate = (_, _) async => throw AuthFailure.connection;
    await tester.ensureVisible(_loginButton);
    await tester.tap(_loginButton);
    await tester.pumpAndSettle();
    expect(
      find.text('Revisa tu conexión a internet e inténtalo de nuevo.'),
      findsOneWidget,
    );

    auth.authenticate = (_, _) async => throw AuthFailure.unavailable;
    await tester.ensureVisible(_loginButton);
    await tester.tap(_loginButton);
    await tester.pumpAndSettle();
    expect(
      find.text('No pudimos iniciar sesión. Inténtalo de nuevo.'),
      findsOneWidget,
    );

    auth.authenticate = (_, _) async => _firstAccount;
    await tester.ensureVisible(_loginButton);
    await tester.tap(_loginButton);
    await tester.pumpAndSettle();
    expect(find.byType(HomeScreen), findsOneWidget);
  });

  testWidgets('restoration gates routes and session loss removes the shell', (
    tester,
  ) async {
    final auth = FakeAuthRepository(deferInitialSession: true);
    await _openApp(tester, auth, settle: false);
    expect(find.bySemanticsLabel('Recuperando sesión'), findsOneWidget);
    expect(find.byType(LoginScreen), findsNothing);

    auth.setAccount(_firstAccount);
    await tester.pumpAndSettle();
    final router = GoRouter.of(tester.element(find.byType(HomeScreen)));

    await tester.tap(find.bySemanticsLabel('Perfil'));
    await tester.pumpAndSettle();
    expect(find.text('Cambiar a la vista de refugio'), findsNothing);
    expect(find.text('Cambiar a la vista de administración'), findsNothing);
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();

    for (final path in [
      '${AppRoutes.shelterRequests}/fake-id',
      AppRoutes.shelterDogs,
      '${AppRoutes.adminShelters}/fake-id',
      AppRoutes.adminAdoptions,
    ]) {
      router.go(path);
      await tester.pumpAndSettle();
      expect(router.routeInformationProvider.value.uri.path, AppRoutes.home);
    }

    router.go('${AppRoutes.home}/${AppRoutes.shelter}');
    await tester.pumpAndSettle();
    expect(find.text('Registra tu refugio'), findsOneWidget);
    auth.setAccount(null);
    await tester.pumpAndSettle();
    expect(find.byType(LoginScreen), findsOneWidget);
    expect(router.canPop(), isFalse);

    router.go(AppRoutes.favorites);
    await tester.pumpAndSettle();
    expect(router.routeInformationProvider.value.uri.path, AppRoutes.login);
  });

  testWidgets('a failed session restore can be retried', (tester) async {
    final auth = FakeAuthRepository(
      account: _firstAccount,
      deferInitialSession: true,
    );
    await _openApp(tester, auth, settle: false);
    auth.failSessionRefresh();
    await tester.pumpAndSettle();
    expect(find.text('No pudimos recuperar tu sesión.'), findsOneWidget);
    await tester.tap(find.text('Reintentar'));
    await tester.pumpAndSettle();
    expect(find.byType(HomeScreen), findsOneWidget);
  });

  testWidgets('sign-out clears the signed-in stack before switching accounts', (
    tester,
  ) async {
    final auth = FakeAuthRepository(account: _firstAccount);
    await _openApp(tester, auth);
    final router = GoRouter.of(tester.element(find.byType(HomeScreen)));
    await tester.tap(find.bySemanticsLabel('Favoritos'));
    await tester.pumpAndSettle();
    expect(router.routeInformationProvider.value.uri.path, AppRoutes.favorites);

    await tester.tap(find.bySemanticsLabel('Inicio'));
    await tester.pumpAndSettle();
    await tester.tap(find.bySemanticsLabel('Perfil'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Cerrar sesión'));
    await tester.pumpAndSettle();
    expect(auth.signOutCalls, 1);
    expect(find.byType(LoginScreen), findsOneWidget);
    expect(router.canPop(), isFalse);

    auth.authenticate = (_, _) async => _secondAccount;
    await _fillLogin(tester, _secondAccount.email, 'password');
    await tester.tap(_loginButton);
    await tester.pumpAndSettle();
    expect(router.routeInformationProvider.value.uri.path, AppRoutes.home);
    expect(find.byType(HomeScreen), findsOneWidget);
  });
}

Future<void> _openApp(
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
}

Future<void> _fillLogin(
  WidgetTester tester,
  String email,
  String password,
) async {
  await tester.enterText(find.byKey(const Key('emailField')), email);
  await tester.enterText(find.byKey(const Key('passwordField')), password);
  FocusManager.instance.primaryFocus?.unfocus();
  tester.testTextInput.hide();
  await tester.pumpAndSettle();
  await tester.ensureVisible(_loginButton);
}
