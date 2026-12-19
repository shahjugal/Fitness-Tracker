import 'package:fitness_tracker/core/usecases/usecase.dart';
import 'package:fitness_tracker/core/utils/typedefs.dart';
import 'package:fitness_tracker/features/routines/domain/entities/routine_entity.dart';
import 'package:fitness_tracker/features/routines/domain/repositories/routines_repository.dart';
import 'package:injectable/injectable.dart';

@injectable
class WatchRoutinesUseCase
    implements StreamUseCase<List<RoutineEntity>, NoParams> {
  const WatchRoutinesUseCase(this._repository);
  final RoutinesRepository _repository;

  @override
  ResultStream<List<RoutineEntity>> call(NoParams params) =>
      _repository.watchRoutines();
}

@injectable
class GetRoutineByIdUseCase implements UseCase<RoutineEntity, RoutineId> {
  const GetRoutineByIdUseCase(this._repository);
  final RoutinesRepository _repository;

  @override
  ResultFuture<RoutineEntity> call(RoutineId params) =>
      _repository.getRoutineById(params);
}

@injectable
class SaveRoutineUseCase implements UseCase<RoutineEntity, RoutineEntity> {
  const SaveRoutineUseCase(this._repository);
  final RoutinesRepository _repository;

  @override
  ResultFuture<RoutineEntity> call(RoutineEntity params) =>
      _repository.saveRoutine(params);
}

@injectable
class DeleteRoutineUseCase implements UseCase<void, RoutineId> {
  const DeleteRoutineUseCase(this._repository);
  final RoutinesRepository _repository;

  @override
  ResultVoid call(RoutineId params) => _repository.deleteRoutine(params);
}

@injectable
class RestoreRoutineUseCase implements UseCase<void, RoutineEntity> {
  const RestoreRoutineUseCase(this._repository);
  final RoutinesRepository _repository;

  @override
  ResultVoid call(RoutineEntity params) => _repository.restoreRoutine(params);
}

@injectable
class WatchFoldersUseCase
    implements StreamUseCase<List<RoutineFolderEntity>, NoParams> {
  const WatchFoldersUseCase(this._repository);
  final RoutinesRepository _repository;

  @override
  ResultStream<List<RoutineFolderEntity>> call(NoParams params) =>
      _repository.watchFolders();
}

@injectable
class SaveFolderUseCase
    implements UseCase<RoutineFolderEntity, RoutineFolderEntity> {
  const SaveFolderUseCase(this._repository);
  final RoutinesRepository _repository;

  @override
  ResultFuture<RoutineFolderEntity> call(RoutineFolderEntity params) =>
      _repository.saveFolder(params);
}
