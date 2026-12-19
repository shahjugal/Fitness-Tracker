import 'package:fitness_tracker/core/metrics/metrics_publisher.dart';
import 'package:injectable/injectable.dart';

@LazySingleton(as: MetricsPublisher)
class LocalMetricsPublisher implements MetricsPublisher {
  final List<MetricPoint> recorded = [];

  @override
  void publish(MetricPoint point) => recorded.add(point);

  @override
  Future<void> flush() async {}
}
