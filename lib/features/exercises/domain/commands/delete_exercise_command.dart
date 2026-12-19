import 'package:fitness_tracker/core/commands/command.dart';
import 'package:fitness_tracker/core/utils/typedefs.dart';
import 'package:fitness_tracker/features/exercises/domain/entities/exercise_entity.dart';
import 'package:fitness_tracker/features/exercises/domain/usecases/exercises_usecases.dart';

class DeleteExerciseCommand implements UndoableCommand {
  const DeleteExerciseCommand({
    required this._deleteExercise,
    required this._restoreExercise,
    required this.exercise,
  });

  final DeleteExerciseUseCase _deleteExercise;
  final RestoreExerciseUseCase _restoreExercise;
  final ExerciseEntity exercise;

  @override
  String get label => 'Delete ${exercise.name}';

  @override
  ResultVoid execute() => _deleteExercise(exercise.id);

  @override
  ResultVoid undo() => _restoreExercise(exercise);
}
