import 'package:fitness_tracker/core/usecases/usecase.dart';
import 'package:fitness_tracker/core/utils/result.dart';
import 'package:fitness_tracker/core/utils/typedefs.dart';
import 'package:fitness_tracker/features/exercises/domain/entities/exercise_enums.dart';
import 'package:fitness_tracker/features/workout_log/domain/entities/workout_session_entity.dart';
import 'package:fitness_tracker/features/workout_log/domain/repositories/workout_log_repository.dart';
import 'package:fitness_tracker/features/workout_log/domain/services/workout_stats_calculator.dart';
import 'package:injectable/injectable.dart';

@injectable
class GetActiveWorkoutUseCase implements NoParamsUseCase<WorkoutSessionEntity?> {
  const GetActiveWorkoutUseCase(this._repository);
  final WorkoutLogRepository _repository;

  @override
  ResultFuture<WorkoutSessionEntity?> call() => _repository.getActiveWorkout();
}

@injectable
class SaveActiveWorkoutUseCase
    implements UseCase<WorkoutSessionEntity, WorkoutSessionEntity> {
  const SaveActiveWorkoutUseCase(this._repository);
  final WorkoutLogRepository _repository;

  @override
  ResultFuture<WorkoutSessionEntity> call(WorkoutSessionEntity params) =>
      _repository.saveActiveWorkout(params);
}

@injectable
class DiscardActiveWorkoutUseCase implements UseCase<void, WorkoutId> {
  const DiscardActiveWorkoutUseCase(this._repository);
  final WorkoutLogRepository _repository;

  @override
  ResultVoid call(WorkoutId params) => _repository.discardActiveWorkout(params);
}

@injectable
class FinishWorkoutUseCase
    implements UseCase<WorkoutSessionEntity, WorkoutSessionEntity> {
  const FinishWorkoutUseCase(this._repository);
  final WorkoutLogRepository _repository;

  @override
  ResultFuture<WorkoutSessionEntity> call(WorkoutSessionEntity params) =>
      _repository.finishWorkout(params);
}

@injectable
class WatchWorkoutHistoryUseCase
    implements StreamUseCase<List<WorkoutSessionEntity>, NoParams> {
  const WatchWorkoutHistoryUseCase(this._repository);
  final WorkoutLogRepository _repository;

  @override
  ResultStream<List<WorkoutSessionEntity>> call(NoParams params) =>
      _repository.watchHistory();
}

@injectable
class GetWorkoutByIdUseCase implements UseCase<WorkoutSessionEntity, WorkoutId> {
  const GetWorkoutByIdUseCase(this._repository);
  final WorkoutLogRepository _repository;

  @override
  ResultFuture<WorkoutSessionEntity> call(WorkoutId params) =>
      _repository.getWorkoutById(params);
}

@injectable
class DeleteWorkoutUseCase implements UseCase<void, WorkoutId> {
  const DeleteWorkoutUseCase(this._repository);
  final WorkoutLogRepository _repository;

  @override
  ResultVoid call(WorkoutId params) => _repository.deleteWorkout(params);
}

@injectable
class RestoreWorkoutUseCase implements UseCase<void, WorkoutSessionEntity> {
  const RestoreWorkoutUseCase(this._repository);
  final WorkoutLogRepository _repository;

  @override
  ResultVoid call(WorkoutSessionEntity params) =>
      _repository.restoreWorkout(params);
}

@injectable
class ImportWorkoutsUseCase
    implements UseCase<int, List<WorkoutSessionEntity>> {
  const ImportWorkoutsUseCase(this._repository);
  final WorkoutLogRepository _repository;

  @override
  ResultFuture<int> call(List<WorkoutSessionEntity> params) =>
      _repository.importWorkouts(params);
}

@injectable
class GetExerciseHistoryUseCase
    implements UseCase<List<ExerciseHistoryEntry>, ExerciseId> {
  const GetExerciseHistoryUseCase(this._repository);
  final WorkoutLogRepository _repository;

  @override
  ResultFuture<List<ExerciseHistoryEntry>> call(ExerciseId params) =>
      _repository.getExerciseHistory(params);
}

@injectable
class GetPersonalRecordsUseCase
    implements NoParamsUseCase<Map<ExerciseId, ExercisePersonalRecord>> {
  const GetPersonalRecordsUseCase(this._repository);
  final WorkoutLogRepository _repository;

  @override
  ResultFuture<Map<ExerciseId, ExercisePersonalRecord>> call() async {
    final result = await _repository.getHistory();
    switch (result) {
      case Success(:final value):
        return Result.success(
          WorkoutStatsCalculator.computePersonalRecords(value),
        );
      case Err(:final failure):
        return Result.failure(failure);
    }
  }
}
