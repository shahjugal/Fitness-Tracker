import 'package:fitness_tracker/core/storage/secure_storage_service.dart';

class _StubSecureStorageService implements SecureStorageService {
  final Map<String, String> _values = {};

  @override
  Future<void> write(String key, String value) async => _values[key] = value;

  @override
  Future<String?> read(String key) async => _values[key];

  @override
  Future<void> delete(String key) async => _values.remove(key);

  @override
  Future<void> clear() async => _values.clear();
}

SecureStorageService createSecureStorageService() => _StubSecureStorageService();
