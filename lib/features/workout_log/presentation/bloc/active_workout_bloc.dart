import 'package:fitness_tracker/core/commands/command.dart';
import 'package:fitness_tracker/core/error/failures.dart';
import 'package:fitness_tracker/core/utils/result.dart';
import 'package:fitness_tracker/features/exercises/domain/entities/exercise_entity.dart';
import 'package:fitness_tracker/features/routines/domain/entities/routine_entity.dart';
import 'package:fitness_tracker/features/workout_log/domain/commands/workout_commands.dart';
import 'package:fitness_tracker/features/workout_log/domain/entities/workout_session_entity.dart';
import 'package:fitness_tracker/features/workout_log/domain/services/gym_calculators.dart';
import 'package:fitness_tracker/features/workout_log/domain/usecases/workout_log_usecases.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:injectable/injectable.dart';
import 'package:uuid/uuid.dart';

part 'active_workout_bloc.freezed.dart';

enum ActiveWorkoutStatus { initial, loading, idle, active, finished, discarded, failure }

@freezed
sealed class ActiveWorkoutEvent with _$ActiveWorkoutEvent {
  const factory ActiveWorkoutEvent.started() = _Started;
  const factory ActiveWorkoutEvent.startEmptyRequested({
    @Default('Workout') String name,
  }) = _StartEmptyRequested;
  const factory ActiveWorkoutEvent.startFromRoutineRequested(
    RoutineEntity routine,
  ) = _StartFromRoutineRequested;
  const factory ActiveWorkoutEvent.nameChanged(String name) = _NameChanged;
  const factory ActiveWorkoutEvent.notesChanged(String notes) = _NotesChanged;
  const factory ActiveWorkoutEvent.exerciseAdded(ExerciseEntity exercise) =
      _ExerciseAdded;
  const factory ActiveWorkoutEvent.exerciseReplaced({
    required WorkoutExerciseId workoutExerciseId,
    required ExerciseEntity newExercise,
  }) = _ExerciseReplaced;
  const factory ActiveWorkoutEvent.exerciseRemoved(
    WorkoutExerciseId workoutExerciseId,
  ) = _ExerciseRemoved;
  const factory ActiveWorkoutEvent.exerciseNotesChanged({
    required WorkoutExerciseId workoutExerciseId,
    required String notes,
  }) = _ExerciseNotesChanged;
  const factory ActiveWorkoutEvent.supersetToggled(
    WorkoutExerciseId workoutExerciseId,
  ) = _SupersetToggled;
  const factory ActiveWorkoutEvent.warmUpSetsInserted({
    required WorkoutExerciseId workoutExerciseId,
    required List<WarmUpSetRecommendation> setsKg,
  }) = _WarmUpSetsInserted;
  const factory ActiveWorkoutEvent.editPastWorkoutRequested(
    WorkoutSessionEntity workout,
  ) = _EditPastWorkoutRequested;
  const factory ActiveWorkoutEvent.setAdded(
    WorkoutExerciseId workoutExerciseId,
  ) = _SetAdded;
  const factory ActiveWorkoutEvent.setRemoved({
    required WorkoutExerciseId workoutExerciseId,
    required WorkoutSetId setId,
  }) = _SetRemoved;
  const factory ActiveWorkoutEvent.setUpdated({
    required WorkoutExerciseId workoutExerciseId,
    required WorkoutSetEntity updatedSet,
  }) = _SetUpdated;
  const factory ActiveWorkoutEvent.setCompletionToggled({
    required WorkoutExerciseId workoutExerciseId,
    required WorkoutSetId setId,
  }) = _SetCompletionToggled;
  const factory ActiveWorkoutEvent.undoRequested() = _UndoRequested;
  const factory ActiveWorkoutEvent.redoRequested() = _RedoRequested;
  const factory ActiveWorkoutEvent.finishRequested() = _FinishRequested;
  const factory ActiveWorkoutEvent.discardRequested() = _DiscardRequested;
}

