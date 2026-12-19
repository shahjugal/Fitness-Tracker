import 'dart:async';

import 'package:fitness_tracker/core/error/failures.dart';
import 'package:fitness_tracker/core/utils/result.dart';
import 'package:fitness_tracker/core/utils/typedefs.dart';
import 'package:fitness_tracker/features/exercises/data/seed/exercise_seed_catalog.dart';
import 'package:fitness_tracker/features/exercises/domain/entities/exercise_entity.dart';
import 'package:fitness_tracker/features/exercises/domain/entities/exercise_enums.dart';
import 'package:fitness_tracker/features/exercises/domain/repositories/exercises_repository.dart';
import 'package:injectable/injectable.dart';

@Environment('mock')
@LazySingleton(as: ExercisesRepository)
class ExercisesLocalRepository implements ExercisesRepository {
  @factoryMethod
  ExercisesLocalRepository() : this.seeded();

  ExercisesLocalRepository.seeded({List<ExerciseEntity>? seed})
      : _items = {
          for (final item in seed ?? ExerciseSeedCatalog.defaults)
            item.id.value: item,
        };

  final Map<String, ExerciseEntity> _items;
  final StreamController<Result<List<ExerciseEntity>, Failure>> _controller =
      StreamController<Result<List<ExerciseEntity>, Failure>>.broadcast();
  bool shouldFail = false;

  List<ExerciseEntity> _sorted() =>
      _items.values.toList()..sort((a, b) => a.name.compareTo(b.name));

  void _emit() {
    if (!_controller.isClosed) {
      _controller.add(Result.success(_sorted()));
    }
  }

  @override
  ResultStream<List<ExerciseEntity>> watchExercises() async* {
    if (shouldFail) {
      yield const Result.failure(CacheFailure());
      return;
    }
    yield Result.success(_sorted());
    yield* _controller.stream;
  }

  @override
  ResultFuture<List<ExerciseEntity>> getExercises() async {
    if (shouldFail) return const Result.failure(CacheFailure());
    return Result.success(_sorted());
  }

  @override
  ResultFuture<ExerciseEntity> getExerciseById(ExerciseId id) async {
    if (shouldFail) return const Result.failure(CacheFailure());
    final found = _items[id.value];
    if (found == null) {
      return Result.failure(
        NotFoundFailure(message: 'Exercise not found: ${id.value}'),
      );
    }
    return Result.success(found);
  }

  @override
  ResultFuture<ExerciseEntity> createExercise(ExerciseEntity exercise) async {
    if (shouldFail) return const Result.failure(CacheFailure());
    if (exercise.name.trim().isEmpty) {
      return const Result.failure(
        ValidationFailure(message: 'Exercise name is required'),
      );
    }
    _items[exercise.id.value] = exercise;
    _emit();
    return Result.success(exercise);
  }

  @override
  ResultVoid updateExercise(ExerciseEntity exercise) async {
    if (shouldFail) return const Result.failure(CacheFailure());
    if (!_items.containsKey(exercise.id.value)) {
      return const Result.failure(
        NotFoundFailure(message: 'Exercise not found'),
      );
    }
    _items[exercise.id.value] = exercise;
    _emit();
    return const Result.success(null);
  }

  @override
  ResultVoid deleteExercise(ExerciseId id) async {
    if (shouldFail) return const Result.failure(CacheFailure());
    if (_items.remove(id.value) == null) {
      return const Result.failure(
        NotFoundFailure(message: 'Exercise not found'),
      );
    }
    _emit();
    return const Result.success(null);
  }

  @override
  ResultVoid restoreExercise(ExerciseEntity exercise) async {
    if (shouldFail) return const Result.failure(CacheFailure());
    _items[exercise.id.value] = exercise;
    _emit();
    return const Result.success(null);
  }
}
