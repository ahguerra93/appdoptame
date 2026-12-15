import 'account_access.dart';
import 'auth_account.dart';

enum AuthFailure implements Exception {
  invalidCredentials,
  connection,
  unavailable,
}

enum SignUpOutcome { sessionStarted, emailConfirmationRequired }

enum SignUpFailure implements Exception { weakPassword, accountExists }

enum GoogleSignInIssue { cancelled, failed }

abstract interface class AuthRepository {
  Stream<AuthAccount?> watchAccount();
  Future<AuthAccount?> refreshSession();
  Future<AccountAccess> loadAccountAccess();
  Future<void> ensureProfile(String accountId);
  Future<void> signIn({required String email, required String password});
  Future<void> signInWithGoogle();
  Stream<GoogleSignInIssue> watchGoogleSignInIssues();
  Future<SignUpOutcome> signUp({
    required String email,
    required String password,
  });
  Future<void> signOut();
}
