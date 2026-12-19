import 'package:fitness_tracker/features/body_measurements/domain/entities/body_measurement_entity.dart';

abstract final class BodyMeasurementSeedCatalog {
  static List<BodyMeasurementEntity> defaults() {
    final now = DateTime.now().toUtc();
    final base = DateTime.utc(now.year, now.month, now.day, 8);
    return [
      BodyMeasurementEntity(
        id: const MeasurementId('bm_seed_1'),
        recordedAt: base.subtract(const Duration(days: 28)),
        weightKg: 78.4,
        bodyFatPercent: 18.2,
        waistCm: 84,
        chestCm: 99.5,
        rightArmCm: 34.5,
        rightThighCm: 56,
        notes: 'Starting baseline',
      ),
      BodyMeasurementEntity(
        id: const MeasurementId('bm_seed_2'),
        recordedAt: base.subtract(const Duration(days: 21)),
        weightKg: 77.9,
        bodyFatPercent: 17.8,
        waistCm: 83.2,
        chestCm: 99.8,
        rightArmCm: 34.6,
        rightThighCm: 56.2,
      ),
      BodyMeasurementEntity(
        id: const MeasurementId('bm_seed_3'),
        recordedAt: base.subtract(const Duration(days: 14)),
        weightKg: 77.3,
        bodyFatPercent: 17.4,
        waistCm: 82.6,
        chestCm: 100.1,
        rightArmCm: 34.8,
        rightThighCm: 56.5,
      ),
      BodyMeasurementEntity(
        id: const MeasurementId('bm_seed_4'),
        recordedAt: base.subtract(const Duration(days: 7)),
        weightKg: 76.9,
        bodyFatPercent: 17,
        waistCm: 82,
        chestCm: 100.4,
        rightArmCm: 35,
        rightThighCm: 56.8,
      ),
      BodyMeasurementEntity(
        id: const MeasurementId('bm_seed_5'),
        recordedAt: base.subtract(const Duration(days: 1)),
        weightKg: 76.5,
        bodyFatPercent: 16.7,
        waistCm: 81.5,
        chestCm: 100.8,
        rightArmCm: 35.1,
        rightThighCm: 57,
        notes: 'Morning fasted check-in',
      ),
    ];
  }
}
