import 'package:fitness_tracker/core/commands/command.dart';
import 'package:fitness_tracker/core/utils/typedefs.dart';
import 'package:fitness_tracker/features/routines/domain/entities/routine_entity.dart';
import 'package:fitness_tracker/features/routines/domain/usecases/routines_usecases.dart';

class DeleteRoutineCommand implements UndoableCommand {
  const DeleteRoutineCommand({
    required this._deleteRoutine,
    required this._restoreRoutine,
    required this.routine,
  });

  final DeleteRoutineUseCase _deleteRoutine;
  final RestoreRoutineUseCase _restoreRoutine;
  final RoutineEntity routine;

  @override
  String get label => 'Delete ${routine.name}';

  @override
  ResultVoid execute() => _deleteRoutine(routine.id);

  @override
  ResultVoid undo() => _restoreRoutine(routine);
}
