import 'package:fitness_tracker/app/theme/app_theme_id.dart';
import 'package:fitness_tracker/app/theme/cubit/theme_cubit.dart';
import 'package:fitness_tracker/core/storage/in_memory_preferences_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('persists themeId and themeMode and ignores corrupted values', () async {
    final prefs = InMemoryPreferencesService();
    final cubit = ThemeCubit(prefs);

    await cubit.load();
    expect(cubit.state.themeId, AppThemeId.athleticBlue);
    expect(cubit.state.themeMode, ThemeMode.system);

    await cubit.setThemeId(AppThemeId.emeraldPulse);
    await cubit.setThemeMode(ThemeMode.dark);
    expect(cubit.state.themeId, AppThemeId.emeraldPulse);
    expect(cubit.state.themeMode, ThemeMode.dark);

    final reloaded = ThemeCubit(prefs);
    await reloaded.load();
    expect(reloaded.state.themeId, AppThemeId.emeraldPulse);
    expect(reloaded.state.themeMode, ThemeMode.dark);

    await prefs.setString('theme.id', 'unknown_legacy_theme');
    await prefs.setString('theme.mode', 'invalid');
    final recovered = ThemeCubit(prefs);
    await recovered.load();
    expect(recovered.state.themeId, AppThemeId.athleticBlue);
    expect(recovered.state.themeMode, ThemeMode.system);
  });
}
