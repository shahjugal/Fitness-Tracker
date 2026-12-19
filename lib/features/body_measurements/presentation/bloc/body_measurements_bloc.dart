import 'package:fitness_tracker/core/commands/command.dart';
import 'package:fitness_tracker/core/error/failures.dart';
import 'package:fitness_tracker/core/usecases/usecase.dart';
import 'package:fitness_tracker/core/utils/result.dart';
import 'package:fitness_tracker/features/body_measurements/domain/entities/body_measurement_entity.dart';
import 'package:fitness_tracker/features/body_measurements/domain/usecases/body_measurements_usecases.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:injectable/injectable.dart';

part 'body_measurements_bloc.freezed.dart';

enum BodyMeasurementsStatus { initial, loading, success, failure }

@freezed
sealed class BodyMeasurementsEvent with _$BodyMeasurementsEvent {
  const factory BodyMeasurementsEvent.started() = _Started;
  const factory BodyMeasurementsEvent.metricSelected(MeasurementMetric metric) =
      _MetricSelected;
  const factory BodyMeasurementsEvent.saved(BodyMeasurementEntity measurement) =
      _Saved;
  const factory BodyMeasurementsEvent.deleted(
    BodyMeasurementEntity measurement,
  ) = _Deleted;
  const factory BodyMeasurementsEvent.undoRequested() = _UndoRequested;
}

@freezed
abstract class BodyMeasurementsState with _$BodyMeasurementsState {
  const factory BodyMeasurementsState({
    @Default(BodyMeasurementsStatus.initial) BodyMeasurementsStatus status,
    @Default(<BodyMeasurementEntity>[])
    List<BodyMeasurementEntity> measurements,
    @Default(MeasurementMetric.weight) MeasurementMetric selectedMetric,
    Failure? failure,
    @Default(false) bool showDeletedUndo,
  }) = _BodyMeasurementsState;
}

@injectable
class BodyMeasurementsBloc
    extends Bloc<BodyMeasurementsEvent, BodyMeasurementsState> {
  BodyMeasurementsBloc(
    this._watch,
    this._save,
    this._delete,
    this._restore,
  ) : super(const BodyMeasurementsState()) {
    on<_Started>(_onStarted);
    on<_MetricSelected>(_onMetricSelected);
    on<_Saved>(_onSaved);
    on<_Deleted>(_onDeleted);
    on<_UndoRequested>(_onUndo);
  }

  final WatchMeasurementsUseCase _watch;
  final SaveMeasurementUseCase _save;
  final DeleteMeasurementUseCase _delete;
  final RestoreMeasurementUseCase _restore;
  final CommandHistory _history = CommandHistory();

  Future<void> _onStarted(
    _Started event,
    Emitter<BodyMeasurementsState> emit,
  ) async {
    emit(state.copyWith(status: BodyMeasurementsStatus.loading));
    await emit.forEach<Result<List<BodyMeasurementEntity>, Failure>>(
      _watch(const NoParams()),
      onData: (result) => switch (result) {
        Success(:final value) => state.copyWith(
            status: BodyMeasurementsStatus.success,
            measurements: value,
            failure: null,
          ),
        Err(:final failure) => state.copyWith(
            status: BodyMeasurementsStatus.failure,
            failure: failure,
          ),
      },
    );
  }

  void _onMetricSelected(
    _MetricSelected event,
    Emitter<BodyMeasurementsState> emit,
  ) {
    emit(state.copyWith(selectedMetric: event.metric));
  }

  Future<void> _onSaved(
    _Saved event,
    Emitter<BodyMeasurementsState> emit,
  ) async {
    final result = await _save(event.measurement);
    if (result case Err(:final failure)) {
      emit(state.copyWith(failure: failure));
    }
  }

  Future<void> _onDeleted(
    _Deleted event,
    Emitter<BodyMeasurementsState> emit,
  ) async {
    final cmd = DeleteMeasurementCommand(
      deleteMeasurement: _delete,
      restoreMeasurement: _restore,
      measurement: event.measurement,
    );
    final result = await _history.execute(cmd);
    switch (result) {
      case Success():
        emit(state.copyWith(showDeletedUndo: true));
      case Err(:final failure):
        emit(state.copyWith(failure: failure));
    }
  }

  Future<void> _onUndo(
    _UndoRequested event,
    Emitter<BodyMeasurementsState> emit,
  ) async {
    final result = await _history.undo();
    switch (result) {
      case Success():
        emit(state.copyWith(showDeletedUndo: false));
      case Err(:final failure):
        emit(state.copyWith(failure: failure));
    }
  }
}
