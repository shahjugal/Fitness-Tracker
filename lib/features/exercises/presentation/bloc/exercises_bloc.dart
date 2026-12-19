import 'package:fitness_tracker/core/commands/command.dart';
import 'package:fitness_tracker/core/error/failures.dart';
import 'package:fitness_tracker/core/usecases/usecase.dart';
import 'package:fitness_tracker/core/utils/result.dart';
import 'package:fitness_tracker/features/exercises/domain/commands/delete_exercise_command.dart';
import 'package:fitness_tracker/features/exercises/domain/entities/exercise_entity.dart';
import 'package:fitness_tracker/features/exercises/domain/entities/exercise_enums.dart';
import 'package:fitness_tracker/features/exercises/domain/usecases/exercises_usecases.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:injectable/injectable.dart';

part 'exercises_bloc.freezed.dart';

enum ExercisesStatus { initial, loading, success, failure }

@freezed
sealed class ExercisesEvent with _$ExercisesEvent {
  const factory ExercisesEvent.started() = _Started;
  const factory ExercisesEvent.searchChanged(String query) = _SearchChanged;
  const factory ExercisesEvent.muscleFilterChanged(MuscleGroup? muscle) =
      _MuscleFilterChanged;
  const factory ExercisesEvent.equipmentFilterChanged(EquipmentType? equipment) =
      _EquipmentFilterChanged;
  const factory ExercisesEvent.created(ExerciseEntity exercise) = _Created;
  const factory ExercisesEvent.updated(ExerciseEntity exercise) = _Updated;
  const factory ExercisesEvent.deleted(ExerciseEntity exercise) = _Deleted;
  const factory ExercisesEvent.undoRequested() = _UndoRequested;
}

@freezed
abstract class ExercisesState with _$ExercisesState {
  const factory ExercisesState({
    @Default(ExercisesStatus.initial) ExercisesStatus status,
    @Default(<ExerciseEntity>[]) List<ExerciseEntity> allExercises,
    @Default('') String searchQuery,
    MuscleGroup? selectedMuscle,
    EquipmentType? selectedEquipment,
    Failure? failure,
    String? deletedExerciseName,
  }) = _ExercisesState;

  const ExercisesState._();

  List<ExerciseEntity> get filteredExercises {
    final q = searchQuery.trim().toLowerCase();
    return allExercises.where((e) {
      if (selectedMuscle != null && e.primaryMuscle != selectedMuscle) {
        return false;
      }
      if (selectedEquipment != null && e.equipment != selectedEquipment) {
        return false;
      }
      if (q.isEmpty) return true;
      return e.name.toLowerCase().contains(q) ||
          e.primaryMuscle.displayName.toLowerCase().contains(q) ||
          e.equipment.displayName.toLowerCase().contains(q);
    }).toList();
  }
}

@injectable
class ExercisesBloc extends Bloc<ExercisesEvent, ExercisesState> {
  ExercisesBloc(
    this._watchExercises,
    this._createExercise,
    this._updateExercise,
    this._deleteExercise,
    this._restoreExercise,
  ) : super(const ExercisesState()) {
    on<_Started>(_onStarted);
    on<_SearchChanged>(_onSearchChanged);
    on<_MuscleFilterChanged>(_onMuscleChanged);
    on<_EquipmentFilterChanged>(
      (event, emit) => emit(state.copyWith(selectedEquipment: event.equipment)),
    );
    on<_Created>(_onCreated);
    on<_Updated>(_onUpdated);
    on<_Deleted>(_onDeleted);
    on<_UndoRequested>(_onUndo);
  }

  final WatchExercisesUseCase _watchExercises;
  final CreateExerciseUseCase _createExercise;
  final UpdateExerciseUseCase _updateExercise;
  final DeleteExerciseUseCase _deleteExercise;
  final RestoreExerciseUseCase _restoreExercise;
  final CommandHistory _history = CommandHistory();

  Future<void> _onStarted(
    _Started event,
    Emitter<ExercisesState> emit,
  ) async {
    emit(state.copyWith(status: ExercisesStatus.loading));
    await emit.forEach<Result<List<ExerciseEntity>, Failure>>(
      _watchExercises(const NoParams()),
      onData: (result) => switch (result) {
        Success(:final value) => state.copyWith(
            status: ExercisesStatus.success,
            allExercises: value,
            failure: null,
          ),
        Err(:final failure) => state.copyWith(
            status: ExercisesStatus.failure,
            failure: failure,
          ),
      },
    );
  }

  void _onSearchChanged(_SearchChanged event, Emitter<ExercisesState> emit) {
    emit(state.copyWith(searchQuery: event.query));
  }

  void _onMuscleChanged(
    _MuscleFilterChanged event,
    Emitter<ExercisesState> emit,
  ) {
    emit(state.copyWith(selectedMuscle: event.muscle));
  }

  Future<void> _onCreated(_Created event, Emitter<ExercisesState> emit) async {
    final result = await _createExercise(event.exercise);
    if (result case Err(:final failure)) {
      emit(state.copyWith(failure: failure));
    }
  }

  Future<void> _onUpdated(_Updated event, Emitter<ExercisesState> emit) async {
    final result = await _updateExercise(event.exercise);
    if (result case Err(:final failure)) {
      emit(state.copyWith(failure: failure));
    }
  }

  Future<void> _onDeleted(_Deleted event, Emitter<ExercisesState> emit) async {
    final cmd = DeleteExerciseCommand(
      deleteExercise: _deleteExercise,
      restoreExercise: _restoreExercise,
      exercise: event.exercise,
    );
    final result = await _history.execute(cmd);
    switch (result) {
      case Success():
        emit(state.copyWith(deletedExerciseName: event.exercise.name));
      case Err(:final failure):
        emit(state.copyWith(failure: failure));
    }
  }

  Future<void> _onUndo(
    _UndoRequested event,
    Emitter<ExercisesState> emit,
  ) async {
    final result = await _history.undo();
    switch (result) {
      case Success():
        emit(state.copyWith(deletedExerciseName: null));
      case Err(:final failure):
        emit(state.copyWith(failure: failure));
    }
  }
}
