import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:fitness_tracker/core/error/failures.dart';
import 'package:fitness_tracker/core/logging/app_logger.dart';
import 'package:fitness_tracker/core/storage/database/app_database.dart';
import 'package:fitness_tracker/core/utils/result.dart';
import 'package:fitness_tracker/core/utils/typedefs.dart';
import 'package:fitness_tracker/features/exercises/data/seed/exercise_seed_catalog.dart';
import 'package:fitness_tracker/features/exercises/domain/entities/exercise_entity.dart';
import 'package:fitness_tracker/features/exercises/domain/entities/exercise_enums.dart';
import 'package:fitness_tracker/features/exercises/domain/repositories/exercises_repository.dart';
import 'package:injectable/injectable.dart';

/// Cache strategy: Drift-first reactive source of truth (offline-first).
@LazySingleton(as: ExercisesRepository, env: ['dev', 'staging', 'prod'])
class ExercisesRepositoryImpl implements ExercisesRepository {
  ExercisesRepositoryImpl(this._db, this._logger);

  final AppDatabase _db;
  final AppLogger _logger;
  bool _seeded = false;

  Future<void> _ensureSeeded() async {
    if (_seeded) return;
    final count = await _db.exercisesTable.count().getSingle();
    if (count == 0) {
      await _db.batch((batch) {
        batch.insertAllOnConflictUpdate(
          _db.exercisesTable,
          ExerciseSeedCatalog.defaults.map(_toCompanion).toList(),
        );
      });
    }
    _seeded = true;
  }

  ExerciseEntity _toEntity(ExercisesTableData row) {
    final decoded = jsonDecode(row.secondaryMusclesJson);
    final secondary = decoded is List
        ? decoded
            .whereType<String>()
            .map(MuscleGroup.fromKey)
            .toList(growable: false)
        : const <MuscleGroup>[];
    return ExerciseEntity(
      id: ExerciseId(row.id),
      name: row.name,
      primaryMuscle: MuscleGroup.fromKey(row.primaryMuscle),
      secondaryMuscles: secondary,
      equipment: EquipmentType.fromKey(row.equipment),
      category: ExerciseCategory.fromKey(row.category),
      instructions: row.instructions,
      isCustom: row.isCustom,
    );
  }

  ExercisesTableCompanion _toCompanion(ExerciseEntity e) =>
      ExercisesTableCompanion.insert(
        id: e.id.value,
        name: e.name,
        primaryMuscle: e.primaryMuscle.name,
        secondaryMusclesJson: Value(
          jsonEncode(e.secondaryMuscles.map((m) => m.name).toList()),
        ),
        equipment: e.equipment.name,
        category: e.category.name,
        instructions: Value(e.instructions),
        isCustom: Value(e.isCustom),
      );

  @override
  ResultStream<List<ExerciseEntity>> watchExercises() async* {
    try {
      await _ensureSeeded();
      final query = _db.select(_db.exercisesTable)
        ..orderBy([(t) => OrderingTerm.asc(t.name)]);
      yield* query.watch().map((rows) => Result.success(rows.map(_toEntity).toList()));
    } on Object catch (e, st) {
      _logger.error('Failed to watch exercises', e, st);
      yield const Result.failure(CacheFailure());
    }
  }

  @override
  ResultFuture<List<ExerciseEntity>> getExercises() async {
    try {
      await _ensureSeeded();
      final rows = await (_db.select(_db.exercisesTable)
            ..orderBy([(t) => OrderingTerm.asc(t.name)]))
          .get();
      return Result.success(rows.map(_toEntity).toList());
    } on Object catch (e, st) {
      _logger.error('Failed to get exercises', e, st);
      return const Result.failure(CacheFailure());
    }
  }

  @override
  ResultFuture<ExerciseEntity> getExerciseById(ExerciseId id) async {
    try {
      await _ensureSeeded();
      final row = await (_db.select(_db.exercisesTable)
            ..where((t) => t.id.equals(id.value)))
          .getSingleOrNull();
      if (row == null) {
        return Result.failure(
          NotFoundFailure(message: 'Exercise not found: ${id.value}'),
        );
      }
      return Result.success(_toEntity(row));
    } on Object catch (e, st) {
      _logger.error('Failed to load exercise ${id.value}', e, st);
      return const Result.failure(CacheFailure());
    }
  }

  @override
  ResultFuture<ExerciseEntity> createExercise(ExerciseEntity exercise) async {
    if (exercise.name.trim().isEmpty) {
      return const Result.failure(
        ValidationFailure(message: 'Exercise name is required'),
      );
    }
    try {
      await _ensureSeeded();
      await _db.into(_db.exercisesTable).insertOnConflictUpdate(
            _toCompanion(exercise),
          );
      return Result.success(exercise);
    } on Object catch (e, st) {
      _logger.error('Failed to create exercise', e, st);
      return const Result.failure(CacheFailure());
    }
  }

  @override
  ResultVoid updateExercise(ExerciseEntity exercise) async {
    try {
      await _db.into(_db.exercisesTable).insertOnConflictUpdate(
            _toCompanion(exercise),
          );
      return const Result.success(null);
    } on Object catch (e, st) {
      _logger.error('Failed to update exercise', e, st);
      return const Result.failure(CacheFailure());
    }
  }

  @override
  ResultVoid deleteExercise(ExerciseId id) async {
    try {
      final deleted = await (_db.delete(_db.exercisesTable)
            ..where((t) => t.id.equals(id.value)))
          .go();
      if (deleted == 0) {
        return const Result.failure(
          NotFoundFailure(message: 'Exercise not found'),
        );
      }
      return const Result.success(null);
    } on Object catch (e, st) {
      _logger.error('Failed to delete exercise', e, st);
      return const Result.failure(CacheFailure());
    }
  }

  @override
  ResultVoid restoreExercise(ExerciseEntity exercise) async {
    try {
      await _db.into(_db.exercisesTable).insertOnConflictUpdate(
            _toCompanion(exercise),
          );
      return const Result.success(null);
    } on Object catch (e, st) {
      _logger.error('Failed to restore exercise', e, st);
      return const Result.failure(CacheFailure());
    }
  }
}
