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
