import 'package:fitness_tracker/features/exercises/domain/entities/exercise_enums.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'routine_entity.freezed.dart';

extension type const RoutineFolderId(String value);
extension type const RoutineId(String value);
extension type const RoutineExerciseId(String value);

@freezed
abstract class RoutineFolderEntity with _$RoutineFolderEntity {
  const factory RoutineFolderEntity({
    required RoutineFolderId id,
    required String name,
    @Default(0) int sortOrder,
  }) = _RoutineFolderEntity;
}

@freezed
abstract class RoutineExerciseEntity with _$RoutineExerciseEntity {
  const factory RoutineExerciseEntity({
    required RoutineExerciseId id,
    required ExerciseId exerciseId,
    required String exerciseName,
    required int sortOrder,
    @Default(3) int targetSets,
    @Default(8) int targetMinReps,
    @Default(12) int targetMaxReps,
    double? targetWeightKg,
    @Default(90) int restSeconds,
    @Default('') String notes,
  }) = _RoutineExerciseEntity;
}

@freezed
abstract class RoutineEntity with _$RoutineEntity {
  const factory RoutineEntity({
    required RoutineId id,
    required String name,
    required DateTime createdAt,
    required DateTime updatedAt,
    RoutineFolderId? folderId,
    @Default('') String notes,
    @Default(<RoutineExerciseEntity>[]) List<RoutineExerciseEntity> exercises,
  }) = _RoutineEntity;
}
