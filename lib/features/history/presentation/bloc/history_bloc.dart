import 'package:fitness_tracker/core/commands/command.dart';
import 'package:fitness_tracker/core/error/failures.dart';
import 'package:fitness_tracker/core/usecases/usecase.dart';
import 'package:fitness_tracker/core/utils/result.dart';
import 'package:fitness_tracker/features/exercises/domain/entities/exercise_enums.dart';
import 'package:fitness_tracker/features/workout_log/domain/commands/workout_commands.dart';
import 'package:fitness_tracker/features/workout_log/domain/entities/workout_session_entity.dart';
import 'package:fitness_tracker/features/workout_log/domain/services/workout_stats_calculator.dart';
import 'package:fitness_tracker/features/workout_log/domain/usecases/workout_log_usecases.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:injectable/injectable.dart';

part 'history_bloc.freezed.dart';

enum HistoryStatus { initial, loading, success, failure }

@freezed
sealed class HistoryEvent with _$HistoryEvent {
  const factory HistoryEvent.started() = _Started;
  const factory HistoryEvent.deleted(WorkoutSessionEntity workout) = _Deleted;
  const factory HistoryEvent.undoRequested() = _UndoRequested;
}

@freezed
abstract class HistoryState with _$HistoryState {
  const factory HistoryState({
    @Default(HistoryStatus.initial) HistoryStatus status,
    @Default(<WorkoutSessionEntity>[]) List<WorkoutSessionEntity> workouts,
    @Default(<ExerciseId, ExercisePersonalRecord>{})
    Map<ExerciseId, ExercisePersonalRecord> personalRecords,
    Failure? failure,
    String? deletedWorkoutName,
  }) = _HistoryState;
}

@injectable
class HistoryBloc extends Bloc<HistoryEvent, HistoryState> {
  HistoryBloc(
    this._watchHistory,
    this._deleteWorkout,
    this._restoreWorkout,
  ) : super(const HistoryState()) {
    on<_Started>(_onStarted);
    on<_Deleted>(_onDeleted);
    on<_UndoRequested>(_onUndo);
  }

  final WatchWorkoutHistoryUseCase _watchHistory;
  final DeleteWorkoutUseCase _deleteWorkout;
  final RestoreWorkoutUseCase _restoreWorkout;
  final CommandHistory _history = CommandHistory();

  Future<void> _onStarted(
    _Started event,
    Emitter<HistoryState> emit,
  ) async {
    emit(state.copyWith(status: HistoryStatus.loading));
    await emit.forEach<Result<List<WorkoutSessionEntity>, Failure>>(
      _watchHistory(const NoParams()),
      onData: (result) => switch (result) {
        Success(:final value) => state.copyWith(
            status: HistoryStatus.success,
            workouts: value,
            personalRecords:
                WorkoutStatsCalculator.computePersonalRecords(value),
            failure: null,
          ),
        Err(:final failure) => state.copyWith(
            status: HistoryStatus.failure,
            failure: failure,
          ),
      },
    );
  }

  Future<void> _onDeleted(_Deleted event, Emitter<HistoryState> emit) async {
    final cmd = DeleteWorkoutCommand(
      deleteWorkout: _deleteWorkout,
      restoreWorkout: _restoreWorkout,
      workout: event.workout,
    );
    final result = await _history.execute(cmd);
    switch (result) {
      case Success():
        emit(state.copyWith(deletedWorkoutName: event.workout.name));
      case Err(:final failure):
        emit(state.copyWith(failure: failure));
    }
  }

  Future<void> _onUndo(
    _UndoRequested event,
    Emitter<HistoryState> emit,
  ) async {
    final result = await _history.undo();
    switch (result) {
      case Success():
        emit(state.copyWith(deletedWorkoutName: null));
      case Err(:final failure):
        emit(state.copyWith(failure: failure));
    }
  }
}
