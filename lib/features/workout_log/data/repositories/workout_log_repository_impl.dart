import 'package:drift/drift.dart';
import 'package:fitness_tracker/core/error/failures.dart';
import 'package:fitness_tracker/core/logging/app_logger.dart';
import 'package:fitness_tracker/core/storage/database/app_database.dart';
import 'package:fitness_tracker/core/utils/result.dart';
import 'package:fitness_tracker/core/utils/typedefs.dart';
import 'package:fitness_tracker/features/exercises/domain/entities/exercise_enums.dart';
import 'package:fitness_tracker/features/routines/domain/entities/routine_entity.dart';
import 'package:fitness_tracker/features/workout_log/data/seed/workout_seed_catalog.dart';
import 'package:fitness_tracker/features/workout_log/domain/entities/workout_session_entity.dart';
import 'package:fitness_tracker/features/workout_log/domain/repositories/workout_log_repository.dart';
import 'package:fitness_tracker/features/workout_log/domain/services/workout_stats_calculator.dart';
import 'package:injectable/injectable.dart';

/// Cache strategy: Drift-first reactive source of truth (offline-first).
@LazySingleton(as: WorkoutLogRepository, env: ['dev', 'staging', 'prod'])
class WorkoutLogRepositoryImpl implements WorkoutLogRepository {
  WorkoutLogRepositoryImpl(this._db, this._logger);

  final AppDatabase _db;
  final AppLogger _logger;
  bool _seeded = false;

  Future<void> _ensureSeeded() async {
    if (_seeded) return;
    final count = await _db.workoutsTable.count().getSingle();
    if (count == 0) {
      await _db.transaction(() async {
        for (final workout in WorkoutSeedCatalog.history()) {
          await _upsertWorkoutGraph(workout);
        }
      });
    }
    _seeded = true;
  }

  Future<void> _upsertWorkoutGraph(WorkoutSessionEntity session) async {
    await _db.into(_db.workoutsTable).insertOnConflictUpdate(
          WorkoutsTableCompanion.insert(
            id: session.id.value,
            name: session.name,
            routineId: Value(session.routineId?.value),
            startedAt: session.startedAt,
            finishedAt: Value(session.finishedAt),
            isActive: Value(session.isActive),
            notes: Value(session.notes),
          ),
        );
    final oldExercises = await (_db.select(_db.workoutExercisesTable)
          ..where((t) => t.workoutId.equals(session.id.value)))
        .get();
    for (final oldEx in oldExercises) {
      await (_db.delete(_db.workoutSetsTable)
            ..where((t) => t.workoutExerciseId.equals(oldEx.id)))
          .go();
    }
    await (_db.delete(_db.workoutExercisesTable)
          ..where((t) => t.workoutId.equals(session.id.value)))
        .go();

    for (final ex in session.exercises) {
      await _db.into(_db.workoutExercisesTable).insertOnConflictUpdate(
            WorkoutExercisesTableCompanion.insert(
              id: ex.id.value,
              workoutId: session.id.value,
              exerciseId: ex.exerciseId.value,
              exerciseName: ex.exerciseName,
              sortOrder: ex.sortOrder,
              restSeconds: Value(ex.restSeconds),
              supersetId: Value(ex.supersetId),
              notes: Value(ex.notes),
            ),
          );
      for (final set in ex.sets) {
        await _db.into(_db.workoutSetsTable).insertOnConflictUpdate(
              WorkoutSetsTableCompanion.insert(
                id: set.id.value,
                workoutExerciseId: ex.id.value,
                sortOrder: set.sortOrder,
                setType: Value(set.setType.name),
                weightKg: Value(set.weightKg),
                reps: Value(set.reps),
                durationSeconds: Value(set.durationSeconds),
                rpe: Value(set.rpe),
                isCompleted: Value(set.isCompleted),
              ),
            );
      }
    }
  }

