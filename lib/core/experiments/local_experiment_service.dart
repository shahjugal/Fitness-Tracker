import 'package:fitness_tracker/core/experiments/experiment_service.dart';
import 'package:fitness_tracker/core/logging/app_logger.dart';
import 'package:injectable/injectable.dart';

@Environment('mock')
@LazySingleton(as: ExperimentService)
class LocalExperimentService implements ExperimentService {
  @factoryMethod
  LocalExperimentService(this._logger)
      : _treatments = {},
        _flags = {
          'show_rpe_column': true,
          'enable_plate_hints': true,
        };

  LocalExperimentService.withOverrides({
    this._logger,
    Map<String, String>? treatmentOverrides,
    Map<String, bool>? flagOverrides,
  })  : _treatments = {...?treatmentOverrides},
        _flags = {...?flagOverrides};

  final AppLogger? _logger;
  final Map<String, String> _treatments;
  final Map<String, bool> _flags;

  @override
  Future<void> initialize() async {}

  @override
  String getTreatment(String experimentKey, {String defaultValue = 'C'}) =>
      _treatments[experimentKey] ?? defaultValue;

  @override
  bool isEnabled(String flagKey, {bool defaultValue = false}) =>
      _flags[flagKey] ?? defaultValue;

  @override
  void logExposure(String experimentKey, String treatment) {
    _logger?.debug('Experiment exposure [$experimentKey] -> $treatment');
  }
}
