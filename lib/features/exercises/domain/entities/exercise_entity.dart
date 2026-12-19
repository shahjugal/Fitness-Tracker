import 'package:fitness_tracker/features/exercises/domain/entities/exercise_enums.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'exercise_entity.freezed.dart';

@freezed
abstract class ExerciseEntity with _$ExerciseEntity {
  const factory ExerciseEntity({
    required ExerciseId id,
    required String name,
    required MuscleGroup primaryMuscle,
    required EquipmentType equipment,
    required ExerciseCategory category,
    @Default(<MuscleGroup>[]) List<MuscleGroup> secondaryMuscles,
    @Default('') String instructions,
    @Default(false) bool isCustom,
  }) = _ExerciseEntity;
}
