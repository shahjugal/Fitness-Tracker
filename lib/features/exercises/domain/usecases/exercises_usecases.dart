import 'package:fitness_tracker/core/usecases/usecase.dart';
import 'package:fitness_tracker/core/utils/typedefs.dart';
import 'package:fitness_tracker/features/exercises/domain/entities/exercise_entity.dart';
import 'package:fitness_tracker/features/exercises/domain/entities/exercise_enums.dart';
import 'package:fitness_tracker/features/exercises/domain/repositories/exercises_repository.dart';
import 'package:injectable/injectable.dart';

@injectable
class WatchExercisesUseCase
    implements StreamUseCase<List<ExerciseEntity>, NoParams> {
  const WatchExercisesUseCase(this._repository);
  final ExercisesRepository _repository;

  @override
  ResultStream<List<ExerciseEntity>> call(NoParams params) =>
      _repository.watchExercises();
}

@injectable
class GetExercisesUseCase implements NoParamsUseCase<List<ExerciseEntity>> {
  const GetExercisesUseCase(this._repository);
  final ExercisesRepository _repository;

  @override
  ResultFuture<List<ExerciseEntity>> call() => _repository.getExercises();
}

@injectable
class GetExerciseByIdUseCase implements UseCase<ExerciseEntity, ExerciseId> {
  const GetExerciseByIdUseCase(this._repository);
  final ExercisesRepository _repository;

  @override
  ResultFuture<ExerciseEntity> call(ExerciseId params) =>
      _repository.getExerciseById(params);
}

@injectable
class CreateExerciseUseCase
    implements UseCase<ExerciseEntity, ExerciseEntity> {
  const CreateExerciseUseCase(this._repository);
  final ExercisesRepository _repository;

  @override
  ResultFuture<ExerciseEntity> call(ExerciseEntity params) =>
      _repository.createExercise(params);
}

@injectable
class UpdateExerciseUseCase implements UseCase<void, ExerciseEntity> {
  const UpdateExerciseUseCase(this._repository);
  final ExercisesRepository _repository;

  @override
  ResultVoid call(ExerciseEntity params) => _repository.updateExercise(params);
}

@injectable
class DeleteExerciseUseCase implements UseCase<void, ExerciseId> {
  const DeleteExerciseUseCase(this._repository);
  final ExercisesRepository _repository;

  @override
  ResultVoid call(ExerciseId params) => _repository.deleteExercise(params);
}

@injectable
class RestoreExerciseUseCase implements UseCase<void, ExerciseEntity> {
  const RestoreExerciseUseCase(this._repository);
  final ExercisesRepository _repository;

  @override
  ResultVoid call(ExerciseEntity params) => _repository.restoreExercise(params);
}
