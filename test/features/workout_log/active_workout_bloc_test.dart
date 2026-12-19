import 'package:bloc_test/bloc_test.dart';
import 'package:fitness_tracker/features/exercises/domain/entities/exercise_entity.dart';
import 'package:fitness_tracker/features/exercises/domain/entities/exercise_enums.dart';
import 'package:fitness_tracker/features/routines/data/seed/routine_seed_catalog.dart';
import 'package:fitness_tracker/features/workout_log/data/repositories/workout_log_local_repository.dart';
import 'package:fitness_tracker/features/workout_log/domain/usecases/workout_log_usecases.dart';
import 'package:fitness_tracker/features/workout_log/presentation/bloc/active_workout_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:uuid/uuid.dart';

void main() {
  ActiveWorkoutBloc createBloc(WorkoutLogLocalRepository repo) =>
      ActiveWorkoutBloc(
        GetActiveWorkoutUseCase(repo),
        SaveActiveWorkoutUseCase(repo),
        DiscardActiveWorkoutUseCase(repo),
        FinishWorkoutUseCase(repo),
        const Uuid(),
      );

  const bench = ExerciseEntity(
    id: ExerciseId('ex_bench_press_barbell'),
    name: 'Bench Press (Barbell)',
    primaryMuscle: MuscleGroup.chest,
    equipment: EquipmentType.barbell,
    category: ExerciseCategory.weightedReps,
  );

  blocTest<ActiveWorkoutBloc, ActiveWorkoutState>(
    'starts empty workout, adds exercise, supports undo/redo, and finishes',
    build: () => createBloc(WorkoutLogLocalRepository.seeded(history: [])),
    act: (bloc) async {
      bloc
        ..add(const ActiveWorkoutEvent.startEmptyRequested(name: 'Test'))
        ..add(const ActiveWorkoutEvent.exerciseAdded(bench));
      await Future<void>.delayed(const Duration(milliseconds: 20));
      bloc.add(const ActiveWorkoutEvent.undoRequested());
      await Future<void>.delayed(const Duration(milliseconds: 20));
      bloc.add(const ActiveWorkoutEvent.redoRequested());
      await Future<void>.delayed(const Duration(milliseconds: 20));
      bloc.add(const ActiveWorkoutEvent.finishRequested());
    },
    verify: (bloc) {
      expect(bloc.state.status, ActiveWorkoutStatus.finished);
      expect(bloc.state.lastFinishedWorkoutId, isNotNull);
    },
  );

  blocTest<ActiveWorkoutBloc, ActiveWorkoutState>(
    'starts workout from routine and triggers rest timer when checking set',
    build: () => createBloc(WorkoutLogLocalRepository.seeded(history: [])),
    act: (bloc) async {
      bloc.add(
        ActiveWorkoutEvent.startFromRoutineRequested(
          RoutineSeedCatalog.routines.first,
        ),
      );
      await Future<void>.delayed(const Duration(milliseconds: 20));
      final session = bloc.state.session;
      expect(session, isNotNull);
      if (session == null) return;
      final ex = session.exercises.first;
      bloc.add(
        ActiveWorkoutEvent.setCompletionToggled(
          workoutExerciseId: ex.id,
          setId: ex.sets.first.id,
        ),
      );
    },
    verify: (bloc) {
      expect(bloc.state.session?.exercises.first.sets.first.isCompleted, isTrue);
      expect(bloc.state.triggerRestSeconds, 120);
      expect(bloc.state.canUndo, isTrue);
    },
  );

  blocTest<ActiveWorkoutBloc, ActiveWorkoutState>(
    'links and unlinks superset across adjacent exercises and supports undo',
    build: () => createBloc(WorkoutLogLocalRepository.seeded(history: [])),
    act: (bloc) async {
      bloc.add(
        ActiveWorkoutEvent.startFromRoutineRequested(
          RoutineSeedCatalog.routines.first,
        ),
      );
      await Future<void>.delayed(const Duration(milliseconds: 20));
      final session = bloc.state.session;
      expect(session, isNotNull);
      if (session == null) return;
      final firstId = session.exercises[0].id;
      bloc.add(ActiveWorkoutEvent.supersetToggled(firstId));
      await Future<void>.delayed(const Duration(milliseconds: 20));
      expect(bloc.state.session?.exercises[0].supersetId, isNotNull);
      expect(
        bloc.state.session?.exercises[0].supersetId,
        bloc.state.session?.exercises[1].supersetId,
      );
      bloc.add(ActiveWorkoutEvent.supersetToggled(firstId));
      await Future<void>.delayed(const Duration(milliseconds: 20));
      expect(bloc.state.session?.exercises[0].supersetId, isNull);
    },
    verify: (bloc) {
      expect(bloc.state.canUndo, isTrue);
    },
  );
}
