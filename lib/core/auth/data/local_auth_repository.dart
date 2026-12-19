import 'dart:async';

import 'package:fitness_tracker/core/auth/domain/auth_ids.dart';
import 'package:fitness_tracker/core/auth/domain/auth_repository.dart';
import 'package:fitness_tracker/core/auth/domain/auth_user_entity.dart';
import 'package:fitness_tracker/core/auth/domain/credential_vault.dart';
import 'package:fitness_tracker/core/error/failures.dart';
import 'package:fitness_tracker/core/utils/result.dart';
import 'package:fitness_tracker/core/utils/typedefs.dart';
import 'package:injectable/injectable.dart';

@Environment('mock')
@LazySingleton(as: AuthRepository)
class LocalAuthRepository implements AuthRepository {
  LocalAuthRepository(this._vault);

  final CredentialVault _vault;
  final StreamController<Result<AuthUserEntity?, Failure>> _controller =
      StreamController<Result<AuthUserEntity?, Failure>>.broadcast();
  final Map<String, ({String password, AuthUserEntity user})> _accounts = {};
  AuthUserEntity? _current;

  static const ServiceId _primaryService = ServiceId('primary_auth');

  void _emit() {
    if (!_controller.isClosed) {
      _controller.add(Result.success(_current));
    }
  }

  @override
  ResultStream<AuthUserEntity?> watchCurrentUser() async* {
    yield Result.success(_current);
    yield* _controller.stream;
  }

  @override
  ResultFuture<AuthUserEntity?> getCurrentUser() async =>
      Result.success(_current);

  @override
  ResultFuture<AuthUserEntity> signInWithEmail({
    required String email,
    required String password,
  }) async {
    final key = email.trim().toLowerCase();
    if (key.isEmpty || password.length < 6) {
      return const Result.failure(
        ValidationFailure(
          message: 'Enter a valid email and password (6+ characters).',
        ),
      );
    }
    final existing = _accounts[key];
    if (existing != null && existing.password != password) {
      return const Result.failure(
        UnauthorizedFailure(message: 'Incorrect email or password.'),
      );
    }
    final user = existing?.user ??
        AuthUserEntity(
          id: UserId('mock_${key.hashCode}'),
          displayName: key.split('@').first,
          email: key,
          provider: AuthProviderKind.mock,
          emailVerified: true,
          createdAt: DateTime.now().toUtc(),
        );
    _accounts[key] = (password: password, user: user);
    _current = user;
    await _vault.write(
      CredentialKey(userId: user.id, serviceId: _primaryService),
      TokenBundle(
        accessToken: 'mock-access-${user.id.value}',
        refreshToken: 'mock-refresh-${user.id.value}',
        expiresAt: DateTime.now().toUtc().add(const Duration(hours: 1)),
      ),
    );
    _emit();
    return Result.success(user);
  }

  @override
  ResultFuture<AuthUserEntity> signUpWithEmail({
    required String email,
    required String password,
    required String displayName,
  }) async {
    final key = email.trim().toLowerCase();
    if (key.isEmpty || password.length < 6 || displayName.trim().isEmpty) {
      return const Result.failure(
        ValidationFailure(
          message: 'Name, valid email, and 6+ character password are required.',
        ),
      );
    }
    if (_accounts.containsKey(key)) {
      return const Result.failure(
        ValidationFailure(message: 'An account with this email already exists.'),
      );
    }
    final user = AuthUserEntity(
      id: UserId('mock_${DateTime.now().microsecondsSinceEpoch}'),
      displayName: displayName.trim(),
      email: key,
      provider: AuthProviderKind.mock,
      createdAt: DateTime.now().toUtc(),
    );
    _accounts[key] = (password: password, user: user);
    _current = user;
    await _vault.write(
      CredentialKey(userId: user.id, serviceId: _primaryService),
      TokenBundle(
        accessToken: 'mock-access-${user.id.value}',
        refreshToken: 'mock-refresh-${user.id.value}',
      ),
    );
    _emit();
    return Result.success(user);
  }

  @override
  ResultFuture<AuthUserEntity> continueAsGuest() async {
    final user = AuthUserEntity(
      id: const UserId('guest_local'),
      displayName: 'Local Athlete',
      provider: AuthProviderKind.guest,
      createdAt: DateTime.now().toUtc(),
    );
    _current = user;
    _emit();
    return Result.success(user);
  }

  @override
  ResultVoid sendPasswordResetEmail(String email) async {
    if (email.trim().isEmpty) {
      return const Result.failure(
        ValidationFailure(message: 'Email is required.'),
      );
    }
    return const Result.success(null);
  }

  @override
  ResultFuture<AuthUserEntity> updateDisplayName(String displayName) async {
    final current = _current;
    if (current == null) {
      return const Result.failure(UnauthorizedFailure(message: 'Not signed in.'));
    }
    if (displayName.trim().isEmpty) {
      return const Result.failure(
        ValidationFailure(message: 'Display name cannot be empty.'),
      );
    }
    final updated = current.copyWith(displayName: displayName.trim());
    _current = updated;
    if (current.email case final email?) {
      final record = _accounts[email];
      if (record != null) {
        _accounts[email] = (password: record.password, user: updated);
      }
    }
    _emit();
    return Result.success(updated);
  }

  @override
  ResultVoid signOut() async {
    final current = _current;
    if (current != null) {
      await _vault.clearUser(current.id);
    }
    _current = null;
    _emit();
    return const Result.success(null);
  }

  @override
  ResultVoid deleteAccount() async {
    final current = _current;
    if (current == null) return const Result.success(null);
    if (current.email case final email?) {
      _accounts.remove(email);
    }
    await _vault.clearUser(current.id);
    _current = null;
    _emit();
    return const Result.success(null);
  }
}
