import 'package:fitness_tracker/core/commands/command.dart';
import 'package:fitness_tracker/core/usecases/usecase.dart';
import 'package:fitness_tracker/core/utils/typedefs.dart';
import 'package:fitness_tracker/features/body_measurements/domain/entities/body_measurement_entity.dart';
import 'package:fitness_tracker/features/body_measurements/domain/repositories/body_measurements_repository.dart';
import 'package:injectable/injectable.dart';

@injectable
class WatchMeasurementsUseCase
    implements StreamUseCase<List<BodyMeasurementEntity>, NoParams> {
  const WatchMeasurementsUseCase(this._repository);
  final BodyMeasurementsRepository _repository;

  @override
  ResultStream<List<BodyMeasurementEntity>> call(NoParams params) =>
      _repository.watchMeasurements();
}

@injectable
class SaveMeasurementUseCase
    implements UseCase<BodyMeasurementEntity, BodyMeasurementEntity> {
  const SaveMeasurementUseCase(this._repository);
  final BodyMeasurementsRepository _repository;

  @override
  ResultFuture<BodyMeasurementEntity> call(BodyMeasurementEntity params) =>
      _repository.saveMeasurement(params);
}

@injectable
class DeleteMeasurementUseCase implements UseCase<void, MeasurementId> {
  const DeleteMeasurementUseCase(this._repository);
  final BodyMeasurementsRepository _repository;

  @override
  ResultVoid call(MeasurementId params) => _repository.deleteMeasurement(params);
}

@injectable
class RestoreMeasurementUseCase
    implements UseCase<void, BodyMeasurementEntity> {
  const RestoreMeasurementUseCase(this._repository);
  final BodyMeasurementsRepository _repository;

  @override
  ResultVoid call(BodyMeasurementEntity params) =>
      _repository.restoreMeasurement(params);
}

class DeleteMeasurementCommand implements UndoableCommand {
  const DeleteMeasurementCommand({
    required this._deleteMeasurement,
    required this._restoreMeasurement,
    required this.measurement,
  });

  final DeleteMeasurementUseCase _deleteMeasurement;
  final RestoreMeasurementUseCase _restoreMeasurement;
  final BodyMeasurementEntity measurement;

  @override
  String get label => 'Delete measurement';

  @override
  ResultVoid execute() => _deleteMeasurement(measurement.id);

  @override
  ResultVoid undo() => _restoreMeasurement(measurement);
}
