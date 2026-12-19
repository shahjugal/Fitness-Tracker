import 'dart:async';

import 'package:fitness_tracker/core/notifications/rest_timer_notification_service.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

@immutable
final class RestTimerState {
  const RestTimerState({
    this.remainingSeconds = 0,
    this.totalSeconds = 0,
    this.isRunning = false,
  });

  final int remainingSeconds;
  final int totalSeconds;
  final bool isRunning;

  double get progress => totalSeconds == 0
      ? 0
      : (remainingSeconds / totalSeconds).clamp(0.0, 1.0);
}

@injectable
class RestTimerCubit extends Cubit<RestTimerState> {
  RestTimerCubit([this._notifications]) : super(const RestTimerState());

  final RestTimerNotificationService? _notifications;
  Timer? _timer;

  void start(int seconds) {
    _timer?.cancel();
    if (seconds <= 0) {
      emit(const RestTimerState());
      return;
    }
    emit(
      RestTimerState(
        remainingSeconds: seconds,
        totalSeconds: seconds,
        isRunning: true,
      ),
    );
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      final next = state.remainingSeconds - 1;
      if (next <= 0) {
        _timer?.cancel();
        emit(const RestTimerState());
        unawaited(_notifications?.notifyRestFinished());
      } else {
        emit(
          RestTimerState(
            remainingSeconds: next,
            totalSeconds: state.totalSeconds,
            isRunning: true,
          ),
        );
      }
    });
  }

  void addSeconds(int delta) {
    if (!state.isRunning) return;
    final next = (state.remainingSeconds + delta).clamp(0, 600);
    if (next == 0) {
      skip();
      return;
    }
    emit(
      RestTimerState(
        remainingSeconds: next,
        totalSeconds: next > state.totalSeconds ? next : state.totalSeconds,
        isRunning: true,
      ),
    );
  }

  void skip() {
    _timer?.cancel();
    emit(const RestTimerState());
    unawaited(_notifications?.cancelAll());
  }

  @override
  Future<void> close() {
    _timer?.cancel();
    return super.close();
  }
}
