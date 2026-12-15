import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/auth_repository.dart';
import '../../domain/auth_use_cases.dart';
import '../login_error_message.dart';

sealed class LoginState {
  const LoginState();
}

final class LoginReady extends LoginState {
  const LoginReady();
}

final class LoginSubmitting extends LoginState {
  const LoginSubmitting();
}

final class LoginOpeningGoogle extends LoginState {
  const LoginOpeningGoogle();
}

final class LoginFailed extends LoginState {
  const LoginFailed(this.message);

  final String message;
}

final class LoginCubit extends Cubit<LoginState> {
  LoginCubit(this._signIn, this._signInWithGoogle) : super(const LoginReady()) {
    _googleIssues = _signInWithGoogle.watchIssues().listen(_onGoogleIssue);
  }

  final SignIn _signIn;
  final SignInWithGoogle _signInWithGoogle;
  late final StreamSubscription<GoogleSignInIssue> _googleIssues;
  bool _awaitingGoogleCallback = false;

  bool get _busy => state is LoginSubmitting || state is LoginOpeningGoogle;

  Future<void> signIn(String email, String password) async {
    final trimmedEmail = email.trim();
    if (_busy || trimmedEmail.isEmpty || password.isEmpty) {
      return;
    }

    _awaitingGoogleCallback = false;
    emit(const LoginSubmitting());
    try {
      await _signIn(email: trimmedEmail, password: password);
    } on AuthFailure catch (failure) {
      if (!isClosed) emit(LoginFailed(loginErrorMessage(failure)));
    }
  }

  Future<void> signInWithGoogle() async {
    if (_busy) return;

    final opening = LoginOpeningGoogle();
    _awaitingGoogleCallback = true;
    emit(opening);
    try {
      await _signInWithGoogle();
      // Opening the browser does not establish a session. Let the user retry
      // when they return to the app, even if the browser sent no callback.
      if (!isClosed && identical(state, opening)) emit(const LoginReady());
    } on AuthFailure catch (failure) {
      if (isClosed || !identical(state, opening)) return;
      _awaitingGoogleCallback = false;
      emit(
        LoginFailed(switch (failure) {
          AuthFailure.connection => loginErrorMessage(failure),
          _ => 'No pudimos abrir Google. Inténtalo de nuevo.',
        }),
      );
    }
  }

  void _onGoogleIssue(GoogleSignInIssue issue) {
    if (isClosed || !_awaitingGoogleCallback) return;
    _awaitingGoogleCallback = false;
    emit(switch (issue) {
      GoogleSignInIssue.cancelled => const LoginReady(),
      GoogleSignInIssue.failed => const LoginFailed(
        'No pudimos iniciar sesión con Google. Inténtalo de nuevo.',
      ),
    });
  }

  @override
  Future<void> close() async {
    await _googleIssues.cancel();
    await super.close();
  }
}