  Future<List<WorkoutSessionEntity>> _loadSessions({
    required bool isActive,
  }) async {
    final workoutRows = await (_db.select(_db.workoutsTable)
          ..where((t) => t.isActive.equals(isActive))
          ..orderBy([
            (t) => OrderingTerm.desc(t.finishedAt),
            (t) => OrderingTerm.desc(t.startedAt),
          ]))
        .get();
    if (workoutRows.isEmpty) return const [];

    final workoutIds = workoutRows.map((r) => r.id).toList();
    final exRows = await (_db.select(_db.workoutExercisesTable)
          ..where((t) => t.workoutId.isIn(workoutIds))
          ..orderBy([(t) => OrderingTerm.asc(t.sortOrder)]))
        .get();
    final exIds = exRows.map((r) => r.id).toList();
    final setRows = exIds.isEmpty
        ? <WorkoutSetsTableData>[]
        : await (_db.select(_db.workoutSetsTable)
              ..where((t) => t.workoutExerciseId.isIn(exIds))
              ..orderBy([(t) => OrderingTerm.asc(t.sortOrder)]))
            .get();

    final setsByEx = <String, List<WorkoutSetEntity>>{};
    for (final s in setRows) {
      setsByEx.putIfAbsent(s.workoutExerciseId, () => []).add(
            WorkoutSetEntity(
              id: WorkoutSetId(s.id),
              sortOrder: s.sortOrder,
              setType: WorkoutSetType.fromKey(s.setType),
              weightKg: s.weightKg,
              reps: s.reps,
              durationSeconds: s.durationSeconds,
              rpe: s.rpe,
              isCompleted: s.isCompleted,
            ),
          );
    }

    final exByWorkout = <String, List<WorkoutExerciseEntity>>{};
    for (final ex in exRows) {
      exByWorkout.putIfAbsent(ex.workoutId, () => []).add(
            WorkoutExerciseEntity(
              id: WorkoutExerciseId(ex.id),
              exerciseId: ExerciseId(ex.exerciseId),
              exerciseName: ex.exerciseName,
              sortOrder: ex.sortOrder,
              restSeconds: ex.restSeconds,
              supersetId: ex.supersetId,
              notes: ex.notes,
              sets: setsByEx[ex.id] ?? const [],
            ),
          );
    }

    return workoutRows
        .map(
          (w) => WorkoutSessionEntity(
            id: WorkoutId(w.id),
            name: w.name,
            routineId:
                w.routineId == null ? null : RoutineId(w.routineId ?? ''),
            startedAt: w.startedAt,
            finishedAt: w.finishedAt,
            isActive: w.isActive,
            notes: w.notes,
            exercises: exByWorkout[w.id] ?? const [],
          ),
        )
        .toList();
  }

  @override
  ResultFuture<WorkoutSessionEntity?> getActiveWorkout() async {
    try {
      await _ensureSeeded();
      final active = await _loadSessions(isActive: true);
      return Result.success(active.isEmpty ? null : active.first);
    } on Object catch (e, st) {
      _logger.error('Failed to get active workout', e, st);
      return const Result.failure(CacheFailure());
    }
  }

  @override
  ResultFuture<WorkoutSessionEntity> saveActiveWorkout(
    WorkoutSessionEntity session,
  ) async {
    try {
      final active = session.copyWith(isActive: true);
      await _db.transaction(() => _upsertWorkoutGraph(active));
      return Result.success(active);
    } on Object catch (e, st) {
      _logger.error('Failed to save active workout', e, st);
      return const Result.failure(CacheFailure());
    }
  }

  @override
  ResultVoid discardActiveWorkout(WorkoutId id) async {
    try {
      await (_db.delete(_db.workoutsTable)..where((t) => t.id.equals(id.value)))
          .go();
      return const Result.success(null);
    } on Object catch (e, st) {
      _logger.error('Failed to discard active workout', e, st);
      return const Result.failure(CacheFailure());
    }
  }

