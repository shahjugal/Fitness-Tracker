import 'dart:convert';

import 'package:fitness_tracker/core/auth/domain/auth_ids.dart';
import 'package:fitness_tracker/core/auth/domain/credential_vault.dart';
import 'package:fitness_tracker/core/storage/secure_storage_service.dart';
import 'package:injectable/injectable.dart';

@Environment('mock')
@LazySingleton(as: CredentialVault)
class InMemoryCredentialVault implements CredentialVault {
  final Map<CredentialKey, TokenBundle> _tokens = {};

  @override
  Future<void> write(CredentialKey key, TokenBundle bundle) async {
    _tokens[key] = bundle;
  }

  @override
  Future<TokenBundle?> read(CredentialKey key) async => _tokens[key];

  @override
  Future<void> delete(CredentialKey key) async {
    _tokens.remove(key);
  }

  @override
  Future<void> clearUser(UserId userId) async {
    _tokens.removeWhere((key, _) => key.userId == userId);
  }

  @override
  Future<void> clearAll() async {
    _tokens.clear();
  }
}

@LazySingleton(as: CredentialVault, env: ['dev', 'staging', 'prod', 'rest'])
class SecureCredentialVault implements CredentialVault {
  SecureCredentialVault(this._storage);

  final SecureStorageService _storage;
  final Set<CredentialKey> _knownKeys = {};

  @override
  Future<void> write(CredentialKey key, TokenBundle bundle) async {
    final payload = jsonEncode({
      'access': bundle.accessToken,
      'refresh': bundle.refreshToken,
      'expires_at': bundle.expiresAt?.toUtc().toIso8601String(),
    });
    await _storage.write(key.namespace, payload);
    _knownKeys.add(key);
  }

  @override
  Future<TokenBundle?> read(CredentialKey key) async {
    final raw = await _storage.read(key.namespace);
    if (raw == null || raw.isEmpty) return null;
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! Map<String, Object?>) return null;
      final access = decoded['access'];
      if (access is! String) return null;
      final refresh = decoded['refresh'];
      final expiresRaw = decoded['expires_at'];
      return TokenBundle(
        accessToken: access,
        refreshToken: refresh is String ? refresh : null,
        expiresAt:
            expiresRaw is String ? DateTime.tryParse(expiresRaw) : null,
      );
    } on Object {
      return null;
    }
  }

  @override
  Future<void> delete(CredentialKey key) async {
    await _storage.delete(key.namespace);
    _knownKeys.remove(key);
  }

  @override
  Future<void> clearUser(UserId userId) async {
    final matching = _knownKeys.where((k) => k.userId == userId).toList();
    for (final key in matching) {
      await delete(key);
    }
  }

  @override
  Future<void> clearAll() async {
    await _storage.clear();
    _knownKeys.clear();
  }
}
