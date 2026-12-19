import 'package:bloc_test/bloc_test.dart';
import 'package:fitness_tracker/features/exercises/data/repositories/exercises_local_repository.dart';
import 'package:fitness_tracker/features/exercises/domain/entities/exercise_entity.dart';
import 'package:fitness_tracker/features/exercises/domain/entities/exercise_enums.dart';
import 'package:fitness_tracker/features/exercises/domain/usecases/exercises_usecases.dart';
import 'package:fitness_tracker/features/exercises/presentation/bloc/exercises_bloc.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  ExercisesBloc createBloc(ExercisesLocalRepository repo) => ExercisesBloc(
        WatchExercisesUseCase(repo),
        CreateExerciseUseCase(repo),
        UpdateExerciseUseCase(repo),
        DeleteExerciseUseCase(repo),
        RestoreExerciseUseCase(repo),
      );

  blocTest<ExercisesBloc, ExercisesState>(
    'filters exercises by search query and muscle group',
    build: () => createBloc(ExercisesLocalRepository.seeded()),
    act: (bloc) async {
      bloc.add(const ExercisesEvent.started());
      await Future<void>.delayed(const Duration(milliseconds: 20));
      bloc
        ..add(const ExercisesEvent.muscleFilterChanged(MuscleGroup.chest))
        ..add(const ExercisesEvent.searchChanged('bench'));
    },
    verify: (bloc) {
      expect(bloc.state.status, ExercisesStatus.success);
      expect(bloc.state.filteredExercises, isNotEmpty);
      expect(
        bloc.state.filteredExercises
            .every((e) => e.primaryMuscle == MuscleGroup.chest),
        isTrue,
      );
    },
  );

  blocTest<ExercisesBloc, ExercisesState>(
    'creates, deletes, and undoes deletion of a custom exercise',
    build: () => createBloc(ExercisesLocalRepository.seeded()),
    act: (bloc) async {
      const custom = ExerciseEntity(
        id: ExerciseId('ex_custom_test'),
        name: 'Zercher Squat',
        primaryMuscle: MuscleGroup.quadriceps,
        equipment: EquipmentType.barbell,
        category: ExerciseCategory.weightedReps,
        isCustom: true,
      );
      bloc.add(const ExercisesEvent.started());
      await Future<void>.delayed(const Duration(milliseconds: 20));
      bloc
        ..add(const ExercisesEvent.created(custom))
        ..add(const ExercisesEvent.deleted(custom));
      await Future<void>.delayed(const Duration(milliseconds: 20));
      bloc.add(const ExercisesEvent.undoRequested());
    },
    verify: (bloc) {
      expect(
        bloc.state.allExercises.any((e) => e.id.value == 'ex_custom_test'),
        isTrue,
      );
    },
  );
}