@freezed
abstract class ActiveWorkoutState with _$ActiveWorkoutState {
  const factory ActiveWorkoutState({
    @Default(ActiveWorkoutStatus.initial) ActiveWorkoutStatus status,
    WorkoutSessionEntity? session,
    Failure? failure,
    @Default(false) bool canUndo,
    @Default(false) bool canRedo,
    String? lastUndoLabel,
    int? triggerRestSeconds,
    WorkoutId? lastFinishedWorkoutId,
  }) = _ActiveWorkoutState;
}

@lazySingleton
class ActiveWorkoutBloc extends Bloc<ActiveWorkoutEvent, ActiveWorkoutState> {
  ActiveWorkoutBloc(
    this._getActive,
    this._saveActive,
    this._discardActive,
    this._finishWorkout,
    this._uuid,
  ) : super(const ActiveWorkoutState()) {
    on<_Started>(_onStarted);
    on<_StartEmptyRequested>(_onStartEmpty);
    on<_StartFromRoutineRequested>(_onStartFromRoutine);
    on<_NameChanged>(_onNameChanged);
    on<_NotesChanged>(_onNotesChanged);
    on<_ExerciseAdded>(_onExerciseAdded);
    on<_ExerciseReplaced>(_onExerciseReplaced);
    on<_ExerciseRemoved>(_onExerciseRemoved);
    on<_ExerciseNotesChanged>(_onExerciseNotesChanged);
    on<_SupersetToggled>(_onSupersetToggled);
    on<_WarmUpSetsInserted>(_onWarmUpSetsInserted);
    on<_EditPastWorkoutRequested>(_onEditPastWorkout);
    on<_SetAdded>(_onSetAdded);
    on<_SetRemoved>(_onSetRemoved);
    on<_SetUpdated>(_onSetUpdated);
    on<_SetCompletionToggled>(_onSetCompletionToggled);
    on<_UndoRequested>(_onUndo);
    on<_RedoRequested>(_onRedo);
    on<_FinishRequested>(_onFinish);
    on<_DiscardRequested>(_onDiscard);
  }

  final GetActiveWorkoutUseCase _getActive;
  final SaveActiveWorkoutUseCase _saveActive;
  final DiscardActiveWorkoutUseCase _discardActive;
  final FinishWorkoutUseCase _finishWorkout;
  final Uuid _uuid;
  final CommandHistory _history = CommandHistory();

  Future<void> _onStarted(
    _Started event,
    Emitter<ActiveWorkoutState> emit,
  ) async {
    emit(state.copyWith(status: ActiveWorkoutStatus.loading));
    final result = await _getActive();
    switch (result) {
      case Success(:final value):
        emit(
          ActiveWorkoutState(
            status: value == null
                ? ActiveWorkoutStatus.idle
                : ActiveWorkoutStatus.active,
            session: value,
          ),
        );
      case Err(:final failure):
        emit(
          state.copyWith(
            status: ActiveWorkoutStatus.failure,
            failure: failure,
          ),
        );
    }
  }

  Future<void> _onStartEmpty(
    _StartEmptyRequested event,
    Emitter<ActiveWorkoutState> emit,
  ) async {
    final session = WorkoutSessionEntity(
      id: WorkoutId('wk_${_uuid.v4()}'),
      name: event.name,
      startedAt: DateTime.now().toUtc(),
      isActive: true,
    );
    await _saveNewSession(session, emit);
  }

  Future<void> _onStartFromRoutine(
    _StartFromRoutineRequested event,
    Emitter<ActiveWorkoutState> emit,
  ) async {
    final routine = event.routine;
    final exercises = [
      for (final item in routine.exercises)
        WorkoutExerciseEntity(
          id: WorkoutExerciseId('wke_${_uuid.v4()}'),
          exerciseId: item.exerciseId,
          exerciseName: item.exerciseName,
          sortOrder: item.sortOrder,
          restSeconds: item.restSeconds,
          notes: item.notes,
          sets: [
            for (var i = 0; i < item.targetSets; i++)
              WorkoutSetEntity(
                id: WorkoutSetId('wks_${_uuid.v4()}'),
                sortOrder: i,
                weightKg: item.targetWeightKg,
                reps: item.targetMinReps,
              ),
          ],
        ),
    ];
    final session = WorkoutSessionEntity(
      id: WorkoutId('wk_${_uuid.v4()}'),
      name: routine.name,
      routineId: routine.id,
      startedAt: DateTime.now().toUtc(),
      isActive: true,
      exercises: exercises,
    );
    await _saveNewSession(session, emit);
  }

