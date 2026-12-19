import 'package:freezed_annotation/freezed_annotation.dart';

part 'user_preferences_entity.freezed.dart';

enum WeightUnit {
  kg('kg'),
  lb('lb');

  WeightUnit(this.label);
  final String label;

  static const double _lbPerKg = 2.2046226218;

  double fromKg(double kg) => this == WeightUnit.kg ? kg : kg * _lbPerKg;
  double toKg(double value) => this == WeightUnit.kg ? value : value / _lbPerKg;

  String format(double kg, {int decimals = 1}) {
    final converted = fromKg(kg);
    final formatted = converted == converted.roundToDouble()
        ? converted.toStringAsFixed(0)
        : converted.toStringAsFixed(decimals);
    return '$formatted $label';
  }
}

enum LengthUnit {
  cm('cm'),
  inch('in');

  LengthUnit(this.label);
  final String label;

  static const double _cmPerInch = 2.54;

  double fromCm(double cm) => this == LengthUnit.cm ? cm : cm / _cmPerInch;
  double toCm(double value) => this == LengthUnit.cm ? value : value * _cmPerInch;

  String format(double cm) => '${fromCm(cm).toStringAsFixed(1)} $label';
}

@freezed
abstract class UserPreferencesEntity with _$UserPreferencesEntity {
  const factory UserPreferencesEntity({
    @Default(WeightUnit.kg) WeightUnit weightUnit,
    @Default(LengthUnit.cm) LengthUnit lengthUnit,
    @Default(90) int defaultRestSeconds,
    @Default(true) bool autoStartRestTimer,
  }) = _UserPreferencesEntity;
}
