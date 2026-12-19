import 'package:fitness_tracker/app/theme/tokens/app_color_tokens.dart';
import 'package:fitness_tracker/app/theme/tokens/app_spacing_tokens.dart';
import 'package:flutter/material.dart';

extension ThemeContextX on BuildContext {
  AppColorTokens get colors =>
      Theme.of(this).extension<AppColorTokens>() ??
      (throw StateError('AppColorTokens missing from ThemeData.extensions'));

  AppSpacingTokens get spacing =>
      Theme.of(this).extension<AppSpacingTokens>() ??
      (throw StateError('AppSpacingTokens missing from ThemeData.extensions'));

  ColorScheme get colorScheme => Theme.of(this).colorScheme;
  TextTheme get textTheme => Theme.of(this).textTheme;
}
