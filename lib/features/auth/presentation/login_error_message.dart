import '../domain/auth_repository.dart';

String loginErrorMessage(AuthFailure failure) => switch (failure) {
  AuthFailure.invalidCredentials =>
    'Revisa tu correo y contraseña e inténtalo de nuevo.',
  AuthFailure.connection =>
    'Revisa tu conexión a internet e inténtalo de nuevo.',
  AuthFailure.unavailable => 'No pudimos iniciar sesión. Inténtalo de nuevo.',
};
