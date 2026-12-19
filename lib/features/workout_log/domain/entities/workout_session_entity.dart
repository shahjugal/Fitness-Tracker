import 'package:fitness_tracker/features/exercises/domain/entities/exercise_enums.dart';
import 'package:fitness_tracker/features/routines/domain/entities/routine_entity.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'workout_session_entity.freezed.dart';

extension type const WorkoutId(String value);
extension type const WorkoutExerciseId(String value);
extension type const WorkoutSetId(String value);

enum WorkoutSetType {
  warmup('W', 'Warmup'),
  working('', 'Working'),
  failure('F', 'Failure'),
  drop('D', 'Drop');

  WorkoutSetType(this.shortCode, this.displayName);
  final String shortCode;
  final String displayName;

  static WorkoutSetType fromKey(String key) {
    for (final value in WorkoutSetType.values) {
      if (value.name == key) return value;
    }
    return WorkoutSetType.working;
  }
}

@freezed
abstract class WorkoutSetEntity with _$WorkoutSetEntity {
  const factory WorkoutSetEntity({
    required WorkoutSetId id,
    required int sortOrder,
    @Default(WorkoutSetType.working) WorkoutSetType setType,
    double? weightKg,
    int? reps,
    int? durationSeconds,
    double? rpe,
    @Default(false) bool isCompleted,
  }) = _WorkoutSetEntity;
}

@freezed
abstract class WorkoutExerciseEntity with _$WorkoutExerciseEntity {
  const factory WorkoutExerciseEntity({
    required WorkoutExerciseId id,
    required ExerciseId exerciseId,
    required String exerciseName,
    required int sortOrder,
    @Default(90) int restSeconds,
    String? supersetId,
    @Default('') String notes,
    @Default(<WorkoutSetEntity>[]) List<WorkoutSetEntity> sets,
  }) = _WorkoutExerciseEntity;
}

@freezed
abstract class WorkoutSessionEntity with _$WorkoutSessionEntity {
  const factory WorkoutSessionEntity({
    required WorkoutId id,
    required String name,
    required DateTime startedAt,
    RoutineId? routineId,
    DateTime? finishedAt,
    @Default(false) bool isActive,
    @Default('') String notes,
    @Default(<WorkoutExerciseEntity>[]) List<WorkoutExerciseEntity> exercises,
  }) = _WorkoutSessionEntity;
}

@freezed
abstract class ExercisePersonalRecord with _$ExercisePersonalRecord {
  const factory ExercisePersonalRecord({
    required ExerciseId exerciseId,
    required String exerciseName,
    required double maxWeightKg,
    required int maxRepsAtWeight,
    required double estimatedOneRepMaxKg,
    required double maxSessionVolumeKg,
    required DateTime achievedAt,
  }) = _ExercisePersonalRecord;
}

@freezed
abstract class ExerciseHistoryEntry with _$ExerciseHistoryEntry {
  const factory ExerciseHistoryEntry({
    required WorkoutId workoutId,
    required String workoutName,
    required DateTime date,
    required List<WorkoutSetEntity> sets,
    required double totalVolumeKg,
  }) = _ExerciseHistoryEntry;
}
