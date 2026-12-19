import 'package:fitness_tracker/core/utils/typedefs.dart';
import 'package:fitness_tracker/features/settings/domain/entities/user_preferences_entity.dart';

abstract interface class SettingsRepository {
  ResultFuture<UserPreferencesEntity> loadPreferences();
  ResultVoid savePreferences(UserPreferencesEntity prefs);
}
