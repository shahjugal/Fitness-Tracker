import 'package:fitness_tracker/core/metrics/metric_annotations.dart';
import 'package:fitness_tracker/core/metrics/metrics_publisher.dart';

abstract final class Metrics {
  static MetricsPublisher? _publisher;

  // Facade method mirrors template API; callers use Metrics.configure(impl).
  // ignore: use_setters_to_change_properties
  static void configure(MetricsPublisher publisher) => _publisher = publisher;

  static void push(
    String name,
    num value, {
    MetricUnit unit = MetricUnit.count,
    Map<String, String> dimensions = const {},
  }) {
    _publisher?.publish(
      MetricPoint(
        name: name,
        value: value,
        unit: unit,
        dimensions: dimensions,
        timestamp: DateTime.now(),
      ),
    );
  }

  static Future<void> flush() async {
    await _publisher?.flush();
  }

  static void resetForTest() => _publisher = null;
}
