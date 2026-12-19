import 'package:fitness_tracker/core/utils/typedefs.dart';
import 'package:fitness_tracker/features/exercises/domain/entities/exercise_enums.dart';
import 'package:fitness_tracker/features/workout_log/domain/entities/workout_session_entity.dart';

abstract interface class WorkoutLogRepository {
  ResultFuture<WorkoutSessionEntity?> getActiveWorkout();
  ResultFuture<WorkoutSessionEntity> saveActiveWorkout(
    WorkoutSessionEntity session,
  );
  ResultVoid discardActiveWorkout(WorkoutId id);
  ResultFuture<WorkoutSessionEntity> finishWorkout(
    WorkoutSessionEntity session,
  );
  ResultStream<List<WorkoutSessionEntity>> watchHistory();
  ResultFuture<List<WorkoutSessionEntity>> getHistory();
  ResultFuture<WorkoutSessionEntity> getWorkoutById(WorkoutId id);
  ResultVoid deleteWorkout(WorkoutId id);
  ResultVoid restoreWorkout(WorkoutSessionEntity session);
  ResultFuture<int> importWorkouts(List<WorkoutSessionEntity> sessions);
  ResultFuture<List<ExerciseHistoryEntry>> getExerciseHistory(
    ExerciseId exerciseId,
  );
}
