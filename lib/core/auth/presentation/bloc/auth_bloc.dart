import 'package:fitness_tracker/core/auth/domain/auth_ids.dart';
import 'package:fitness_tracker/core/auth/domain/auth_usecases.dart';
import 'package:fitness_tracker/core/auth/domain/auth_user_entity.dart';
import 'package:fitness_tracker/core/error/failures.dart';
import 'package:fitness_tracker/core/usecases/usecase.dart';
import 'package:fitness_tracker/core/utils/result.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:injectable/injectable.dart';
import 'package:talker_flutter/talker_flutter.dart';

part 'auth_bloc.freezed.dart';

enum AuthStatus { initial, loading, signedOut, signedIn, busy }

@freezed
sealed class AuthEvent with _$AuthEvent {
  const factory AuthEvent.started() = _Started;
  const factory AuthEvent.signInRequested({
    required String email,
    required String password,
  }) = _SignInRequested;
  const factory AuthEvent.signUpRequested({
    required String email,
    required String password,
    required String displayName,
  }) = _SignUpRequested;
  const factory AuthEvent.continueAsGuestRequested() =
      _ContinueAsGuestRequested;
  const factory AuthEvent.passwordResetRequested(String email) =
      _PasswordResetRequested;
  const factory AuthEvent.displayNameUpdated(String displayName) =
      _DisplayNameUpdated;
  const factory AuthEvent.syncNowRequested() = _SyncNowRequested;
  const factory AuthEvent.signOutRequested() = _SignOutRequested;
  const factory AuthEvent.deleteAccountRequested() = _DeleteAccountRequested;
  const factory AuthEvent.feedbackCleared() = _FeedbackCleared;
}

@freezed
abstract class AuthState with _$AuthState {
  const factory AuthState({
    @Default(AuthStatus.initial) AuthStatus status,
    @Default(SessionEpoch(0)) SessionEpoch sessionEpoch,
    AuthUserEntity? user,
    DateTime? lastSyncedAt,
    Failure? failure,
    String? message,
  }) = _AuthState;
}

@lazySingleton
class AuthBloc extends Bloc<AuthEvent, AuthState> {
  AuthBloc(
    this._watchUser,
    this._signIn,
    this._signUp,
    this._continueAsGuest,
    this._sendReset,
    this._updateDisplayName,
    this._syncNow,
    this._signOut,
    this._deleteAccount,
    this._talker,
  ) : super(const AuthState()) {
    on<_Started>(_onStarted);
    on<_SignInRequested>(_onSignIn);
    on<_SignUpRequested>(_onSignUp);
    on<_ContinueAsGuestRequested>(_onGuest);
    on<_PasswordResetRequested>(_onPasswordReset);
    on<_DisplayNameUpdated>(_onUpdateDisplayName);
    on<_SyncNowRequested>(_onSyncNow);
    on<_SignOutRequested>(_onSignOut);
    on<_DeleteAccountRequested>(_onDeleteAccount);
    on<_FeedbackCleared>(
      (event, emit) => emit(state.copyWith(failure: null, message: null)),
    );
  }

  final WatchAuthUserUseCase _watchUser;
  final SignInUseCase _signIn;
  final SignUpUseCase _signUp;
  final ContinueAsGuestUseCase _continueAsGuest;
  final SendPasswordResetUseCase _sendReset;
  final UpdateDisplayNameUseCase _updateDisplayName;
  final SyncNowUseCase _syncNow;
  final SignOutUseCase _signOut;
  final DeleteAccountUseCase _deleteAccount;
  final Talker _talker;

  Future<void> _onStarted(_Started event, Emitter<AuthState> emit) async {
    emit(state.copyWith(status: AuthStatus.loading));
    await emit.forEach<Result<AuthUserEntity?, Failure>>(
      _watchUser(const NoParams()),
      onData: (result) => switch (result) {
        Success(:final value) => state.copyWith(
            status: value == null ? AuthStatus.signedOut : AuthStatus.signedIn,
            user: value,
            failure: null,
          ),
        Err(:final failure) => state.copyWith(
            status: AuthStatus.signedOut,
            failure: failure,
          ),
      },
    );
  }

