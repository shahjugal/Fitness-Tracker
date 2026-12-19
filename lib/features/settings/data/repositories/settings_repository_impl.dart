import 'package:fitness_tracker/core/error/failures.dart';
import 'package:fitness_tracker/core/storage/preferences_service.dart';
import 'package:fitness_tracker/core/utils/result.dart';
import 'package:fitness_tracker/core/utils/typedefs.dart';
import 'package:fitness_tracker/features/settings/domain/entities/user_preferences_entity.dart';
import 'package:fitness_tracker/features/settings/domain/repositories/settings_repository.dart';
import 'package:injectable/injectable.dart';

@LazySingleton(as: SettingsRepository)
class SettingsRepositoryImpl implements SettingsRepository {
  const SettingsRepositoryImpl(this._prefs);

  static const _weightUnitKey = 'settings.weight_unit';
  static const _lengthUnitKey = 'settings.length_unit';
  static const _restSecondsKey = 'settings.default_rest_seconds';
  static const _autoRestKey = 'settings.auto_start_rest_timer';

  final PreferencesService _prefs;

  @override
  ResultFuture<UserPreferencesEntity> loadPreferences() async {
    try {
      final weightRaw = await _prefs.getString(_weightUnitKey);
      final lengthRaw = await _prefs.getString(_lengthUnitKey);
      final restSeconds = await _prefs.getInt(_restSecondsKey) ?? 90;
      final autoRest = await _prefs.getBool(_autoRestKey) ?? true;
      return Result.success(
        UserPreferencesEntity(
          weightUnit:
              weightRaw == WeightUnit.lb.name ? WeightUnit.lb : WeightUnit.kg,
          lengthUnit: lengthRaw == LengthUnit.inch.name
              ? LengthUnit.inch
              : LengthUnit.cm,
          defaultRestSeconds: restSeconds.clamp(15, 600),
          autoStartRestTimer: autoRest,
        ),
      );
    } on Object {
      return const Result.failure(CacheFailure());
    }
  }

  @override
  ResultVoid savePreferences(UserPreferencesEntity prefs) async {
    try {
      await _prefs.setString(_weightUnitKey, prefs.weightUnit.name);
      await _prefs.setString(_lengthUnitKey, prefs.lengthUnit.name);
      await _prefs.setInt(_restSecondsKey, prefs.defaultRestSeconds);
      await _prefs.setBool(_autoRestKey, value: prefs.autoStartRestTimer);
      return const Result.success(null);
    } on Object {
      return const Result.failure(CacheFailure());
    }
  }
}
