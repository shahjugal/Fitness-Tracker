import 'package:fitness_tracker/app/theme/tokens/app_color_tokens.dart';
import 'package:fitness_tracker/app/theme/tokens/app_spacing_tokens.dart';
import 'package:flutter/material.dart';

abstract final class AppComponentThemes {
  static ThemeData apply({
    required ColorScheme colorScheme,
    required AppColorTokens colorTokens,
    required AppSpacingTokens spacingTokens,
  }) {
    final radiusMd = BorderRadius.circular(spacingTokens.radiusMd);
    final radiusSm = BorderRadius.circular(spacingTokens.radiusSm);

    return ThemeData(
      useMaterial3: true,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: colorScheme.surface,
      extensions: [colorTokens, spacingTokens],
      appBarTheme: AppBarTheme(
        centerTitle: false,
        elevation: 0,
        scrolledUnderElevation: 0.5,
        backgroundColor: colorScheme.surface,
        foregroundColor: colorScheme.onSurface,
      ),
      cardTheme: CardThemeData(
        color: colorTokens.surfaceElevated,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: radiusMd,
          side: BorderSide(color: colorTokens.border),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size(0, 48),
          shape: RoundedRectangleBorder(borderRadius: radiusSm),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: const Size(0, 48),
          side: BorderSide(color: colorTokens.border),
          shape: RoundedRectangleBorder(borderRadius: radiusSm),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: colorScheme.surfaceContainerLowest,
        contentPadding: EdgeInsets.symmetric(
          horizontal: spacingTokens.md,
          vertical: spacingTokens.sm + 4,
        ),
        border: OutlineInputBorder(
          borderRadius: radiusSm,
          borderSide: BorderSide(color: colorTokens.border),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: radiusSm,
          borderSide: BorderSide(color: colorTokens.border),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: radiusSm,
          borderSide: BorderSide(color: colorScheme.primary, width: 1.5),
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        height: 68,
        backgroundColor: colorTokens.surfaceElevated,
        indicatorColor: colorScheme.primaryContainer,
        labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
      ),
      snackBarTheme: const SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
      ),
    );
  }
}
