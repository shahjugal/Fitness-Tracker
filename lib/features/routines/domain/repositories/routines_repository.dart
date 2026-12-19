import 'package:fitness_tracker/core/utils/typedefs.dart';
import 'package:fitness_tracker/features/routines/domain/entities/routine_entity.dart';

abstract interface class RoutinesRepository {
  ResultStream<List<RoutineEntity>> watchRoutines();
  ResultFuture<List<RoutineEntity>> getRoutines();
  ResultFuture<RoutineEntity> getRoutineById(RoutineId id);
  ResultFuture<RoutineEntity> saveRoutine(RoutineEntity routine);
  ResultVoid deleteRoutine(RoutineId id);
  ResultVoid restoreRoutine(RoutineEntity routine);
  ResultStream<List<RoutineFolderEntity>> watchFolders();
  ResultFuture<RoutineFolderEntity> saveFolder(RoutineFolderEntity folder);
  ResultVoid deleteFolder(RoutineFolderId id);
}
