import 'package:drift/drift.dart';
import 'package:fitness_tracker/core/error/failures.dart';
import 'package:fitness_tracker/core/logging/app_logger.dart';
import 'package:fitness_tracker/core/storage/database/app_database.dart';
import 'package:fitness_tracker/core/utils/result.dart';
import 'package:fitness_tracker/core/utils/typedefs.dart';
import 'package:fitness_tracker/features/exercises/domain/entities/exercise_enums.dart';
import 'package:fitness_tracker/features/routines/data/seed/routine_seed_catalog.dart';
import 'package:fitness_tracker/features/routines/domain/entities/routine_entity.dart';
import 'package:fitness_tracker/features/routines/domain/repositories/routines_repository.dart';
import 'package:injectable/injectable.dart';

/// Cache strategy: Drift-first reactive source of truth (offline-first).
@LazySingleton(as: RoutinesRepository, env: ['dev', 'staging', 'prod'])
class RoutinesRepositoryImpl implements RoutinesRepository {
  RoutinesRepositoryImpl(this._db, this._logger);

  final AppDatabase _db;
  final AppLogger _logger;
  bool _seeded = false;

  Future<void> _ensureSeeded() async {
    if (_seeded) return;
    final count = await _db.routinesTable.count().getSingle();
    if (count == 0) {
      await _db.transaction(() async {
        for (final folder in RoutineSeedCatalog.folders) {
          await _db.into(_db.routineFoldersTable).insertOnConflictUpdate(
                RoutineFoldersTableCompanion.insert(
                  id: folder.id.value,
                  name: folder.name,
                  sortOrder: Value(folder.sortOrder),
                ),
              );
        }
        for (final routine in RoutineSeedCatalog.routines) {
          await _insertRoutineGraph(routine);
        }
      });
    }
    _seeded = true;
  }

  Future<void> _insertRoutineGraph(RoutineEntity routine) async {
    await _db.into(_db.routinesTable).insertOnConflictUpdate(
          RoutinesTableCompanion.insert(
            id: routine.id.value,
            name: routine.name,
            folderId: Value(routine.folderId?.value),
            notes: Value(routine.notes),
            createdAt: routine.createdAt,
            updatedAt: routine.updatedAt,
          ),
        );
    await (_db.delete(_db.routineExercisesTable)
          ..where((t) => t.routineId.equals(routine.id.value)))
        .go();
    for (final ex in routine.exercises) {
      await _db.into(_db.routineExercisesTable).insertOnConflictUpdate(
            RoutineExercisesTableCompanion.insert(
              id: ex.id.value,
              routineId: routine.id.value,
              exerciseId: ex.exerciseId.value,
              exerciseName: ex.exerciseName,
              sortOrder: ex.sortOrder,
              targetSets: Value(ex.targetSets),
              targetMinReps: Value(ex.targetMinReps),
              targetMaxReps: Value(ex.targetMaxReps),
              targetWeightKg: Value(ex.targetWeightKg),
              restSeconds: Value(ex.restSeconds),
              notes: Value(ex.notes),
            ),
          );
    }
  }

  Future<List<RoutineEntity>> _loadAllRoutines() async {
    final routineRows = await (_db.select(_db.routinesTable)
          ..orderBy([(t) => OrderingTerm.asc(t.name)]))
        .get();
    final exRows = await (_db.select(_db.routineExercisesTable)
          ..orderBy([(t) => OrderingTerm.asc(t.sortOrder)]))
        .get();
    final byRoutine = <String, List<RoutineExerciseEntity>>{};
    for (final row in exRows) {
      byRoutine.putIfAbsent(row.routineId, () => []).add(
            RoutineExerciseEntity(
              id: RoutineExerciseId(row.id),
              exerciseId: ExerciseId(row.exerciseId),
              exerciseName: row.exerciseName,
              sortOrder: row.sortOrder,
              targetSets: row.targetSets,
              targetMinReps: row.targetMinReps,
              targetMaxReps: row.targetMaxReps,
              targetWeightKg: row.targetWeightKg,
              restSeconds: row.restSeconds,
              notes: row.notes,
            ),
          );
    }
    return routineRows
        .map(
          (row) => RoutineEntity(
            id: RoutineId(row.id),
            name: row.name,
            folderId: row.folderId == null
                ? null
                : RoutineFolderId(row.folderId ?? ''),
            notes: row.notes,
            createdAt: row.createdAt,
            updatedAt: row.updatedAt,
            exercises: byRoutine[row.id] ?? const [],
          ),
        )
        .toList();
  }

