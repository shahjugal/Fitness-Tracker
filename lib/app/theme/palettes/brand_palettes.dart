import 'package:flutter/material.dart';

/// Private raw color palettes. Never import from `features/*`.
final class BrandPalette {
  const BrandPalette({
    required this.seed,
    required this.surfaceElevatedLight,
    required this.surfaceElevatedDark,
    required this.mutedLight,
    required this.mutedDark,
    required this.successLight,
    required this.successDark,
    required this.warningLight,
    required this.warningDark,
    required this.borderLight,
    required this.borderDark,
    required this.prBadgeLight,
    required this.prBadgeDark,
  });

  final Color seed;
  final Color surfaceElevatedLight;
  final Color surfaceElevatedDark;
  final Color mutedLight;
  final Color mutedDark;
  final Color successLight;
  final Color successDark;
  final Color warningLight;
  final Color warningDark;
  final Color borderLight;
  final Color borderDark;
  final Color prBadgeLight;
  final Color prBadgeDark;

  static const athleticBlue = BrandPalette(
    seed: Color(0xFF1D6EF2),
    surfaceElevatedLight: Color(0xFFFFFFFF),
    surfaceElevatedDark: Color(0xFF1A1F28),
    mutedLight: Color(0xFF5A6577),
    mutedDark: Color(0xFF9AA7B8),
    successLight: Color(0xFF16794B),
    successDark: Color(0xFF4ADE80),
    warningLight: Color(0xFFB45309),
    warningDark: Color(0xFFFBBF24),
    borderLight: Color(0xFFDCE3ED),
    borderDark: Color(0xFF2B3444),
    prBadgeLight: Color(0xFF92400E),
    prBadgeDark: Color(0xFFFCD34D),
  );

  static const emeraldPulse = BrandPalette(
    seed: Color(0xFF0F766E),
    surfaceElevatedLight: Color(0xFFFFFFFF),
    surfaceElevatedDark: Color(0xFF132120),
    mutedLight: Color(0xFF4B6260),
    mutedDark: Color(0xFF95B1AE),
    successLight: Color(0xFF15803D),
    successDark: Color(0xFF4ADE80),
    warningLight: Color(0xFFB45309),
    warningDark: Color(0xFFFBBF24),
    borderLight: Color(0xFFCFE0DE),
    borderDark: Color(0xFF243B39),
    prBadgeLight: Color(0xFF9A3412),
    prBadgeDark: Color(0xFFFDBA74),
  );

  static const highContrast = BrandPalette(
    seed: Color(0xFF0052CC),
    surfaceElevatedLight: Color(0xFFFFFFFF),
    surfaceElevatedDark: Color(0xFF0D0D0D),
    mutedLight: Color(0xFF222222),
    mutedDark: Color(0xFFE5E5E5),
    successLight: Color(0xFF005C2B),
    successDark: Color(0xFF6EE7B7),
    warningLight: Color(0xFF7C2D12),
    warningDark: Color(0xFFFDE047),
    borderLight: Color(0xFF000000),
    borderDark: Color(0xFFFFFFFF),
    prBadgeLight: Color(0xFF7C2D12),
    prBadgeDark: Color(0xFFFDE047),
  );
}
