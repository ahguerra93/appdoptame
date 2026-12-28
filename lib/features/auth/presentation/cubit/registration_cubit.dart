import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/auth_repository.dart';
import '../../domain/auth_use_cases.dart';

sealed class RegistrationState {
  const RegistrationState();
}

final class RegistrationReady extends RegistrationState {
  const RegistrationReady();
}

final class RegistrationSubmitting extends RegistrationState {
  const RegistrationSubmitting();
}

final class RegistrationAwaitingSession extends RegistrationState {
  const RegistrationAwaitingSession();
}

final class RegistrationEmailConfirmation extends RegistrationState {
  const RegistrationEmailConfirmation();
}

final class RegistrationFailed extends RegistrationState {
  const RegistrationFailed(this.message);

  final String message;
}

final class RegistrationCubit extends Cubit<RegistrationState> {
  RegistrationCubit(this._signUp) : super(const RegistrationReady());

  final SignUp _signUp;

  Future<void> submit(String email, String password) async {
    if (state is! RegistrationReady && state is! RegistrationFailed) return;

    emit(const RegistrationSubmitting());
    try {
      final outcome = await _signUp(email: email, password: password);
      if (isClosed) return;

      emit(switch (outcome) {
        SignUpOutcome.sessionStarted => const RegistrationAwaitingSession(),
        SignUpOutcome.emailConfirmationRequired =>
          const RegistrationEmailConfirmation(),
      });
    } on SignUpFailure catch (failure) {
      if (isClosed) return;

      emit(
        RegistrationFailed(switch (failure) {
          SignUpFailure.weakPassword =>
            'Elige una contraseña más segura e inténtalo de nuevo.',
          SignUpFailure.accountExists =>
            'Ya existe una cuenta con ese correo. Puedes iniciar sesión.',
        }),
      );
    } on AuthFailure catch (failure) {
      if (isClosed) return;

      emit(
        RegistrationFailed(switch (failure) {
          AuthFailure.connection =>
            'Revisa tu conexión a internet e inténtalo de nuevo.',
          _ => 'No pudimos crear tu cuenta. Inténtalo de nuevo.',
        }),
      );
    }
  }
}
