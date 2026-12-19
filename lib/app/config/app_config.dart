import 'package:flutter_dotenv/flutter_dotenv.dart';

enum Flavor { mock, dev, staging, prod }

final class AppConfig {
  const AppConfig({
    required this.flavor,
    required this.baseUrl,
    required this.connectTimeoutMs,
    required this.receiveTimeoutMs,
    required this.enableTalkerScreen,
    required this.enableFirebaseExperiments,
  });

  factory AppConfig.fromEnv(Flavor flavor) {
    String readString(String key, {String fallback = ''}) =>
        dotenv.env[key] ?? fallback;

    int parseTimeout(String key, int fallback) {
      final raw = dotenv.env[key];
      if (raw == null || raw.isEmpty) return fallback;
      final parsed = int.tryParse(raw);
      if (parsed == null) {
        throw StateError('Invalid integer for env key $key: "$raw"');
      }
      return parsed;
    }

    bool parseBool(String key, {required bool fallback}) {
      final raw = dotenv.env[key]?.toLowerCase();
      if (raw == null || raw.isEmpty) return fallback;
      return raw == 'true' || raw == '1';
    }

    return AppConfig(
      flavor: flavor,
      baseUrl: flavor == Flavor.mock ? '' : readString('BASE_URL'),
      connectTimeoutMs: parseTimeout('CONNECT_TIMEOUT_MS', 15000),
      receiveTimeoutMs: parseTimeout('RECEIVE_TIMEOUT_MS', 15000),
      enableTalkerScreen: flavor != Flavor.prod,
      enableFirebaseExperiments: flavor != Flavor.mock &&
          parseBool('ENABLE_FIREBASE_EXPERIMENTS', fallback: true),
    );
  }

  final Flavor flavor;
  final String baseUrl;
  final int connectTimeoutMs;
  final int receiveTimeoutMs;
  final bool enableTalkerScreen;
  final bool enableFirebaseExperiments;
}
