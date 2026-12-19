import 'package:fitness_tracker/core/logging/app_logger.dart';
import 'package:injectable/injectable.dart';

abstract interface class CrashReporter {
  void recordError(Object error, StackTrace? stackTrace, {String? reason});
}

@LazySingleton(as: CrashReporter)
class NoOpCrashReporter implements CrashReporter {
  const NoOpCrashReporter(this._logger);

  final AppLogger _logger;

  @override
  void recordError(Object error, StackTrace? stackTrace, {String? reason}) {
    _logger.error(reason ?? 'Unhandled error', error, stackTrace);
  }
}