  Future<void> _saveNewSession(
    WorkoutSessionEntity session,
    Emitter<ActiveWorkoutState> emit,
  ) async {
    _history.clear();
    final result = await _saveActive(session);
    switch (result) {
      case Success(:final value):
        emit(
          ActiveWorkoutState(
            status: ActiveWorkoutStatus.active,
            session: value,
          ),
        );
      case Err(:final failure):
        emit(
          state.copyWith(
            status: ActiveWorkoutStatus.failure,
            failure: failure,
          ),
        );
    }
  }

  Future<void> _applyCommand({
    required String label,
    required WorkoutSessionEntity nextSession,
    required Emitter<ActiveWorkoutState> emit,
    int? triggerRestSeconds,
  }) async {
    final current = state.session;
    if (current == null) return;
    WorkoutSessionEntity? applied;
    final cmd = UpdateActiveWorkoutCommand(
      label: label,
      saveActiveWorkout: _saveActive,
      previousSession: current,
      nextSession: nextSession,
      onApplied: (saved) => applied = saved,
    );
    final result = await _history.execute(cmd);
    switch (result) {
      case Success():
        emit(
          state.copyWith(
            status: ActiveWorkoutStatus.active,
            session: applied ?? nextSession,
            failure: null,
            canUndo: _history.canUndo,
            canRedo: _history.canRedo,
            lastUndoLabel: _history.lastUndoLabel,
            triggerRestSeconds: triggerRestSeconds,
          ),
        );
      case Err(:final failure):
        emit(state.copyWith(failure: failure));
    }
  }

  Future<void> _onNameChanged(
    _NameChanged event,
    Emitter<ActiveWorkoutState> emit,
  ) async {
    final current = state.session;
    if (current == null || event.name.trim().isEmpty) return;
    await _applyCommand(
      label: 'Rename workout',
      nextSession: current.copyWith(name: event.name.trim()),
      emit: emit,
    );
  }

  Future<void> _onNotesChanged(
    _NotesChanged event,
    Emitter<ActiveWorkoutState> emit,
  ) async {
    final current = state.session;
    if (current == null) return;
    await _applyCommand(
      label: 'Update workout notes',
      nextSession: current.copyWith(notes: event.notes),
      emit: emit,
    );
  }

  Future<void> _onExerciseReplaced(
    _ExerciseReplaced event,
    Emitter<ActiveWorkoutState> emit,
  ) async {
    final current = state.session;
    if (current == null) return;
    final updated = current.exercises
        .map(
          (e) => e.id == event.workoutExerciseId
              ? e.copyWith(
                  exerciseId: event.newExercise.id,
                  exerciseName: event.newExercise.name,
                )
              : e,
        )
        .toList();
    await _applyCommand(
      label: 'Replace with ${event.newExercise.name}',
      nextSession: current.copyWith(exercises: updated),
      emit: emit,
    );
  }

  Future<void> _onExerciseAdded(
    _ExerciseAdded event,
    Emitter<ActiveWorkoutState> emit,
  ) async {
    final current = state.session;
    if (current == null) return;
    final added = WorkoutExerciseEntity(
      id: WorkoutExerciseId('wke_${_uuid.v4()}'),
      exerciseId: event.exercise.id,
      exerciseName: event.exercise.name,
      sortOrder: current.exercises.length,
      sets: [
        WorkoutSetEntity(
          id: WorkoutSetId('wks_${_uuid.v4()}'),
          sortOrder: 0,
        ),
      ],
    );
    await _applyCommand(
      label: 'Add ${event.exercise.name}',
      nextSession: current.copyWith(
        exercises: [...current.exercises, added],
      ),
      emit: emit,
    );
  }

  Future<void> _onExerciseRemoved(
    _ExerciseRemoved event,
    Emitter<ActiveWorkoutState> emit,
  ) async {
    final current = state.session;
    if (current == null) return;
    final updated = current.exercises
        .where((e) => e.id != event.workoutExerciseId)
        .toList();
    await _applyCommand(
      label: 'Remove exercise',
      nextSession: current.copyWith(exercises: updated),
      emit: emit,
    );
  }

