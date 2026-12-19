import 'package:fitness_tracker/core/storage/secure_storage_service.dart';

class _WebSessionSecureStorageService implements SecureStorageService {
  final Map<String, String> _sessionOnly = {};

  @override
  Future<void> write(String key, String value) async =>
      _sessionOnly[key] = value;

  @override
  Future<String?> read(String key) async => _sessionOnly[key];

  @override
  Future<void> delete(String key) async => _sessionOnly.remove(key);

  @override
  Future<void> clear() async => _sessionOnly.clear();
}

SecureStorageService createSecureStorageService() =>
    _WebSessionSecureStorageService();
