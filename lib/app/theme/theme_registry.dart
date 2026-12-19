import 'package:fitness_tracker/app/theme/app_theme_id.dart';
import 'package:fitness_tracker/app/theme/components/app_component_themes.dart';
import 'package:fitness_tracker/app/theme/palettes/brand_palettes.dart';
import 'package:fitness_tracker/app/theme/tokens/app_color_tokens.dart';
import 'package:fitness_tracker/app/theme/tokens/app_spacing_tokens.dart';
import 'package:flutter/material.dart';

abstract final class ThemeRegistry {
  static BrandPalette _paletteFor(AppThemeId id) => switch (id) {
        AppThemeId.athleticBlue => BrandPalette.athleticBlue,
        AppThemeId.emeraldPulse => BrandPalette.emeraldPulse,
        AppThemeId.highContrast => BrandPalette.highContrast,
      };

  static ThemeData build(AppThemeId id, Brightness brightness) {
    final palette = _paletteFor(id);
    final isLight = brightness == Brightness.light;
    final colorScheme = ColorScheme.fromSeed(
      seedColor: palette.seed,
      brightness: brightness,
      contrastLevel: id == AppThemeId.highContrast ? 1.0 : 0.0,
    );
    final colorTokens = AppColorTokens(
      surfaceElevated:
          isLight ? palette.surfaceElevatedLight : palette.surfaceElevatedDark,
      textMuted: isLight ? palette.mutedLight : palette.mutedDark,
      success: isLight ? palette.successLight : palette.successDark,
      warning: isLight ? palette.warningLight : palette.warningDark,
      border: isLight ? palette.borderLight : palette.borderDark,
      prBadge: isLight ? palette.prBadgeLight : palette.prBadgeDark,
      setWarmup: isLight ? palette.warningLight : palette.warningDark,
      setFailure: colorScheme.error,
      setDrop: colorScheme.tertiary,
    );

    return AppComponentThemes.apply(
      colorScheme: colorScheme,
      colorTokens: colorTokens,
      spacingTokens: const AppSpacingTokens(),
    );
  }
}
