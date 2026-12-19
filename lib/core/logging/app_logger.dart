import 'package:talker_flutter/talker_flutter.dart';

class AppLogger {
  AppLogger(this.talker);

  final Talker talker;

  void debug(String message) => talker.debug(message);

  void info(String message) => talker.info(message);

  void warning(String message, [Object? error, StackTrace? stackTrace]) =>
      talker.warning(message, error, stackTrace);

  void error(String message, [Object? error, StackTrace? stackTrace]) =>
      talker.error(message, error, stackTrace);
}
