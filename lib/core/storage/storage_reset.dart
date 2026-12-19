import 'package:fitness_tracker/core/storage/database/app_database.dart';
import 'package:fitness_tracker/core/storage/preferences_service.dart';
import 'package:fitness_tracker/core/storage/secure_storage_service.dart';

Future<void> resetAllLocalStorages({
  required PreferencesService preferences,
  required SecureStorageService secureStorage,
  AppDatabase? database,
}) async {
  await preferences.clear();
  await secureStorage.clear();
  await database?.clearAllData();
}
