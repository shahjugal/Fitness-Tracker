import 'dart:async';

import 'package:fitness_tracker/core/error/failures.dart';
import 'package:fitness_tracker/core/utils/result.dart';
import 'package:fitness_tracker/core/utils/typedefs.dart';
import 'package:fitness_tracker/features/exercises/domain/entities/exercise_enums.dart';
import 'package:fitness_tracker/features/workout_log/data/seed/workout_seed_catalog.dart';
import 'package:fitness_tracker/features/workout_log/domain/entities/workout_session_entity.dart';
import 'package:fitness_tracker/features/workout_log/domain/repositories/workout_log_repository.dart';
import 'package:fitness_tracker/features/workout_log/domain/services/workout_stats_calculator.dart';
import 'package:injectable/injectable.dart';

@Environment('mock')
@LazySingleton(as: WorkoutLogRepository)
class WorkoutLogLocalRepository implements WorkoutLogRepository {
  @factoryMethod
  WorkoutLogLocalRepository() : this.seeded();

  WorkoutLogLocalRepository.seeded({
    List<WorkoutSessionEntity>? history,
    this._activeWorkout,
  })  : _history = {
          for (final item in history ?? WorkoutSeedCatalog.history())
            item.id.value: item,
        };

  final Map<String, WorkoutSessionEntity> _history;
  WorkoutSessionEntity? _activeWorkout;
  final StreamController<Result<List<WorkoutSessionEntity>, Failure>>
      _historyController =
      StreamController<Result<List<WorkoutSessionEntity>, Failure>>.broadcast();
  bool shouldFail = false;

  List<WorkoutSessionEntity> _sortedHistory() => _history.values.toList()
    ..sort(
      (a, b) => (b.finishedAt ?? b.startedAt)
          .compareTo(a.finishedAt ?? a.startedAt),
    );

  void _emitHistory() {
    if (!_historyController.isClosed) {
      _historyController.add(Result.success(_sortedHistory()));
    }
  }

  @override
  ResultFuture<WorkoutSessionEntity?> getActiveWorkout() async {
    if (shouldFail) return const Result.failure(CacheFailure());
    return Result.success(_activeWorkout);
  }

  @override
  ResultFuture<WorkoutSessionEntity> saveActiveWorkout(
    WorkoutSessionEntity session,
  ) async {
    if (shouldFail) return const Result.failure(CacheFailure());
    final active = session.copyWith(isActive: true);
    _activeWorkout = active;
    return Result.success(active);
  }

  @override
  ResultVoid discardActiveWorkout(WorkoutId id) async {
    if (shouldFail) return const Result.failure(CacheFailure());
    if (_activeWorkout?.id == id) {
      _activeWorkout = null;
    }
    return const Result.success(null);
  }

  @override
  ResultFuture<WorkoutSessionEntity> finishWorkout(
    WorkoutSessionEntity session,
  ) async {
    if (shouldFail) return const Result.failure(CacheFailure());
    final finished = session.copyWith(
      isActive: false,
      finishedAt: session.finishedAt ?? DateTime.now().toUtc(),
    );
    _activeWorkout = null;
    _history[finished.id.value] = finished;
    _emitHistory();
    return Result.success(finished);
  }

  @override
  ResultStream<List<WorkoutSessionEntity>> watchHistory() async* {
    if (shouldFail) {
      yield const Result.failure(CacheFailure());
      return;
    }
    yield Result.success(_sortedHistory());
    yield* _historyController.stream;
  }

  @override
  ResultFuture<List<WorkoutSessionEntity>> getHistory() async {
    if (shouldFail) return const Result.failure(CacheFailure());
    return Result.success(_sortedHistory());
  }

  @override
  ResultFuture<WorkoutSessionEntity> getWorkoutById(WorkoutId id) async {
    if (shouldFail) return const Result.failure(CacheFailure());
    final found = _history[id.value];
    if (found == null) {
      return Result.failure(
        NotFoundFailure(message: 'Workout not found: ${id.value}'),
      );
    }
    return Result.success(found);
  }

  @override
  ResultVoid deleteWorkout(WorkoutId id) async {
    if (shouldFail) return const Result.failure(CacheFailure());
    if (_history.remove(id.value) == null) {
      return const Result.failure(
        NotFoundFailure(message: 'Workout not found'),
      );
    }
    _emitHistory();
    return const Result.success(null);
  }

  @override
  ResultVoid restoreWorkout(WorkoutSessionEntity session) async {
    if (shouldFail) return const Result.failure(CacheFailure());
    _history[session.id.value] = session.copyWith(isActive: false);
    _emitHistory();
    return const Result.success(null);
  }

  @override
  ResultFuture<int> importWorkouts(List<WorkoutSessionEntity> sessions) async {
    if (shouldFail) return const Result.failure(CacheFailure());
    for (final session in sessions) {
      _history[session.id.value] = session.copyWith(isActive: false);
    }
    _emitHistory();
    return Result.success(sessions.length);
  }

  @override
  ResultFuture<List<ExerciseHistoryEntry>> getExerciseHistory(
    ExerciseId exerciseId,
  ) async {
    if (shouldFail) return const Result.failure(CacheFailure());
    final entries = <ExerciseHistoryEntry>[];
    for (final session in _sortedHistory()) {
      for (final exercise in session.exercises) {
        if (exercise.exerciseId == exerciseId) {
          entries.add(
            ExerciseHistoryEntry(
              workoutId: session.id,
              workoutName: session.name,
              date: session.finishedAt ?? session.startedAt,
              sets: exercise.sets,
              totalVolumeKg: WorkoutStatsCalculator.exerciseVolumeKg(exercise),
            ),
          );
        }
      }
    }
    return Result.success(entries);
  }
}
