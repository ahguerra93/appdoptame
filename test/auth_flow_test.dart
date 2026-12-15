import 'dart:async';

import 'package:appdoptame/config/routing/router.dart';
import 'package:appdoptame/config/supabase_auth_callback.dart';
import 'package:appdoptame/config/supabase_config.dart';
import 'package:appdoptame/features/auth/domain/auth_account.dart';
import 'package:appdoptame/features/auth/domain/auth_repository.dart';
import 'package:appdoptame/features/auth/presentation/login_screen.dart';
import 'package:appdoptame/features/auth/presentation/registration_screen.dart';
import 'package:appdoptame/features/pets/presentation/home_screen.dart';
import 'package:appdoptame/main.dart' as app;
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import 'support/fake_auth.dart';

const _firstAccount = AuthAccount(id: 'first', email: 'first@example.test');
const _secondAccount = AuthAccount(id: 'second', email: 'second@example.test');
final _loginButton = find.byKey(const Key('loginButton'));
final _googleButton = find.byKey(const Key('googleSignInButton'));
final _registerButton = find.widgetWithText(FilledButton, 'Crear cuenta');

void main() {
  test(
    'only the app auth callback with a PKCE code or OAuth error is handled',
    () {
      const redirect = 'com.ahg.appdoptame://auth/callback';
      expect(supabaseAuthRedirect, redirect);
      for (final url in [
        '$redirect?code=test-code',
        '$redirect?error=access_denied',
        '$redirect#error_code=unexpected_failure',
      ]) {
        expect(isSupabaseAuthCallback(Uri.parse(url)), isTrue, reason: url);
      }
      for (final url in [
        redirect,
        '$redirect?code=',
        '$redirect?code=first&code=second',
        '$redirect#code=test-code',
        '$redirect#access_token=token&refresh_token=token',
        '$redirect?code=test-code#access_token=token',
        'https://auth/callback?code=test-code',
        'com.ahg.appdoptame://elsewhere/callback?code=test-code',
        'com.ahg.appdoptame://auth:443/callback?code=test-code',
        'com.ahg.appdoptame://auth/other?code=test-code',
      ]) {
        expect(isSupabaseAuthCallback(Uri.parse(url)), isFalse, reason: url);
      }
    },
  );

  testWidgets(
    'Google waits for a session and a profile before opening Inicio',
    (tester) async {
      final browser = Completer<void>();
      final firstProfileWrite = Completer<void>();
      var launches = 0;
      var profileWrites = 0;
      final auth = FakeAuthRepository()
        ..openGoogle = () {
          launches++;
          return browser.future;
        }
        ..prepareProfile = (id) async {
          expect(id, _firstAccount.id);
          if (profileWrites++ == 0) await firstProfileWrite.future;
        };
      await _openApp(tester, auth);

      await tester.ensureVisible(_googleButton);
      await tester.tap(_googleButton);
      await tester.pumpAndSettle();
      expect(tester.widget<OutlinedButton>(_googleButton).onPressed, isNull);
      await tester.tap(_googleButton);
      expect(launches, 1);

      browser.complete();
      await tester.pumpAndSettle();
      expect(find.byType(LoginScreen), findsOneWidget);
      expect(find.byType(HomeScreen), findsNothing);
      expect(profileWrites, 0);

      auth.setAccount(_firstAccount);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 350));
      expect(find.bySemanticsLabel('Preparando tu perfil'), findsOneWidget);
      expect(find.byType(HomeScreen), findsNothing);

      firstProfileWrite.completeError(AuthFailure.connection);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Reintentar'));
      await tester.pumpAndSettle();
      expect(find.byType(HomeScreen), findsOneWidget);
      expect(find.byType(RegistrationScreen), findsNothing);
      expect(
        GoRouter.of(tester.element(find.byType(HomeScreen))).state.uri.path,
        AppRoutes.home,
      );
      expect(launches, 1);
      expect(profileWrites, 2);
    },
  );

  testWidgets('Google launch and callback failures allow retry', (
    tester,
  ) async {
    final auth = FakeAuthRepository()
      ..openGoogle = () async => throw AuthFailure.unavailable;
    await _openApp(tester, auth);

    await tester.ensureVisible(_googleButton);
    await tester.tap(_googleButton);
    await tester.pumpAndSettle();
    expect(
      find.text('No pudimos abrir Google. Inténtalo de nuevo.'),
      findsOneWidget,
    );

    var launches = 0;
    auth.openGoogle = () async {
      launches++;
    };
    await tester.ensureVisible(_googleButton);
    await tester.tap(_googleButton);
    await tester.pumpAndSettle();
    auth.reportGoogleSignInIssue(GoogleSignInIssue.failed);
    await tester.pumpAndSettle();
    final callbackError = find.text(
      'No pudimos iniciar sesión con Google. Inténtalo de nuevo.',
    );
    expect(callbackError, findsOneWidget);

    await tester.ensureVisible(_googleButton);
    await tester.tap(_googleButton);
    await tester.pumpAndSettle();
    auth.reportGoogleSignInIssue(GoogleSignInIssue.cancelled);
    await tester.pumpAndSettle();
    expect(callbackError, findsNothing);
    expect(find.byType(LoginScreen), findsOneWidget);
    expect(tester.widget<OutlinedButton>(_googleButton).onPressed, isNotNull);

    await tester.ensureVisible(_googleButton);
    await tester.tap(_googleButton);
    await tester.pumpAndSettle();
    expect(launches, 3);
  });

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

  testWidgets('registration opens from login, validates fields and returns', (
    tester,
  ) async {
    final auth = FakeAuthRepository()
      ..register = (_, _) async => fail('Invalid inputs must not be submitted');
    await _openApp(tester, auth);
    await _openRegistration(tester);
    final router = GoRouter.of(tester.element(find.byType(RegistrationScreen)));
    expect(router.state.uri.path, AppRoutes.registration);

    await _fillRegistration(tester, 'missing-at.example.test', 'short');
    await tester.tap(_registerButton);
    await tester.pumpAndSettle();
    expect(find.text('Ingresa un correo electrónico válido.'), findsOneWidget);
    expect(find.text('Usa al menos 8 caracteres.'), findsOneWidget);

    Finder passwordField() => find
        .descendant(
          of: find.byType(RegistrationScreen),
          matching: find.byType(EditableText),
        )
        .last;
    expect(tester.widget<EditableText>(passwordField()).obscureText, isTrue);
    await tester.tap(find.byTooltip('Mostrar contraseña'));
    await tester.pumpAndSettle();
    expect(tester.widget<EditableText>(passwordField()).obscureText, isFalse);

    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    expect(find.byType(LoginScreen), findsOneWidget);
    expect(router.state.uri.path, AppRoutes.login);
  });

  testWidgets('sign-up prevents duplicate requests and can retry an error', (
    tester,
  ) async {
    final auth = FakeAuthRepository();
    final pending = Completer<AuthAccount?>();
    var attempts = 0;
    auth.register = (email, password) {
      expect(email, _firstAccount.email);
      expect(password, '  my password  ');
      attempts++;
      return pending.future;
    };
    await _openApp(tester, auth);
    await _openRegistration(tester);
    await _fillRegistration(
      tester,
      '  ${_firstAccount.email}  ',
      '  my password  ',
    );

    await tester.tap(_registerButton);
    await tester.pumpAndSettle();
    final busyButton = find.widgetWithText(FilledButton, 'Creando cuenta…');
    expect(tester.widget<FilledButton>(busyButton).onPressed, isNull);
    await tester.tap(busyButton);
    expect(attempts, 1);

    pending.completeError(AuthFailure.connection);
    await tester.pumpAndSettle();
    expect(
      find.text('Revisa tu conexión a internet e inténtalo de nuevo.'),
      findsOneWidget,
    );

    auth.register = (email, password) async {
      expect(email, _firstAccount.email);
      expect(password, '  my password  ');
      return _firstAccount;
    };
    await tester.tap(_registerButton);
    await tester.pumpAndSettle();
    expect(find.byType(HomeScreen), findsOneWidget);
    final router = GoRouter.of(tester.element(find.byType(HomeScreen)));
    router.go(AppRoutes.registration);
    await tester.pumpAndSettle();
    expect(router.state.uri.path, AppRoutes.home);
    expect(router.canPop(), isFalse);
  });

  testWidgets('a sign-up without a session shows email confirmation', (
    tester,
  ) async {
    final auth = FakeAuthRepository()
      ..register = ((_, _) async => null)
      ..prepareProfile = (_) async => fail('Profile setup requires a session');
    await _openApp(tester, auth);
    await _openRegistration(tester);
    await _fillRegistration(tester, _firstAccount.email, 'my password');
    await tester.tap(_registerButton);
    await tester.pumpAndSettle();

    expect(find.text('Revisa tu correo'), findsOneWidget);
    expect(find.byType(HomeScreen), findsNothing);
    await tester.tap(find.text('Volver a iniciar sesión'));
    await tester.pumpAndSettle();
    expect(find.byType(LoginScreen), findsOneWidget);
  });

  testWidgets(
    'profile setup gates Inicio and retries without another sign-up',
    (tester) async {
      final profileWrite = Completer<void>();
      var signUps = 0;
      var profileWrites = 0;
      final auth = FakeAuthRepository()
        ..register = (_, _) async {
          signUps++;
          return _firstAccount;
        }
        ..prepareProfile = (accountId) async {
          expect(accountId, _firstAccount.id);
          if (profileWrites++ == 0) await profileWrite.future;
        };
      await _openApp(tester, auth);
      await _openRegistration(tester);
      await _fillRegistration(tester, _firstAccount.email, 'my password');
      await tester.tap(_registerButton);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 350));
      expect(find.bySemanticsLabel('Preparando tu perfil'), findsOneWidget);
      expect(find.byType(HomeScreen), findsNothing);

      profileWrite.completeError(AuthFailure.connection);
      await tester.pumpAndSettle();
      expect(find.text('No pudimos preparar tu perfil.'), findsOneWidget);
      await tester.tap(find.text('Reintentar'));
      await tester.pumpAndSettle();
      expect(find.byType(HomeScreen), findsOneWidget);
      expect(signUps, 1);
      expect(profileWrites, 2);
    },
  );

  testWidgets('profile work from an earlier account cannot open Inicio', (
    tester,
  ) async {
    final firstWrite = Completer<void>();
    final secondWrite = Completer<void>();
    final auth = FakeAuthRepository(account: _firstAccount)
      ..prepareProfile = (id) =>
          id == _firstAccount.id ? firstWrite.future : secondWrite.future;
    await _openApp(tester, auth, settle: false);
    auth.setAccount(_secondAccount);
    await tester.pump();

    firstWrite.complete();
    await tester.pump();
    expect(find.bySemanticsLabel('Preparando tu perfil'), findsOneWidget);
    expect(find.byType(HomeScreen), findsNothing);

    secondWrite.complete();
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
      '/administracion/adopciones',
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

    router.go('/administracion/adopciones/yali');
    await tester.pumpAndSettle();
    expect(find.byType(LoginScreen), findsOneWidget);
    expect(router.state.uri.path, AppRoutes.login);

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

Future<void> _openRegistration(WidgetTester tester) async {
  final link = find.text('Regístrate aquí');
  await tester.ensureVisible(link);
  await tester.tap(link);
  await tester.pumpAndSettle();
  expect(find.byType(RegistrationScreen), findsOneWidget);
}

Future<void> _fillRegistration(
  WidgetTester tester,
  String email,
  String password,
) async {
  final fields = find.descendant(
    of: find.byType(RegistrationScreen),
    matching: find.byType(TextFormField),
  );
  await tester.enterText(fields.at(0), email);
  await tester.enterText(fields.at(1), password);
  FocusManager.instance.primaryFocus?.unfocus();
  tester.testTextInput.hide();
  await tester.pumpAndSettle();
  await tester.ensureVisible(_registerButton);
}
