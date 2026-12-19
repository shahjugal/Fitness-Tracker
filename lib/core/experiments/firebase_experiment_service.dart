import 'dart:async';

import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_remote_config/firebase_remote_config.dart';
import 'package:fitness_tracker/core/experiments/experiment_service.dart';
import 'package:fitness_tracker/core/logging/app_logger.dart';
import 'package:injectable/injectable.dart';

@LazySingleton(as: ExperimentService, env: ['dev', 'staging', 'prod'])
class FirebaseExperimentService implements ExperimentService {
  FirebaseExperimentService(this._logger);

  final AppLogger _logger;
  FirebaseRemoteConfig? _remoteConfig;
  bool _initialized = false;

  static const Map<String, Object> _defaults = {
    'show_rpe_column': true,
    'enable_plate_hints': true,
  };

  @override
  Future<void> initialize() async {
    if (_initialized) return;
    _initialized = true;
    try {
      if (Firebase.apps.isEmpty) {
        await Firebase.initializeApp();
      }
      final remoteConfig = FirebaseRemoteConfig.instance;
      await remoteConfig.setDefaults(_defaults);
      await remoteConfig.setConfigSettings(
        RemoteConfigSettings(
          fetchTimeout: const Duration(seconds: 10),
          minimumFetchInterval: const Duration(hours: 1),
        ),
      );
      _remoteConfig = remoteConfig;
      unawaited(remoteConfig.fetchAndActivate());
      _logger.info('FirebaseExperimentService initialized.');
    } on Object catch (error, stackTrace) {
      _logger.warning(
        'Firebase Remote Config unavailable; using local defaults. '
        '(Add google-services.json via flutterfire configure to activate.)',
        error,
        stackTrace,
      );
    }
  }

  @override
  String getTreatment(String experimentKey, {String defaultValue = 'C'}) {
    final config = _remoteConfig;
    if (config == null) return defaultValue;
    final value = config.getString(experimentKey);
    return value.isEmpty ? defaultValue : value;
  }

  @override
  bool isEnabled(String flagKey, {bool defaultValue = false}) {
    final config = _remoteConfig;
    if (config == null) {
      final fallback = _defaults[flagKey];
      return fallback is bool ? fallback : defaultValue;
    }
    return config.getBool(flagKey);
  }

  @override
  void logExposure(String experimentKey, String treatment) {
    _logger.debug('Firebase experiment exposure [$experimentKey] -> $treatment');
  }
}
