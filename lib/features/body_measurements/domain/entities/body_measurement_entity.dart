import 'package:freezed_annotation/freezed_annotation.dart';

part 'body_measurement_entity.freezed.dart';

extension type const MeasurementId(String value);

enum MeasurementMetric {
  weight('Weight'),
  bodyFat('Body Fat %'),
  waist('Waist'),
  chest('Chest'),
  arms('Right Arm'),
  thighs('Right Thigh'),
  hips('Hips'),
  shoulders('Shoulders');

  MeasurementMetric(this.displayName);
  final String displayName;
}

@freezed
abstract class BodyMeasurementEntity with _$BodyMeasurementEntity {
  const factory BodyMeasurementEntity({
    required MeasurementId id,
    required DateTime recordedAt,
    double? weightKg,
    double? bodyFatPercent,
    double? neckCm,
    double? shouldersCm,
    double? chestCm,
    double? waistCm,
    double? hipsCm,
    double? leftArmCm,
    double? rightArmCm,
    double? leftThighCm,
    double? rightThighCm,
    double? calvesCm,
    @Default('') String notes,
  }) = _BodyMeasurementEntity;

  const BodyMeasurementEntity._();

  double? valueForMetric(MeasurementMetric metric) => switch (metric) {
        MeasurementMetric.weight => weightKg,
        MeasurementMetric.bodyFat => bodyFatPercent,
        MeasurementMetric.waist => waistCm,
        MeasurementMetric.chest => chestCm,
        MeasurementMetric.arms => rightArmCm,
        MeasurementMetric.thighs => rightThighCm,
        MeasurementMetric.hips => hipsCm,
        MeasurementMetric.shoulders => shouldersCm,
      };
}
