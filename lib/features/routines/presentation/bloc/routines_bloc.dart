import 'package:fitness_tracker/core/commands/command.dart';
import 'package:fitness_tracker/core/error/failures.dart';
import 'package:fitness_tracker/core/usecases/usecase.dart';
import 'package:fitness_tracker/core/utils/result.dart';
import 'package:fitness_tracker/features/routines/domain/commands/delete_routine_command.dart';
import 'package:fitness_tracker/features/routines/domain/entities/routine_entity.dart';
import 'package:fitness_tracker/features/routines/domain/usecases/routines_usecases.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:injectable/injectable.dart';
import 'package:uuid/uuid.dart';

part 'routines_bloc.freezed.dart';

enum RoutinesStatus { initial, loading, success, failure }

@freezed
sealed class RoutinesEvent with _$RoutinesEvent {
  const factory RoutinesEvent.started() = _Started;
  const factory RoutinesEvent.saved(RoutineEntity routine) = _Saved;
  const factory RoutinesEvent.duplicated(RoutineEntity routine) = _Duplicated;
  const factory RoutinesEvent.deleted(RoutineEntity routine) = _Deleted;
  const factory RoutinesEvent.folderSaved(RoutineFolderEntity folder) =
      _FolderSaved;
  const factory RoutinesEvent.folderSelected(RoutineFolderId? folderId) =
      _FolderSelected;
  const factory RoutinesEvent.undoRequested() = _UndoRequested;
}

@freezed
abstract class RoutinesState with _$RoutinesState {
  const factory RoutinesState({
    @Default(RoutinesStatus.initial) RoutinesStatus status,
    @Default(<RoutineEntity>[]) List<RoutineEntity> routines,
    @Default(<RoutineFolderEntity>[]) List<RoutineFolderEntity> folders,
    RoutineFolderId? selectedFolderId,
    Failure? failure,
    String? deletedRoutineName,
  }) = _RoutinesState;

  const RoutinesState._();

  List<RoutineEntity> get filteredRoutines {
    final folderId = selectedFolderId;
    if (folderId == null) return routines;
    return routines.where((r) => r.folderId == folderId).toList();
  }
}

@injectable
class RoutinesBloc extends Bloc<RoutinesEvent, RoutinesState> {
  RoutinesBloc(
    this._watchRoutines,
    this._watchFolders,
    this._saveRoutine,
    this._saveFolder,
    this._deleteRoutine,
    this._restoreRoutine,
    this._uuid,
  ) : super(const RoutinesState()) {
    on<_Started>(_onStarted);
    on<_Saved>(_onSaved);
    on<_Duplicated>(_onDuplicated);
    on<_Deleted>(_onDeleted);
    on<_FolderSaved>(_onFolderSaved);
    on<_FolderSelected>(
      (event, emit) => emit(state.copyWith(selectedFolderId: event.folderId)),
    );
    on<_UndoRequested>(_onUndo);
  }

  final WatchRoutinesUseCase _watchRoutines;
  final WatchFoldersUseCase _watchFolders;
  final SaveRoutineUseCase _saveRoutine;
  final SaveFolderUseCase _saveFolder;
  final DeleteRoutineUseCase _deleteRoutine;
  final RestoreRoutineUseCase _restoreRoutine;
  final Uuid _uuid;
  final CommandHistory _history = CommandHistory();

  Future<void> _onStarted(
    _Started event,
    Emitter<RoutinesState> emit,
  ) async {
    emit(state.copyWith(status: RoutinesStatus.loading));
    await Future.wait([
      emit.forEach<Result<List<RoutineEntity>, Failure>>(
        _watchRoutines(const NoParams()),
        onData: (result) => switch (result) {
          Success(:final value) => state.copyWith(
              status: RoutinesStatus.success,
              routines: value,
              failure: null,
            ),
          Err(:final failure) => state.copyWith(
              status: RoutinesStatus.failure,
              failure: failure,
            ),
        },
      ),
      emit.forEach<Result<List<RoutineFolderEntity>, Failure>>(
        _watchFolders(const NoParams()),
        onData: (result) => switch (result) {
          Success(:final value) => state.copyWith(folders: value),
          Err() => state,
        },
      ),
    ]);
  }

  Future<void> _onSaved(_Saved event, Emitter<RoutinesState> emit) async {
    final result = await _saveRoutine(event.routine);
    if (result case Err(:final failure)) {
      emit(state.copyWith(failure: failure));
    }
  }

  Future<void> _onDuplicated(
    _Duplicated event,
    Emitter<RoutinesState> emit,
  ) async {
    final now = DateTime.now().toUtc();
    final copy = event.routine.copyWith(
      id: RoutineId('routine_${_uuid.v4()}'),
      name: '${event.routine.name} (Copy)',
      createdAt: now,
      updatedAt: now,
      exercises: [
        for (final ex in event.routine.exercises)
          ex.copyWith(id: RoutineExerciseId('re_${_uuid.v4()}')),
      ],
    );
    final result = await _saveRoutine(copy);
    if (result case Err(:final failure)) {
      emit(state.copyWith(failure: failure));
    }
  }

  Future<void> _onFolderSaved(
    _FolderSaved event,
    Emitter<RoutinesState> emit,
  ) async {
    final result = await _saveFolder(event.folder);
    if (result case Err(:final failure)) {
      emit(state.copyWith(failure: failure));
    }
  }

  Future<void> _onDeleted(_Deleted event, Emitter<RoutinesState> emit) async {
    final cmd = DeleteRoutineCommand(
      deleteRoutine: _deleteRoutine,
      restoreRoutine: _restoreRoutine,
      routine: event.routine,
    );
    final result = await _history.execute(cmd);
    switch (result) {
      case Success():
        emit(state.copyWith(deletedRoutineName: event.routine.name));
      case Err(:final failure):
        emit(state.copyWith(failure: failure));
    }
  }

  Future<void> _onUndo(
    _UndoRequested event,
    Emitter<RoutinesState> emit,
  ) async {
    final result = await _history.undo();
    switch (result) {
      case Success():
        emit(state.copyWith(deletedRoutineName: null));
      case Err(:final failure):
        emit(state.copyWith(failure: failure));
    }
  }
}