  @override
  ResultFuture<WorkoutSessionEntity> finishWorkout(
    WorkoutSessionEntity session,
  ) async {
    try {
      final finished = session.copyWith(
        isActive: false,
        finishedAt: session.finishedAt ?? DateTime.now().toUtc(),
      );
      await _db.transaction(() => _upsertWorkoutGraph(finished));
      return Result.success(finished);
    } on Object catch (e, st) {
      _logger.error('Failed to finish workout', e, st);
      return const Result.failure(CacheFailure());
    }
  }

  @override
  ResultStream<List<WorkoutSessionEntity>> watchHistory() async* {
    try {
      await _ensureSeeded();
      yield* (_db.select(_db.workoutsTable)
            ..where((t) => t.isActive.equals(false)))
          .watch()
          .asyncMap(
            (_) async => Result.success(await _loadSessions(isActive: false)),
          );
    } on Object catch (e, st) {
      _logger.error('Failed to watch workout history', e, st);
      yield const Result.failure(CacheFailure());
    }
  }

  @override
  ResultFuture<List<WorkoutSessionEntity>> getHistory() async {
    try {
      await _ensureSeeded();
      return Result.success(await _loadSessions(isActive: false));
    } on Object catch (e, st) {
      _logger.error('Failed to load workout history', e, st);
      return const Result.failure(CacheFailure());
    }
  }

  @override
  ResultFuture<WorkoutSessionEntity> getWorkoutById(WorkoutId id) async {
    try {
      await _ensureSeeded();
      final history = await _loadSessions(isActive: false);
      for (final item in history) {
        if (item.id == id) return Result.success(item);
      }
      return Result.failure(
        NotFoundFailure(message: 'Workout not found: ${id.value}'),
      );
    } on Object catch (e, st) {
      _logger.error('Failed to get workout ${id.value}', e, st);
      return const Result.failure(CacheFailure());
    }
  }

  @override
  ResultVoid deleteWorkout(WorkoutId id) async {
    try {
      final deleted = await (_db.delete(_db.workoutsTable)
            ..where((t) => t.id.equals(id.value)))
          .go();
      if (deleted == 0) {
        return const Result.failure(
          NotFoundFailure(message: 'Workout not found'),
        );
      }
      return const Result.success(null);
    } on Object catch (e, st) {
      _logger.error('Failed to delete workout', e, st);
      return const Result.failure(CacheFailure());
    }
  }

  @override
  ResultVoid restoreWorkout(WorkoutSessionEntity session) async {
    try {
      await _db.transaction(
        () => _upsertWorkoutGraph(session.copyWith(isActive: false)),
      );
      return const Result.success(null);
    } on Object catch (e, st) {
      _logger.error('Failed to restore workout', e, st);
      return const Result.failure(CacheFailure());
    }
  }

  @override
  ResultFuture<int> importWorkouts(List<WorkoutSessionEntity> sessions) async {
    try {
      await _db.transaction(() async {
        for (final session in sessions) {
          await _upsertWorkoutGraph(session.copyWith(isActive: false));
        }
      });
      return Result.success(sessions.length);
    } on Object catch (e, st) {
      _logger.error('Failed to import workouts', e, st);
      return const Result.failure(CacheFailure());
    }
  }

  @override
  ResultFuture<List<ExerciseHistoryEntry>> getExerciseHistory(
    ExerciseId exerciseId,
  ) async {
    try {
      await _ensureSeeded();
      final history = await _loadSessions(isActive: false);
      final entries = <ExerciseHistoryEntry>[];
      for (final session in history) {
        for (final exercise in session.exercises) {
          if (exercise.exerciseId == exerciseId) {
            entries.add(
              ExerciseHistoryEntry(
                workoutId: session.id,
                workoutName: session.name,
                date: session.finishedAt ?? session.startedAt,
                sets: exercise.sets,
                totalVolumeKg:
                    WorkoutStatsCalculator.exerciseVolumeKg(exercise),
              ),
            );
          }
        }
      }
      return Result.success(entries);
    } on Object catch (e, st) {
      _logger.error('Failed to load exercise history', e, st);
      return const Result.failure(CacheFailure());
    }
  }
}
