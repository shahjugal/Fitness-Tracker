import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart' as fb;
import 'package:firebase_core/firebase_core.dart';
import 'package:fitness_tracker/core/auth/domain/auth_ids.dart';
import 'package:fitness_tracker/core/auth/domain/auth_repository.dart';
import 'package:fitness_tracker/core/auth/domain/auth_user_entity.dart';
import 'package:fitness_tracker/core/auth/domain/credential_vault.dart';
import 'package:fitness_tracker/core/error/failures.dart';
import 'package:fitness_tracker/core/logging/app_logger.dart';
import 'package:fitness_tracker/core/storage/preferences_service.dart';
import 'package:fitness_tracker/core/utils/result.dart';
import 'package:fitness_tracker/core/utils/typedefs.dart';
import 'package:injectable/injectable.dart';

/// Firebase Auth adapter (`dev` / `staging` / `prod`).
/// Safely guards unconfigured Firebase projects (before `flutterfire configure`)
/// and supports offline Local Guest mode persisted via [PreferencesService].
@LazySingleton(as: AuthRepository, env: ['dev', 'staging', 'prod'])
class FirebaseAuthRepository implements AuthRepository {
  FirebaseAuthRepository(this._prefs, this._vault, this._logger);

  static const String _guestEnabledKey = 'auth.guest_enabled';
  static const String _guestNameKey = 'auth.guest_display_name';
  static const ServiceId _firebaseService = ServiceId('firebase_auth');

  final PreferencesService _prefs;
  final CredentialVault _vault;
  final AppLogger _logger;
  final StreamController<Result<AuthUserEntity?, Failure>> _guestController =
      StreamController<Result<AuthUserEntity?, Failure>>.broadcast();

  bool get _isFirebaseReady => Firebase.apps.isNotEmpty;

  fb.FirebaseAuth? get _auth => _isFirebaseReady ? fb.FirebaseAuth.instance : null;

  AuthUserEntity _mapFirebaseUser(fb.User user) {
    final trimmedName = user.displayName?.trim();
    return AuthUserEntity(
      id: UserId(user.uid),
      displayName: (trimmedName != null && trimmedName.isNotEmpty)
          ? trimmedName
          : (user.email?.split('@').first ?? 'Athlete'),
      email: user.email,
      emailVerified: user.emailVerified,
      provider: AuthProviderKind.firebase,
      createdAt: user.metadata.creationTime,
    );
  }

  Future<AuthUserEntity?> _readGuestUser() async {
    final enabled = await _prefs.getBool(_guestEnabledKey) ?? false;
    if (!enabled) return null;
    final name = await _prefs.getString(_guestNameKey) ?? 'Local Athlete';
    return AuthUserEntity(
      id: const UserId('guest_local'),
      displayName: name,
      provider: AuthProviderKind.guest,
    );
  }

  Failure _mapFirebaseError(fb.FirebaseAuthException e) => switch (e.code) {
        'invalid-credential' ||
        'wrong-password' ||
        'user-not-found' =>
          const UnauthorizedFailure(message: 'Incorrect email or password.'),
        'email-already-in-use' => const ValidationFailure(
            message: 'An account with this email already exists.',
          ),
        'weak-password' => const ValidationFailure(
            message: 'Password is too weak (use at least 6 characters).',
          ),
        'invalid-email' =>
          const ValidationFailure(message: 'Please enter a valid email.'),
        'requires-recent-login' => const UnauthorizedFailure(
            message: 'Please sign in again before deleting your account.',
          ),
        'network-request-failed' => const NetworkFailure(),
        _ => ServerFailure(message: e.message ?? 'Authentication error'),
      };

  @override
  ResultStream<AuthUserEntity?> watchCurrentUser() async* {
    final auth = _auth;
    if (auth == null) {
      yield Result.success(await _readGuestUser());
      yield* _guestController.stream;
      return;
    }
    yield* auth.authStateChanges().asyncMap((user) async {
      if (user != null) return Result.success(_mapFirebaseUser(user));
      return Result.success(await _readGuestUser());
    });
  }

  @override
  ResultFuture<AuthUserEntity?> getCurrentUser() async {
    final user = _auth?.currentUser;
    if (user != null) return Result.success(_mapFirebaseUser(user));
    return Result.success(await _readGuestUser());
  }