  Future<void> _onExerciseNotesChanged(
    _ExerciseNotesChanged event,
    Emitter<ActiveWorkoutState> emit,
  ) async {
    final current = state.session;
    if (current == null) return;
    final updated = current.exercises
        .map(
          (e) => e.id == event.workoutExerciseId
              ? e.copyWith(notes: event.notes)
              : e,
        )
        .toList();
    await _applyCommand(
      label: 'Update exercise notes',
      nextSession: current.copyWith(exercises: updated),
      emit: emit,
    );
  }

  Future<void> _onSupersetToggled(
    _SupersetToggled event,
    Emitter<ActiveWorkoutState> emit,
  ) async {
    final current = state.session;
    if (current == null) return;
    final list = [...current.exercises];
    final idx = list.indexWhere((e) => e.id == event.workoutExerciseId);
    if (idx < 0) return;

    final target = list[idx];
    if (target.supersetId != null) {
      list[idx] = target.copyWith(supersetId: null);
      await _applyCommand(
        label: 'Unlink superset',
        nextSession: current.copyWith(exercises: list),
        emit: emit,
      );
      return;
    }

    // Link with next exercise if present, otherwise previous exercise.
    final pairIdx = idx + 1 < list.length
        ? idx + 1
        : (idx - 1 >= 0 ? idx - 1 : -1);
    if (pairIdx < 0) return;
    final groupId = list[pairIdx].supersetId ?? 'ss_${_uuid.v4().substring(0, 6)}';
    list[idx] = list[idx].copyWith(supersetId: groupId);
    list[pairIdx] = list[pairIdx].copyWith(supersetId: groupId);
    await _applyCommand(
      label: 'Link superset',
      nextSession: current.copyWith(exercises: list),
      emit: emit,
    );
  }

  Future<void> _onWarmUpSetsInserted(
    _WarmUpSetsInserted event,
    Emitter<ActiveWorkoutState> emit,
  ) async {
    final current = state.session;
    if (current == null || event.setsKg.isEmpty) return;
    final updated = current.exercises.map((ex) {
      if (ex.id != event.workoutExerciseId) return ex;
      final warmups = [
        for (var i = 0; i < event.setsKg.length; i++)
          WorkoutSetEntity(
            id: WorkoutSetId('wks_${_uuid.v4()}'),
            sortOrder: i,
            setType: WorkoutSetType.warmup,
            weightKg: event.setsKg[i].weight,
            reps: event.setsKg[i].reps,
          ),
      ];
      final combined = [...warmups, ...ex.sets];
      final reindexed = [
        for (var i = 0; i < combined.length; i++)
          combined[i].copyWith(sortOrder: i),
      ];
      return ex.copyWith(sets: reindexed);
    }).toList();
    await _applyCommand(
      label: 'Insert warm-up sets',
      nextSession: current.copyWith(exercises: updated),
      emit: emit,
    );
  }

  Future<void> _onEditPastWorkout(
    _EditPastWorkoutRequested event,
    Emitter<ActiveWorkoutState> emit,
  ) async {
    await _saveNewSession(event.workout, emit);
  }

  Future<void> _onSetAdded(
    _SetAdded event,
    Emitter<ActiveWorkoutState> emit,
  ) async {
    final current = state.session;
    if (current == null) return;
    final exercises = current.exercises.map((ex) {
      if (ex.id != event.workoutExerciseId) return ex;
      final prev = ex.sets.isEmpty ? null : ex.sets.last;
      final nextSet = WorkoutSetEntity(
        id: WorkoutSetId('wks_${_uuid.v4()}'),
        sortOrder: ex.sets.length,
        weightKg: prev?.weightKg,
        reps: prev?.reps,
      );
      return ex.copyWith(sets: [...ex.sets, nextSet]);
    }).toList();
    await _applyCommand(
      label: 'Add set',
      nextSession: current.copyWith(exercises: exercises),
      emit: emit,
    );
  }

