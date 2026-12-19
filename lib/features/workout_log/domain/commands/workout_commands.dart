import 'package:fitness_tracker/core/commands/command.dart';
import 'package:fitness_tracker/core/utils/result.dart';
import 'package:fitness_tracker/core/utils/typedefs.dart';
import 'package:fitness_tracker/features/workout_log/domain/entities/workout_session_entity.dart';
import 'package:fitness_tracker/features/workout_log/domain/usecases/workout_log_usecases.dart';

/// Snapshot-delta reversible command for active workout session edits
/// (add/remove/update/complete set, add/remove exercise, rename workout).
class UpdateActiveWorkoutCommand implements UndoableCommand {
  const UpdateActiveWorkoutCommand({
    required this.label,
    required this._saveActiveWorkout,
    required this.previousSession,
    required this.nextSession,
    required this._onApplied,
  });

  final SaveActiveWorkoutUseCase _saveActiveWorkout;
  final WorkoutSessionEntity previousSession;
  final WorkoutSessionEntity nextSession;
  final void Function(WorkoutSessionEntity session) _onApplied;

  @override
  final String label;

  @override
  ResultVoid execute() async {
    final result = await _saveActiveWorkout(nextSession);
    switch (result) {
      case Success(:final value):
        _onApplied(value);
        return const Result.success(null);
      case Err(:final failure):
        return Result.failure(failure);
    }
  }

  @override
  ResultVoid undo() async {
    final result = await _saveActiveWorkout(previousSession);
    switch (result) {
      case Success(:final value):
        _onApplied(value);
        return const Result.success(null);
      case Err(:final failure):
        return Result.failure(failure);
    }
  }
}

class DeleteWorkoutCommand implements UndoableCommand {
  const DeleteWorkoutCommand({
    required this._deleteWorkout,
    required this._restoreWorkout,
    required this.workout,
  });

  final DeleteWorkoutUseCase _deleteWorkout;
  final RestoreWorkoutUseCase _restoreWorkout;
  final WorkoutSessionEntity workout;

  @override
  String get label => 'Delete ${workout.name}';

  @override
  ResultVoid execute() => _deleteWorkout(workout.id);

  @override
  ResultVoid undo() => _restoreWorkout(workout);
}
