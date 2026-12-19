import 'package:fitness_tracker/core/metrics/metric_annotations.dart';

final class MetricPoint {
  const MetricPoint({
    required this.name,
    required this.value,
    required this.unit,
    this.dimensions = const {},
    this.timestamp,
  });

  final String name;
  final num value;
  final MetricUnit unit;
  final Map<String, String> dimensions;
  final DateTime? timestamp;
}

abstract interface class MetricsPublisher {
  void publish(MetricPoint point);
  Future<void> flush();
}
