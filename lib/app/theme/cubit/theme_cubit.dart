import 'dart:async';

import 'package:fitness_tracker/app/theme/app_theme_id.dart';
import 'package:fitness_tracker/core/storage/preferences_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

@immutable
final class ThemeState {
  const ThemeState({
    this.themeId = AppThemeId.athleticBlue,
    this.themeMode = ThemeMode.system,
  });

  final AppThemeId themeId;
  final ThemeMode themeMode;

  ThemeState copyWith({
    AppThemeId? themeId,
    ThemeMode? themeMode,
  }) =>
      ThemeState(
        themeId: themeId ?? this.themeId,
        themeMode: themeMode ?? this.themeMode,
      );

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ThemeState &&
          other.themeId == themeId &&
          other.themeMode == themeMode;

  @override
  int get hashCode => Object.hash(themeId, themeMode);
}

@lazySingleton
class ThemeCubit extends Cubit<ThemeState> {
  ThemeCubit(this._prefs) : super(const ThemeState());

  static const _themeIdKey = 'theme.id';
  static const _themeModeKey = 'theme.mode';

  final PreferencesService _prefs;

  Future<void> load() async {
    final storedId = await _prefs.getString(_themeIdKey);
    final storedMode = await _prefs.getString(_themeModeKey);
    emit(
      ThemeState(
        themeId: AppThemeId.fromStorageKey(storedId),
        themeMode: _parseMode(storedMode),
      ),
    );
  }

  Future<void> setThemeId(AppThemeId themeId) async {
    emit(state.copyWith(themeId: themeId));
    await _prefs.setString(_themeIdKey, themeId.name);
  }

  Future<void> setThemeMode(ThemeMode themeMode) async {
    emit(state.copyWith(themeMode: themeMode));
    unawaited(_prefs.setString(_themeModeKey, themeMode.name));
  }

  static ThemeMode _parseMode(String? raw) => switch (raw) {
        'light' => ThemeMode.light,
        'dark' => ThemeMode.dark,
        _ => ThemeMode.system,
      };
}
