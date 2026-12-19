enum MetricUnit { count, milliseconds, bytes, percent }

base class TrackMetric {
  const TrackMetric({
    required this.name,
    this.unit = MetricUnit.milliseconds,
    this.measureLatency = true,
    this.countFailures = true,
    this.dimensions = const {},
  });

  final String name;
  final MetricUnit unit;
  final bool measureLatency;
  final bool countFailures;
  final Map<String, String> dimensions;
}

final class Latency extends TrackMetric {
  const Latency(String name, {super.dimensions})
      : super(name: name, countFailures: false);
}

final class FailureCount extends TrackMetric {
  const FailureCount(String name, {super.dimensions})
      : super(
          name: name,
          unit: MetricUnit.count,
          measureLatency: false,
          countFailures: true,
        );
}