  @override
  ResultStream<List<RoutineEntity>> watchRoutines() async* {
    try {
      await _ensureSeeded();
      yield* _db
          .select(_db.routinesTable)
          .watch()
          .asyncMap((_) async => Result.success(await _loadAllRoutines()));
    } on Object catch (e, st) {
      _logger.error('Failed to watch routines', e, st);
      yield const Result.failure(CacheFailure());
    }
  }

  @override
  ResultFuture<List<RoutineEntity>> getRoutines() async {
    try {
      await _ensureSeeded();
      return Result.success(await _loadAllRoutines());
    } on Object catch (e, st) {
      _logger.error('Failed to get routines', e, st);
      return const Result.failure(CacheFailure());
    }
  }

  @override
  ResultFuture<RoutineEntity> getRoutineById(RoutineId id) async {
    try {
      await _ensureSeeded();
      final all = await _loadAllRoutines();
      for (final item in all) {
        if (item.id == id) return Result.success(item);
      }
      return Result.failure(
        NotFoundFailure(message: 'Routine not found: ${id.value}'),
      );
    } on Object catch (e, st) {
      _logger.error('Failed to load routine ${id.value}', e, st);
      return const Result.failure(CacheFailure());
    }
  }

  @override
  ResultFuture<RoutineEntity> saveRoutine(RoutineEntity routine) async {
    if (routine.name.trim().isEmpty) {
      return const Result.failure(
        ValidationFailure(message: 'Routine name is required'),
      );
    }
    try {
      await _ensureSeeded();
      await _db.transaction(() => _insertRoutineGraph(routine));
      return Result.success(routine);
    } on Object catch (e, st) {
      _logger.error('Failed to save routine', e, st);
      return const Result.failure(CacheFailure());
    }
  }

  @override
  ResultVoid deleteRoutine(RoutineId id) async {
    try {
      final deleted = await (_db.delete(_db.routinesTable)
            ..where((t) => t.id.equals(id.value)))
          .go();
      if (deleted == 0) {
        return const Result.failure(
          NotFoundFailure(message: 'Routine not found'),
        );
      }
      return const Result.success(null);
    } on Object catch (e, st) {
      _logger.error('Failed to delete routine', e, st);
      return const Result.failure(CacheFailure());
    }
  }

  @override
  ResultVoid restoreRoutine(RoutineEntity routine) async {
    try {
      await _db.transaction(() => _insertRoutineGraph(routine));
      return const Result.success(null);
    } on Object catch (e, st) {
      _logger.error('Failed to restore routine', e, st);
      return const Result.failure(CacheFailure());
    }
  }

  @override
  ResultStream<List<RoutineFolderEntity>> watchFolders() async* {
    try {
      await _ensureSeeded();
      final query = _db.select(_db.routineFoldersTable)
        ..orderBy([(t) => OrderingTerm.asc(t.sortOrder)]);
      yield* query.watch().map(
            (rows) => Result.success(
              rows
                  .map(
                    (row) => RoutineFolderEntity(
                      id: RoutineFolderId(row.id),
                      name: row.name,
                      sortOrder: row.sortOrder,
                    ),
                  )
                  .toList(),
            ),
          );
    } on Object catch (e, st) {
      _logger.error('Failed to watch routine folders', e, st);
      yield const Result.failure(CacheFailure());
    }
  }

  @override
  ResultFuture<RoutineFolderEntity> saveFolder(
    RoutineFolderEntity folder,
  ) async {
    if (folder.name.trim().isEmpty) {
      return const Result.failure(
        ValidationFailure(message: 'Folder name is required'),
      );
    }
    try {
      await _db.into(_db.routineFoldersTable).insertOnConflictUpdate(
            RoutineFoldersTableCompanion.insert(
              id: folder.id.value,
              name: folder.name,
              sortOrder: Value(folder.sortOrder),
            ),
          );
      return Result.success(folder);
    } on Object catch (e, st) {
      _logger.error('Failed to save routine folder', e, st);
      return const Result.failure(CacheFailure());
    }
  }

  @override
  ResultVoid deleteFolder(RoutineFolderId id) async {
    try {
      await (_db.delete(_db.routineFoldersTable)
            ..where((t) => t.id.equals(id.value)))
          .go();
      return const Result.success(null);
    } on Object catch (e, st) {
      _logger.error('Failed to delete routine folder', e, st);
      return const Result.failure(CacheFailure());
    }
  }
}
