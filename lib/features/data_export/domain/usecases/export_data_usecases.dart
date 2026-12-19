import 'package:fitness_tracker/core/error/failures.dart';
import 'package:fitness_tracker/core/usecases/usecase.dart';
import 'package:fitness_tracker/core/utils/result.dart';
import 'package:fitness_tracker/core/utils/typedefs.dart';
import 'package:fitness_tracker/features/body_measurements/domain/repositories/body_measurements_repository.dart';
import 'package:fitness_tracker/features/data_export/domain/services/export_share_service.dart';
import 'package:fitness_tracker/features/data_export/domain/services/workout_csv_formatter.dart';
import 'package:fitness_tracker/features/data_export/domain/services/workout_csv_parser.dart';
import 'package:fitness_tracker/features/settings/domain/entities/user_preferences_entity.dart';
import 'package:fitness_tracker/features/workout_log/domain/repositories/workout_log_repository.dart';
import 'package:injectable/injectable.dart';

@injectable
class BuildWorkoutsCsvUseCase implements UseCase<String, WeightUnit> {
  const BuildWorkoutsCsvUseCase(this._workoutLogRepository);
  final WorkoutLogRepository _workoutLogRepository;

  @override
  ResultFuture<String> call(WeightUnit params) async {
    final result = await _workoutLogRepository.getHistory();
    switch (result) {
      case Success(:final value):
        return Result.success(
          WorkoutCsvFormatter.formatWorkouts(value, weightUnit: params),
        );
      case Err(:final failure):
        return Result.failure(failure);
    }
  }
}

@injectable
class BuildMeasurementsCsvUseCase
    implements UseCase<String, ({WeightUnit weightUnit, LengthUnit lengthUnit})> {
  const BuildMeasurementsCsvUseCase(this._measurementsRepository);
  final BodyMeasurementsRepository _measurementsRepository;

  @override
  ResultFuture<String> call(
    ({WeightUnit weightUnit, LengthUnit lengthUnit}) params,
  ) async {
    final result = await _measurementsRepository.getMeasurements();
    switch (result) {
      case Success(:final value):
        return Result.success(
          WorkoutCsvFormatter.formatMeasurements(
            value,
            weightUnit: params.weightUnit,
            lengthUnit: params.lengthUnit,
          ),
        );
      case Err(:final failure):
        return Result.failure(failure);
    }
  }
}

@injectable
class ShareWorkoutsCsvUseCase implements UseCase<void, WeightUnit> {
  const ShareWorkoutsCsvUseCase(this._buildCsv, this._shareService);
  final BuildWorkoutsCsvUseCase _buildCsv;
  final ExportShareService _shareService;

  @override
  ResultVoid call(WeightUnit params) async {
    final built = await _buildCsv(params);
    switch (built) {
      case Success(:final value):
        return await _shareService.shareCsvFile(
          fileName: 'fitness_tracker_workouts.csv',
          csvContent: value,
          subject: 'Fitness Tracker Workouts Export',
        );
      case Err(:final failure):
        return Result.failure(failure);
    }
  }
}

@injectable
class ImportWorkoutsCsvUseCase implements UseCase<int, String> {
  const ImportWorkoutsCsvUseCase(this._workoutLogRepository);
  final WorkoutLogRepository _workoutLogRepository;

  @override
  ResultFuture<int> call(String params) async {
    try {
      final parsed = WorkoutCsvParser.parseWorkouts(params);
      if (parsed.workouts.isEmpty) {
        return const Result.failure(
          ValidationFailure(message: 'No valid workout rows found in CSV.'),
        );
      }
      return await _workoutLogRepository.importWorkouts(parsed.workouts);
    } on FormatException catch (e) {
      return Result.failure(ValidationFailure(message: e.message));
    }
  }
}

@injectable
class ShareMeasurementsCsvUseCase
    implements UseCase<void, ({WeightUnit weightUnit, LengthUnit lengthUnit})> {
  const ShareMeasurementsCsvUseCase(this._buildCsv, this._shareService);
  final BuildMeasurementsCsvUseCase _buildCsv;
  final ExportShareService _shareService;

  @override
  ResultVoid call(
    ({WeightUnit weightUnit, LengthUnit lengthUnit}) params,
  ) async {
    final built = await _buildCsv(params);
    switch (built) {
      case Success(:final value):
        return await _shareService.shareCsvFile(
          fileName: 'fitness_tracker_measurements.csv',
          csvContent: value,
          subject: 'Fitness Tracker Body Measurements Export',
        );
      case Err(:final failure):
        return Result.failure(failure);
    }
  }
}
