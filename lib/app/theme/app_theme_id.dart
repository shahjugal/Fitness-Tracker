enum AppThemeId {
  athleticBlue,
  emeraldPulse,
  highContrast;

  static AppThemeId fromStorageKey(String? raw) {
    for (final value in AppThemeId.values) {
      if (value.name == raw) return value;
    }
    return AppThemeId.athleticBlue;
  }
}
