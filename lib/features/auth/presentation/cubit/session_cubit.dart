import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/account_access.dart';
import '../../domain/auth_account.dart';
import '../../domain/auth_repository.dart';
import '../../domain/auth_use_cases.dart';

sealed class SessionState {
  const SessionState();
}

final class SessionRestoring extends SessionState {
  const SessionRestoring();
}

final class SessionUnavailable extends SessionState {
  const SessionUnavailable();
}

final class SessionSignedOut extends SessionState {
  const SessionSignedOut();
}

final class SessionPreparingProfile extends SessionState {
  const SessionPreparingProfile(this.account);

  final AuthAccount account;
}

final class SessionProfileUnavailable extends SessionState {
  const SessionProfileUnavailable(this.account);

  final AuthAccount account;
}

final class SessionSignedIn extends SessionState {
  const SessionSignedIn(
    this.account, {
    this.access,
    this.accessCheckFailed = false,
    this.signingOut = false,
    this.signOutFailed = false,
  });

  final AuthAccount account;
  final AccountAccess? access;
  final bool accessCheckFailed;
  final bool signingOut;
  final bool signOutFailed;
}

final class SessionCubit extends Cubit<SessionState> {
  SessionCubit(
    this._watchAccount,
    this._refreshSession,
    this._signOut,
    this._loadAccountAccess,
    this._ensureProfile,
  ) : super(const SessionRestoring());

  final WatchAccount _watchAccount;
  final RefreshSession _refreshSession;
  final SignOut _signOut;
  final LoadAccountAccess _loadAccountAccess;
  final EnsureProfile _ensureProfile;
  StreamSubscription<AuthAccount?>? _subscription;
  Object? _accessRequest;

  void start() {
    _subscription = _watchAccount().listen(
      _onAccount,
      onError: (Object error, StackTrace stackTrace) {
        _accessRequest = null;
        emit(const SessionUnavailable());
      },
    );
  }

  void _onAccount(AuthAccount? account) {
    if (account == null) {
      _accessRequest = null;
      emit(const SessionSignedOut());
      return;
    }

    final currentAccount = switch (state) {
      SessionPreparingProfile(:final account) ||
      SessionProfileUnavailable(:final account) ||
      SessionSignedIn(:final account) => account,
      _ => null,
    };
    if (currentAccount != account) {
      unawaited(_prepareProfile(account));
    }
  }

  Future<void> _prepareProfile(AuthAccount account) async {
    _accessRequest = null;
    final preparing = SessionPreparingProfile(account);
    emit(preparing);
    try {
      await _ensureProfile(account.id).timeout(
        const Duration(seconds: 10),
        onTimeout: () => throw AuthFailure.connection,
      );
    } on AuthFailure {
      if (!isClosed && identical(state, preparing)) {
        emit(SessionProfileUnavailable(account));
      }
      return;
    }
    if (!isClosed && identical(state, preparing)) {
      emit(SessionSignedIn(account));
      unawaited(refreshAccess());
    }
  }

  Future<void> retryProfile() async {
    if (state case SessionProfileUnavailable(:final account)) {
      await _prepareProfile(account);
    }
  }

  Future<void> refreshAccess() async {
    final current = state;
    if (current is! SessionSignedIn ||
        current.signingOut ||
        _accessRequest != null) {
      return;
    }

    final request = _accessRequest = Object();
    if (current.accessCheckFailed) emit(SessionSignedIn(current.account));
    AccountAccess? access;
    try {
      access = await _loadAccountAccess().timeout(const Duration(seconds: 10));
    } on AuthFailure {
      // An unavailable permission check removes the previous grant.
    } on TimeoutException {
      // The last confirmed permissions remain usable only until the timeout.
    } finally {
      if (!isClosed && identical(_accessRequest, request)) {
        _accessRequest = null;
        emit(
          SessionSignedIn(
            current.account,
            access: access,
            accessCheckFailed: access == null,
          ),
        );
      }
    }
  }

  Future<void> retry() async {
    if (state is! SessionUnavailable) return;

    emit(const SessionRestoring());
    try {
      final account = await _refreshSession();
      if (!isClosed && state is SessionRestoring) _onAccount(account);
    } on AuthFailure {
      if (!isClosed && state is SessionRestoring) {
        emit(const SessionUnavailable());
      }
    }
  }

  Future<void> signOut() async {
    final current = state;
    if (current is! SessionSignedIn || current.signingOut) return;

    _accessRequest = null;
    emit(
      SessionSignedIn(
        current.account,
        access: current.access,
        signingOut: true,
      ),
    );
    try {
      await _signOut();
    } on AuthFailure {
      final latest = state;
      if (!isClosed &&
          latest is SessionSignedIn &&
          latest.signingOut &&
          latest.account == current.account) {
        emit(
          SessionSignedIn(
            latest.account,
            access: latest.access,
            signOutFailed: true,
          ),
        );
        unawaited(refreshAccess());
      }
    }
  }

  @override
  Future<void> close() async {
    _accessRequest = null;
    await _subscription?.cancel();
    await super.close();
  }
}
