import 'dart:async';

import 'package:fitness_tracker/core/utils/result.dart';
import 'package:fitness_tracker/features/settings/domain/entities/user_preferences_entity.dart';
import 'package:fitness_tracker/features/settings/domain/usecases/settings_usecases.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

@lazySingleton
class SettingsCubit extends Cubit<UserPreferencesEntity> {
  SettingsCubit(this._load, this._save) : super(const UserPreferencesEntity());

  final LoadPreferencesUseCase _load;
  final SavePreferencesUseCase _save;

  Future<void> load() async {
    final result = await _load();
    switch (result) {
      case Success(:final value):
        emit(value);
      case Err():
        break;
    }
  }

  Future<void> setWeightUnit(WeightUnit unit) async {
    final next = state.copyWith(weightUnit: unit);
    emit(next);
    unawaited(_save(next));
  }

  Future<void> setLengthUnit(LengthUnit unit) async {
    final next = state.copyWith(lengthUnit: unit);
    emit(next);
    unawaited(_save(next));
  }

  Future<void> setDefaultRestSeconds(int seconds) async {
    final next = state.copyWith(defaultRestSeconds: seconds.clamp(15, 600));
    emit(next);
    unawaited(_save(next));
  }

  Future<void> setAutoStartRestTimer({required bool enabled}) async {
    final next = state.copyWith(autoStartRestTimer: enabled);
    emit(next);
    unawaited(_save(next));
  }
}
