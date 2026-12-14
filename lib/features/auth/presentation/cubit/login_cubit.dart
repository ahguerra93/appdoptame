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

final class LoginFailed extends LoginState {
  const LoginFailed(this.message);

  final String message;
}

final class LoginCubit extends Cubit<LoginState> {
  LoginCubit(this._signIn) : super(const LoginReady());

  final SignIn _signIn;

  Future<void> signIn(String email, String password) async {
    final trimmedEmail = email.trim();
    if (state is LoginSubmitting || trimmedEmail.isEmpty || password.isEmpty) {
      return;
    }

    emit(const LoginSubmitting());
    try {
      await _signIn(email: trimmedEmail, password: password);
    } on AuthFailure catch (failure) {
      if (!isClosed) emit(LoginFailed(loginErrorMessage(failure)));
    }
  }
}
