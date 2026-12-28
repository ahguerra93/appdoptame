import 'dart:async';

import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../config/supabase_auth_callback.dart';
import '../domain/account_access.dart';
import '../domain/auth_account.dart';
import '../domain/auth_repository.dart';

final class SupabaseAuthRepository implements AuthRepository {
  SupabaseAuthRepository(this._client);

  final SupabaseClient _client;
  GoTrueClient get _auth => _client.auth;

  @override
  Future<AccountAccess> loadAccountAccess() async {
    final Object? result;
    try {
      result = await _client.rpc('current_account_access');
    } on Exception catch (error) {
      throw _failureFrom(error);
    }

    if (result is! Map<String, dynamic>) throw AuthFailure.unavailable;

    final permissions = <AccountPermission>{};
    for (final field in _AccountAccessField.values) {
      final granted = result[field.wireKey];
      if (granted is! bool) throw AuthFailure.unavailable;
      if (granted) permissions.add(field.permission);
    }
    final incompleteShelterId = result['incomplete_shelter_id'];
    if (incompleteShelterId != null &&
        (incompleteShelterId is! String ||
            incompleteShelterId.trim().isEmpty)) {
      throw AuthFailure.unavailable;
    }
    return AccountAccess(
      permissions: permissions,
      incompleteShelterId: incompleteShelterId as String?,
    );
  }

  @override
  Stream<AuthAccount?> watchAccount() => _auth.onAuthStateChange.transform(
    StreamTransformer.fromHandlers(
      handleData: (_, sink) {
        // The SDK replays auth events. Read the current session so a replay
        // cannot briefly restore an older account.
        final session = _auth.currentSession;
        if (session == null || !session.isExpired) {
          sink.add(_accountFrom(session));
        }
      },
      handleError: (error, stackTrace, sink) {
        final session = _auth.currentSession;
        if (session?.isExpired == true) {
          sink.addError(_failureFrom(error), stackTrace);
        } else {
          sink.add(_accountFrom(session));
        }
      },
    ),
  );

  @override
  Future<AuthAccount?> refreshSession() async {
    try {
      final session = _auth.currentSession;
      if (session?.isExpired == true) {
        await _auth.refreshSession();
      }
      return _accountFrom(_auth.currentSession);
    } on Exception catch (error) {
      if (_auth.currentSession == null) return null;
      throw _failureFrom(error);
    }
  }

  @override
  Future<void> signIn({required String email, required String password}) async {
    try {
      final result = await _auth.signInWithPassword(
        email: email,
        password: password,
      );
      if (result.session == null) throw AuthFailure.unavailable;
    } on Exception catch (error) {
      throw _failureFrom(error);
    }
  }

  @override
  Future<void> signInWithGoogle() async {
    try {
      final opened = await _auth.signInWithOAuth(
        OAuthProvider.google,
        redirectTo: supabaseAuthRedirect,
        authScreenLaunchMode: LaunchMode.externalApplication,
      );
      if (!opened) throw AuthFailure.unavailable;
    } on Exception catch (error) {
      throw _failureFrom(error);
    }
  }

  @override
  Stream<GoogleSignInIssue> watchGoogleSignInIssues() =>
      _auth.onAuthStateChange.transform(
        StreamTransformer<AuthState, GoogleSignInIssue>.fromHandlers(
          handleData: (_, _) {},
          handleError: (error, _, sink) {
            if (_auth.currentSession != null || error is! AuthException) return;
            sink.add(
              error.code == 'access_denied' ||
                      error.statusCode == 'access_denied'
                  ? GoogleSignInIssue.cancelled
                  : GoogleSignInIssue.failed,
            );
          },
        ),
      );

  @override
  Future<SignUpOutcome> signUp({
    required String email,
    required String password,
  }) async {
    try {
      final response = await _auth.signUp(email: email, password: password);
      if (response.session != null) return SignUpOutcome.sessionStarted;
      if (response.user != null) return SignUpOutcome.emailConfirmationRequired;
      throw AuthFailure.unavailable;
    } on Exception catch (error) {
      throw switch (error) {
        AuthWeakPasswordException() ||
        AuthException(code: 'weak_password') => SignUpFailure.weakPassword,
        AuthException(code: 'user_already_exists' || 'email_exists') =>
          SignUpFailure.accountExists,
        _ => _failureFrom(error),
      };
    }
  }

  @override
  Future<void> ensureProfile(String accountId) async {
    if (_auth.currentSession?.user.id != accountId) {
      throw AuthFailure.unavailable;
    }
    try {
      await _client
          .from('profiles')
          .upsert({'id': accountId}, onConflict: 'id', ignoreDuplicates: true);
    } on Exception catch (error) {
      throw _failureFrom(error);
    }
  }

  @override
  Future<void> signOut() async {
    try {
      await _auth.signOut(scope: SignOutScope.local);
    } on Exception catch (error) {
      throw _failureFrom(error);
    }
  }

  AuthAccount? _accountFrom(Session? session) {
    final user = session?.user;
    final email = user?.email;
    if (user == null || email == null) return null;
    return AuthAccount(id: user.id, email: email);
  }

  AuthFailure _failureFrom(Object error) => switch (error) {
    AuthFailure() => error,
    AuthRetryableFetchException() ||
    TimeoutException() => AuthFailure.connection,
    AuthException(code: 'invalid_credentials' || 'email_not_confirmed') =>
      AuthFailure.invalidCredentials,
    _ => AuthFailure.unavailable,
  };
}

enum _AccountAccessField {
  canManageShelters('can_manage_shelters', AccountPermission.manageShelters),
  isAdmin('is_admin', AccountPermission.admin);

  const _AccountAccessField(this.wireKey, this.permission);

  final String wireKey;
  final AccountPermission permission;
}
