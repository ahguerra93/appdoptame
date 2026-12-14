import 'account_access.dart';
import 'auth_account.dart';

enum AuthFailure implements Exception {
  invalidCredentials,
  connection,
  unavailable,
}

abstract interface class AuthRepository {
  Stream<AuthAccount?> watchAccount();
  Future<AuthAccount?> refreshSession();
  Future<AccountAccess> loadAccountAccess();
  Future<void> signIn({required String email, required String password});
  Future<void> signOut();
}
