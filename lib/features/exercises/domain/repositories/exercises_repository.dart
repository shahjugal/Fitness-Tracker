import 'package:fitness_tracker/core/utils/typedefs.dart';
import 'package:fitness_tracker/features/exercises/domain/entities/exercise_entity.dart';
import 'package:fitness_tracker/features/exercises/domain/entities/exercise_enums.dart';

abstract interface class ExercisesRepository {
  ResultStream<List<ExerciseEntity>> watchExercises();
  ResultFuture<List<ExerciseEntity>> getExercises();
  ResultFuture<ExerciseEntity> getExerciseById(ExerciseId id);
  ResultFuture<ExerciseEntity> createExercise(ExerciseEntity exercise);
  ResultVoid updateExercise(ExerciseEntity exercise);
  ResultVoid deleteExercise(ExerciseId id);
  ResultVoid restoreExercise(ExerciseEntity exercise);
}
