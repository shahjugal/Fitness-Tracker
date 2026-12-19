import 'package:dio/dio.dart';
import 'package:fitness_tracker/core/auth/domain/auth_ids.dart';
import 'package:fitness_tracker/core/auth/domain/auth_repository.dart';
import 'package:fitness_tracker/core/auth/domain/auth_user_entity.dart';
import 'package:fitness_tracker/core/auth/domain/credential_vault.dart';
import 'package:fitness_tracker/core/error/dio_error_adapter.dart';
import 'package:fitness_tracker/core/error/failures.dart';
import 'package:fitness_tracker/core/utils/result.dart';
import 'package:fitness_tracker/core/utils/typedefs.dart';
import 'package:injectable/injectable.dart';

/// Swap-ready REST API adapter (`env: ['rest']`).
/// When moving off Firebase Auth to your own server, switch the flavor env to
/// `rest` and wire your server endpoints here — zero edits in domain/UI.
@LazySingleton(as: AuthRepository, env: ['rest'])
class RestAuthRepository implements AuthRepository {
  RestAuthRepository(this._dio, this._vault);

  final Dio _dio;
  final CredentialVault _vault;
  AuthUserEntity? _current;

  static const ServiceId _restService = ServiceId('rest_api');

  @override
  ResultStream<AuthUserEntity?> watchCurrentUser() async* {
    yield Result.success(_current);
  }

  @override
  ResultFuture<AuthUserEntity?> getCurrentUser() async =>
      Result.success(_current);

  @override
  ResultFuture<AuthUserEntity> signInWithEmail({
    required String email,
    required String password,
  }) async {
    try {
      final response = await _dio.post<Map<String, Object?>>(
        '/auth/login',
        data: {'email': email.trim(), 'password': password},
      );
      final data = response.data;
      final id = data?['user_id'];
      final token = data?['access_token'];
      if (id is! String || token is! String) {
        return const Result.failure(
          ServerFailure(message: 'Invalid auth response payload.'),
        );
      }
      final user = AuthUserEntity(
        id: UserId(id),
        displayName: (data?['display_name'] as String?) ?? email.split('@').first,
        email: email.trim(),
        provider: AuthProviderKind.restApi,
      );
      await _vault.write(
        CredentialKey(userId: user.id, serviceId: _restService),
        TokenBundle(
          accessToken: token,
          refreshToken: data?['refresh_token'] as String?,
        ),
      );
      _current = user;
      return Result.success(user);
    } on DioException catch (e) {
      return Result.failure(DioErrorAdapter.toFailure(e));
    }
  }

  @override
  ResultFuture<AuthUserEntity> signUpWithEmail({
    required String email,
    required String password,
    required String displayName,
  }) async {
    try {
      await _dio.post<Map<String, Object?>>(
        '/auth/register',
        data: {
          'email': email.trim(),
          'password': password,
          'display_name': displayName.trim(),
        },
      );
      return await signInWithEmail(email: email, password: password);
    } on DioException catch (e) {
      return Result.failure(DioErrorAdapter.toFailure(e));
    }
  }

  @override
  ResultFuture<AuthUserEntity> continueAsGuest() async {
    const guest = AuthUserEntity(
      id: UserId('guest_local'),
      displayName: 'Local Athlete',
      provider: AuthProviderKind.guest,
    );
    _current = guest;
    return const Result.success(guest);
  }

  @override
  ResultVoid sendPasswordResetEmail(String email) async {
    try {
      await _dio.post<void>('/auth/password-reset', data: {'email': email.trim()});
      return const Result.success(null);
    } on DioException catch (e) {
      return Result.failure(DioErrorAdapter.toFailure(e));
    }
  }

  @override
  ResultFuture<AuthUserEntity> updateDisplayName(String displayName) async {
    final current = _current;
    if (current == null) {
      return const Result.failure(UnauthorizedFailure(message: 'Not signed in.'));
    }
    try {
      await _dio.patch<void>(
        '/users/me',
        data: {'display_name': displayName.trim()},
      );
      final updated = current.copyWith(displayName: displayName.trim());
      _current = updated;
      return Result.success(updated);
    } on DioException catch (e) {
      return Result.failure(DioErrorAdapter.toFailure(e));
    }
  }

  @override
  ResultVoid signOut() async {
    final current = _current;
    if (current != null) {
      await _vault.clearUser(current.id);
    }
    _current = null;
    return const Result.success(null);
  }

  @override
  ResultVoid deleteAccount() async {
    final current = _current;
    if (current == null) return const Result.success(null);
    try {
      await _dio.delete<void>('/users/me');
      await _vault.clearUser(current.id);
      _current = null;
      return const Result.success(null);
    } on DioException catch (e) {
      return Result.failure(DioErrorAdapter.toFailure(e));
    }
  }
}
