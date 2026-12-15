import 'account_access.dart';
import 'auth_account.dart';
import 'auth_repository.dart';

final class WatchAccount {
  const WatchAccount(this._repository);

  final AuthRepository _repository;

  Stream<AuthAccount?> call() => _repository.watchAccount();
}

final class SignIn {
  const SignIn(this._repository);

  final AuthRepository _repository;

  Future<void> call({required String email, required String password}) =>
      _repository.signIn(email: email, password: password);
}

final class SignInWithGoogle {
  const SignInWithGoogle(this._repository);

  final AuthRepository _repository;

  Future<void> call() => _repository.signInWithGoogle();

  Stream<GoogleSignInIssue> watchIssues() =>
      _repository.watchGoogleSignInIssues();
}

final class SignUp {
  const SignUp(this._repository);

  final AuthRepository _repository;

  Future<SignUpOutcome> call({
    required String email,
    required String password,
  }) => _repository.signUp(email: email.trim(), password: password);
}

final class EnsureProfile {
  const EnsureProfile(this._repository);

  final AuthRepository _repository;

  Future<void> call(String accountId) => _repository.ensureProfile(accountId);
}

final class SignOut {
  const SignOut(this._repository);

  final AuthRepository _repository;

  Future<void> call() => _repository.signOut();
}

final class RefreshSession {
  const RefreshSession(this._repository);

  final AuthRepository _repository;

  Future<AuthAccount?> call() => _repository.refreshSession();
}

final class LoadAccountAccess {
  const LoadAccountAccess(this._repository);

  final AuthRepository _repository;

  Future<AccountAccess> call() => _repository.loadAccountAccess();
}