  @override
  ResultFuture<AuthUserEntity> signInWithEmail({
    required String email,
    required String password,
  }) async {
    final auth = _auth;
    if (auth == null) {
      return const Result.failure(
        ValidationFailure(
          message:
              'Firebase is not configured yet. Run "flutterfire configure" '
              'or tap Continue as Local Guest.',
        ),
      );
    }
    try {
      final cred = await auth.signInWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
      final user = cred.user;
      if (user == null) {
        return const Result.failure(
          UnexpectedFailure(message: 'Sign-in returned no user.'),
        );
      }
      await _prefs.setBool(_guestEnabledKey, value: false);
      final idToken = await user.getIdToken();
      if (idToken != null) {
        await _vault.write(
          CredentialKey(userId: UserId(user.uid), serviceId: _firebaseService),
          TokenBundle(
            accessToken: idToken,
            expiresAt: DateTime.now().toUtc().add(const Duration(minutes: 55)),
          ),
        );
      }
      return Result.success(_mapFirebaseUser(user));
    } on fb.FirebaseAuthException catch (e) {
      return Result.failure(_mapFirebaseError(e));
    } on Object catch (e, st) {
      _logger.error('Firebase sign-in failed', e, st);
      return const Result.failure(UnexpectedFailure());
    }
  }

  @override
  ResultFuture<AuthUserEntity> signUpWithEmail({
    required String email,
    required String password,
    required String displayName,
  }) async {
    final auth = _auth;
    if (auth == null) {
      return const Result.failure(
        ValidationFailure(
          message:
              'Firebase is not configured yet. Run "flutterfire configure" '
              'or tap Continue as Local Guest.',
        ),
      );
    }
    try {
      final cred = await auth.createUserWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
      final user = cred.user;
      if (user == null) {
        return const Result.failure(
          UnexpectedFailure(message: 'Sign-up returned no user.'),
        );
      }
      if (displayName.trim().isNotEmpty) {
        await user.updateDisplayName(displayName.trim());
      }
      await user.sendEmailVerification();
      await _prefs.setBool(_guestEnabledKey, value: false);
      return Result.success(_mapFirebaseUser(user).copyWith(
        displayName: displayName.trim(),
      ));
    } on fb.FirebaseAuthException catch (e) {
      return Result.failure(_mapFirebaseError(e));
    } on Object catch (e, st) {
      _logger.error('Firebase sign-up failed', e, st);
      return const Result.failure(UnexpectedFailure());
    }
  }

  @override
  ResultFuture<AuthUserEntity> continueAsGuest() async {
    await _prefs.setBool(_guestEnabledKey, value: true);
    final guest = await _readGuestUser() ??
        const AuthUserEntity(
          id: UserId('guest_local'),
          displayName: 'Local Athlete',
          provider: AuthProviderKind.guest,
        );
    _guestController.add(Result.success(guest));
    return Result.success(guest);
  }

  @override
  ResultVoid sendPasswordResetEmail(String email) async {
    final auth = _auth;
    if (auth == null) {
      return const Result.failure(
        ValidationFailure(
          message: 'Firebase is not configured yet.',
        ),
      );
    }
    try {
      await auth.sendPasswordResetEmail(email: email.trim());
      return const Result.success(null);
    } on fb.FirebaseAuthException catch (e) {
      return Result.failure(_mapFirebaseError(e));
    }
  }

  @override
  ResultFuture<AuthUserEntity> updateDisplayName(String displayName) async {
    final trimmed = displayName.trim();
    if (trimmed.isEmpty) {
      return const Result.failure(
        ValidationFailure(message: 'Display name cannot be empty.'),
      );
    }
    final user = _auth?.currentUser;
    if (user != null) {
      try {
        await user.updateDisplayName(trimmed);
        return Result.success(_mapFirebaseUser(user).copyWith(
          displayName: trimmed,
        ));
      } on fb.FirebaseAuthException catch (e) {
        return Result.failure(_mapFirebaseError(e));
      }
    }
    final guest = await _readGuestUser();
    if (guest == null) {
      return const Result.failure(UnauthorizedFailure(message: 'Not signed in.'));
    }
    await _prefs.setString(_guestNameKey, trimmed);
    final updated = guest.copyWith(displayName: trimmed);
    _guestController.add(Result.success(updated));
    return Result.success(updated);
  }

  @override
  ResultVoid signOut() async {
    final current = _auth?.currentUser;
    if (current != null) {
      await _vault.clearUser(UserId(current.uid));
      await _auth?.signOut();
    }
    await _prefs.setBool(_guestEnabledKey, value: false);
    _guestController.add(const Result.success(null));
    return const Result.success(null);
  }

  @override
  ResultVoid deleteAccount() async {
    final current = _auth?.currentUser;
    if (current != null) {
      try {
        await _vault.clearUser(UserId(current.uid));
        await current.delete();
        return const Result.success(null);
      } on fb.FirebaseAuthException catch (e) {
        return Result.failure(_mapFirebaseError(e));
      }
    }
    await _prefs.setBool(_guestEnabledKey, value: false);
    await _prefs.remove(_guestNameKey);
    _guestController.add(const Result.success(null));
    return const Result.success(null);
  }
}