  Future<void> _onSetRemoved(
    _SetRemoved event,
    Emitter<ActiveWorkoutState> emit,
  ) async {
    final current = state.session;
    if (current == null) return;
    final exercises = current.exercises.map((ex) {
      if (ex.id != event.workoutExerciseId) return ex;
      final sets = ex.sets.where((s) => s.id != event.setId).toList();
      return ex.copyWith(sets: sets);
    }).toList();
    await _applyCommand(
      label: 'Remove set',
      nextSession: current.copyWith(exercises: exercises),
      emit: emit,
    );
  }

  Future<void> _onSetUpdated(
    _SetUpdated event,
    Emitter<ActiveWorkoutState> emit,
  ) async {
    final current = state.session;
    if (current == null) return;
    final exercises = current.exercises.map((ex) {
      if (ex.id != event.workoutExerciseId) return ex;
      final sets = ex.sets
          .map((s) => s.id == event.updatedSet.id ? event.updatedSet : s)
          .toList();
      return ex.copyWith(sets: sets);
    }).toList();
    await _applyCommand(
      label: 'Update set',
      nextSession: current.copyWith(exercises: exercises),
      emit: emit,
    );
  }

  Future<void> _onSetCompletionToggled(
    _SetCompletionToggled event,
    Emitter<ActiveWorkoutState> emit,
  ) async {
    final current = state.session;
    if (current == null) return;
    int? restSeconds;
    final exercises = current.exercises.map((ex) {
      if (ex.id != event.workoutExerciseId) return ex;
      final sets = ex.sets.map((s) {
        if (s.id != event.setId) return s;
        final toggled = !s.isCompleted;
        if (toggled) restSeconds = ex.restSeconds;
        return s.copyWith(isCompleted: toggled);
      }).toList();
      return ex.copyWith(sets: sets);
    }).toList();
    await _applyCommand(
      label: restSeconds == null ? 'Uncheck set' : 'Complete set',
      nextSession: current.copyWith(exercises: exercises),
      emit: emit,
      triggerRestSeconds: restSeconds,
    );
  }

  Future<void> _onUndo(
    _UndoRequested event,
    Emitter<ActiveWorkoutState> emit,
  ) async {
    if (!_history.canUndo) return;
    final result = await _history.undo();
    switch (result) {
      case Success():
        final refreshed = await _getActive();
        emit(
          state.copyWith(
            session: refreshed.valueOrNull ?? state.session,
            canUndo: _history.canUndo,
            canRedo: _history.canRedo,
            lastUndoLabel: _history.lastUndoLabel,
            triggerRestSeconds: null,
          ),
        );
      case Err(:final failure):
        emit(state.copyWith(failure: failure));
    }
  }

  Future<void> _onRedo(
    _RedoRequested event,
    Emitter<ActiveWorkoutState> emit,
  ) async {
    if (!_history.canRedo) return;
    final result = await _history.redo();
    switch (result) {
      case Success():
        final refreshed = await _getActive();
        emit(
          state.copyWith(
            session: refreshed.valueOrNull ?? state.session,
            canUndo: _history.canUndo,
            canRedo: _history.canRedo,
            lastUndoLabel: _history.lastUndoLabel,
            triggerRestSeconds: null,
          ),
        );
      case Err(:final failure):
        emit(state.copyWith(failure: failure));
    }
  }

  Future<void> _onFinish(
    _FinishRequested event,
    Emitter<ActiveWorkoutState> emit,
  ) async {
    final current = state.session;
    if (current == null) return;
    final result = await _finishWorkout(current);
    switch (result) {
      case Success(:final value):
        _history.clear();
        emit(
          ActiveWorkoutState(
            status: ActiveWorkoutStatus.finished,
            lastFinishedWorkoutId: value.id,
          ),
        );
      case Err(:final failure):
        emit(state.copyWith(failure: failure));
    }
  }

  Future<void> _onDiscard(
    _DiscardRequested event,
    Emitter<ActiveWorkoutState> emit,
  ) async {
    final current = state.session;
    if (current == null) return;
    final result = await _discardActive(current.id);
    switch (result) {
      case Success():
        _history.clear();
        emit(const ActiveWorkoutState(status: ActiveWorkoutStatus.discarded));
      case Err(:final failure):
        emit(state.copyWith(failure: failure));
    }
  }
}