  Future<void> _onSignIn(
    _SignInRequested event,
    Emitter<AuthState> emit,
  ) async {
    emit(state.copyWith(status: AuthStatus.busy, failure: null, message: null));
    final result = await _signIn((email: event.email, password: event.password));
    switch (result) {
      case Success(:final value):
        emit(
          state.copyWith(
            status: AuthStatus.signedIn,
            user: value,
            sessionEpoch: state.sessionEpoch.next(),
            failure: null,
          ),
        );
      case Err(:final failure):
        emit(
          state.copyWith(
            status: state.user == null
                ? AuthStatus.signedOut
                : AuthStatus.signedIn,
            failure: failure,
          ),
        );
    }
  }

  Future<void> _onSignUp(
    _SignUpRequested event,
    Emitter<AuthState> emit,
  ) async {
    emit(state.copyWith(status: AuthStatus.busy, failure: null, message: null));
    final result = await _signUp(
      (
        email: event.email,
        password: event.password,
        displayName: event.displayName,
      ),
    );
    switch (result) {
      case Success(:final value):
        emit(
          state.copyWith(
            status: AuthStatus.signedIn,
            user: value,
            sessionEpoch: state.sessionEpoch.next(),
            failure: null,
          ),
        );
      case Err(:final failure):
        emit(
          state.copyWith(
            status: state.user == null
                ? AuthStatus.signedOut
                : AuthStatus.signedIn,
            failure: failure,
          ),
        );
    }
  }

  Future<void> _onGuest(
    _ContinueAsGuestRequested event,
    Emitter<AuthState> emit,
  ) async {
    emit(state.copyWith(status: AuthStatus.busy, failure: null, message: null));
    final result = await _continueAsGuest();
    switch (result) {
      case Success(:final value):
        emit(
          state.copyWith(
            status: AuthStatus.signedIn,
            user: value,
            sessionEpoch: state.sessionEpoch.next(),
          ),
        );
      case Err(:final failure):
        emit(state.copyWith(status: AuthStatus.signedOut, failure: failure));
    }
  }

  Future<void> _onPasswordReset(
    _PasswordResetRequested event,
    Emitter<AuthState> emit,
  ) async {
    final result = await _sendReset(event.email);
    switch (result) {
      case Success():
        emit(state.copyWith(message: 'password_reset_sent', failure: null));
      case Err(:final failure):
        emit(state.copyWith(failure: failure));
    }
  }

  Future<void> _onUpdateDisplayName(
    _DisplayNameUpdated event,
    Emitter<AuthState> emit,
  ) async {
    final result = await _updateDisplayName(event.displayName);
    switch (result) {
      case Success(:final value):
        emit(state.copyWith(user: value, failure: null));
      case Err(:final failure):
        emit(state.copyWith(failure: failure));
    }
  }

  Future<void> _onSyncNow(
    _SyncNowRequested event,
    Emitter<AuthState> emit,
  ) async {
    final user = state.user;
    if (user == null) return;
    final epochAtStart = state.sessionEpoch;
    emit(state.copyWith(status: AuthStatus.busy, failure: null, message: null));
    final result = await _syncNow(user.id);
    // Drop stale sync results if user switched/signed out mid-flight.
    if (state.sessionEpoch != epochAtStart) return;
    switch (result) {
      case Success(:final value):
        emit(
          state.copyWith(
            status: AuthStatus.signedIn,
            lastSyncedAt: value.syncedAt,
            message: 'sync_success',
          ),
        );
      case Err(:final failure):
        emit(state.copyWith(status: AuthStatus.signedIn, failure: failure));
    }
  }

  Future<void> _onSignOut(
    _SignOutRequested event,
    Emitter<AuthState> emit,
  ) async {
    emit(state.copyWith(status: AuthStatus.busy, failure: null, message: null));
    await _signOut();
    _talker.cleanHistory();
    emit(
      AuthState(
        status: AuthStatus.signedOut,
        sessionEpoch: state.sessionEpoch.next(),
      ),
    );
  }

  Future<void> _onDeleteAccount(
    _DeleteAccountRequested event,
    Emitter<AuthState> emit,
  ) async {
    emit(state.copyWith(status: AuthStatus.busy, failure: null, message: null));
    final result = await _deleteAccount();
    switch (result) {
      case Success():
        _talker.cleanHistory();
        emit(
          AuthState(
            status: AuthStatus.signedOut,
            sessionEpoch: state.sessionEpoch.next(),
          ),
        );
      case Err(:final failure):
        emit(state.copyWith(status: AuthStatus.signedIn, failure: failure));
    }
  }
}
