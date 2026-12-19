abstract interface class ExperimentService {
  Future<void> initialize();
  String getTreatment(String experimentKey, {String defaultValue = 'C'});
  bool isEnabled(String flagKey, {bool defaultValue = false});
  void logExposure(String experimentKey, String treatment);
}
