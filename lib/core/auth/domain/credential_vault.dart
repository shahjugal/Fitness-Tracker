import 'package:fitness_tracker/core/auth/domain/auth_ids.dart';

final class TokenBundle {
  const TokenBundle({
    required this.accessToken,
    this.refreshToken,
    this.expiresAt,
  });

  final String accessToken;
  final String? refreshToken;
  final DateTime? expiresAt;

  bool get isExpired {
    final expiry = expiresAt;
    if (expiry == null) return false;
    return DateTime.now().toUtc().isAfter(
          expiry.subtract(const Duration(seconds: 60)),
        );
  }
}

/// Pure-Dart credential storage contract. Swap between RAM-only (mock/Web),
/// namespaced SecureStorage, or envelope-encrypted Drift/Hive without editing
/// domain or presentation code.
abstract interface class CredentialVault {
  Future<void> write(CredentialKey key, TokenBundle bundle);
  Future<TokenBundle?> read(CredentialKey key);
  Future<void> delete(CredentialKey key);
  Future<void> clearUser(UserId userId);
  Future<void> clearAll();
}
