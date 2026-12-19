import 'package:fitness_tracker/core/utils/typedefs.dart';
import 'package:fitness_tracker/features/body_measurements/domain/entities/body_measurement_entity.dart';

abstract interface class BodyMeasurementsRepository {
  ResultStream<List<BodyMeasurementEntity>> watchMeasurements();
  ResultFuture<List<BodyMeasurementEntity>> getMeasurements();
  ResultFuture<BodyMeasurementEntity> saveMeasurement(
    BodyMeasurementEntity measurement,
  );
  ResultVoid deleteMeasurement(MeasurementId id);
  ResultVoid restoreMeasurement(BodyMeasurementEntity measurement);
}
