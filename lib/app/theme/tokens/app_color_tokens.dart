import 'package:flutter/material.dart';

@immutable
final class AppColorTokens extends ThemeExtension<AppColorTokens> {
  const AppColorTokens({
    required this.surfaceElevated,
    required this.textMuted,
    required this.success,
    required this.warning,
    required this.border,
    required this.prBadge,
    required this.setWarmup,
    required this.setFailure,
    required this.setDrop,
  });

  final Color surfaceElevated;
  final Color textMuted;
  final Color success;
  final Color warning;
  final Color border;
  final Color prBadge;
  final Color setWarmup;
  final Color setFailure;
  final Color setDrop;

  @override
  AppColorTokens copyWith({
    Color? surfaceElevated,
    Color? textMuted,
    Color? success,
    Color? warning,
    Color? border,
    Color? prBadge,
    Color? setWarmup,
    Color? setFailure,
    Color? setDrop,
  }) =>
      AppColorTokens(
        surfaceElevated: surfaceElevated ?? this.surfaceElevated,
        textMuted: textMuted ?? this.textMuted,
        success: success ?? this.success,
        warning: warning ?? this.warning,
        border: border ?? this.border,
        prBadge: prBadge ?? this.prBadge,
        setWarmup: setWarmup ?? this.setWarmup,
        setFailure: setFailure ?? this.setFailure,
        setDrop: setDrop ?? this.setDrop,
      );

  @override
  AppColorTokens lerp(ThemeExtension<AppColorTokens>? other, double t) {
    if (other is! AppColorTokens) return this;
    return AppColorTokens(
      surfaceElevated:
          Color.lerp(surfaceElevated, other.surfaceElevated, t) ??
              surfaceElevated,
      textMuted: Color.lerp(textMuted, other.textMuted, t) ?? textMuted,
      success: Color.lerp(success, other.success, t) ?? success,
      warning: Color.lerp(warning, other.warning, t) ?? warning,
      border: Color.lerp(border, other.border, t) ?? border,
      prBadge: Color.lerp(prBadge, other.prBadge, t) ?? prBadge,
      setWarmup: Color.lerp(setWarmup, other.setWarmup, t) ?? setWarmup,
      setFailure: Color.lerp(setFailure, other.setFailure, t) ?? setFailure,
      setDrop: Color.lerp(setDrop, other.setDrop, t) ?? setDrop,
    );
  }
}
