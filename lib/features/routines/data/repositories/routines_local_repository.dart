import 'dart:async';

import 'package:fitness_tracker/core/error/failures.dart';
import 'package:fitness_tracker/core/utils/result.dart';
import 'package:fitness_tracker/core/utils/typedefs.dart';
import 'package:fitness_tracker/features/routines/data/seed/routine_seed_catalog.dart';
import 'package:fitness_tracker/features/routines/domain/entities/routine_entity.dart';
import 'package:fitness_tracker/features/routines/domain/repositories/routines_repository.dart';
import 'package:injectable/injectable.dart';

@Environment('mock')
@LazySingleton(as: RoutinesRepository)
class RoutinesLocalRepository implements RoutinesRepository {
  @factoryMethod
  RoutinesLocalRepository() : this.seeded();

  RoutinesLocalRepository.seeded({
    List<RoutineEntity>? routines,
    List<RoutineFolderEntity>? folders,
  })  : _routines = {
          for (final item in routines ?? RoutineSeedCatalog.routines)
            item.id.value: item,
        },
        _folders = {
          for (final item in folders ?? RoutineSeedCatalog.folders)
            item.id.value: item,
        };

  final Map<String, RoutineEntity> _routines;
  final Map<String, RoutineFolderEntity> _folders;
  final StreamController<Result<List<RoutineEntity>, Failure>> _routinesStream =
      StreamController<Result<List<RoutineEntity>, Failure>>.broadcast();
  final StreamController<Result<List<RoutineFolderEntity>, Failure>>
      _foldersStream =
      StreamController<Result<List<RoutineFolderEntity>, Failure>>.broadcast();
  bool shouldFail = false;

  List<RoutineEntity> _sortedRoutines() => _routines.values.toList()
    ..sort((a, b) => a.name.compareTo(b.name));

  List<RoutineFolderEntity> _sortedFolders() => _folders.values.toList()
    ..sort((a, b) => a.sortOrder.compareTo(b.sortOrder));

  void _emitRoutines() {
    if (!_routinesStream.isClosed) {
      _routinesStream.add(Result.success(_sortedRoutines()));
    }
  }

  void _emitFolders() {
    if (!_foldersStream.isClosed) {
      _foldersStream.add(Result.success(_sortedFolders()));
    }
  }

  @override
  ResultStream<List<RoutineEntity>> watchRoutines() async* {
    if (shouldFail) {
      yield const Result.failure(CacheFailure());
      return;
    }
    yield Result.success(_sortedRoutines());
    yield* _routinesStream.stream;
  }

  @override
  ResultFuture<List<RoutineEntity>> getRoutines() async {
    if (shouldFail) return const Result.failure(CacheFailure());
    return Result.success(_sortedRoutines());
  }

  @override
  ResultFuture<RoutineEntity> getRoutineById(RoutineId id) async {
    if (shouldFail) return const Result.failure(CacheFailure());
    final found = _routines[id.value];
    if (found == null) {
      return Result.failure(
        NotFoundFailure(message: 'Routine not found: ${id.value}'),
      );
    }
    return Result.success(found);
  }

  @override
  ResultFuture<RoutineEntity> saveRoutine(RoutineEntity routine) async {
    if (shouldFail) return const Result.failure(CacheFailure());
    if (routine.name.trim().isEmpty) {
      return const Result.failure(
        ValidationFailure(message: 'Routine name is required'),
      );
    }
    _routines[routine.id.value] = routine;
    _emitRoutines();
    return Result.success(routine);
  }

  @override
  ResultVoid deleteRoutine(RoutineId id) async {
    if (shouldFail) return const Result.failure(CacheFailure());
    if (_routines.remove(id.value) == null) {
      return const Result.failure(
        NotFoundFailure(message: 'Routine not found'),
      );
    }
    _emitRoutines();
    return const Result.success(null);
  }

  @override
  ResultVoid restoreRoutine(RoutineEntity routine) async {
    if (shouldFail) return const Result.failure(CacheFailure());
    _routines[routine.id.value] = routine;
    _emitRoutines();
    return const Result.success(null);
  }

  @override
  ResultStream<List<RoutineFolderEntity>> watchFolders() async* {
    if (shouldFail) {
      yield const Result.failure(CacheFailure());
      return;
    }
    yield Result.success(_sortedFolders());
    yield* _foldersStream.stream;
  }

  @override
  ResultFuture<RoutineFolderEntity> saveFolder(
    RoutineFolderEntity folder,
  ) async {
    if (shouldFail) return const Result.failure(CacheFailure());
    if (folder.name.trim().isEmpty) {
      return const Result.failure(
        ValidationFailure(message: 'Folder name is required'),
      );
    }
    _folders[folder.id.value] = folder;
    _emitFolders();
    return Result.success(folder);
  }

  @override
  ResultVoid deleteFolder(RoutineFolderId id) async {
    if (shouldFail) return const Result.failure(CacheFailure());
    _folders.remove(id.value);
    _emitFolders();
    return const Result.success(null);
  }
}
