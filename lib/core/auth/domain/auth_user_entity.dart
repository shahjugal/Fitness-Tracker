import 'package:fitness_tracker/core/auth/domain/auth_ids.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'auth_user_entity.freezed.dart';

enum AuthProviderKind {
  guest,
  firebase,
  restApi,
  mock,
}

@freezed
abstract class AuthUserEntity with _$AuthUserEntity {
  const factory AuthUserEntity({
    required UserId id,
    required String displayName,
    required AuthProviderKind provider,
    String? email,
    @Default(false) bool emailVerified,
    DateTime? createdAt,
    DateTime? lastSyncedAt,
  }) = _AuthUserEntity;

  const AuthUserEntity._();

  bool get isGuest => provider == AuthProviderKind.guest;
}
