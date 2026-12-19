import 'package:fitness_tracker/features/settings/domain/entities/user_preferences_entity.dart';
import 'package:fitness_tracker/features/workout_log/domain/entities/workout_session_entity.dart';

final class PlateLoadResult {
  const PlateLoadResult({
    required this.platesPerSide,
    required this.achievedWeight,
    required this.remainder,
  });

  /// Map of plate weight -> count per side (largest first).
  final Map<double, int> platesPerSide;
  final double achievedWeight;
  final double remainder;
}

final class WarmUpSetRecommendation {
  const WarmUpSetRecommendation({
    required this.weight,
    required this.reps,
    required this.percentOfWorking,
  });

  final double weight;
  final int reps;
  final int percentOfWorking;
}

/// Pure-Dart barbell Plate Calculator.
abstract final class PlateCalculator {
  static const List<double> metricPlates = [25, 20, 15, 10, 5, 2.5, 1.25];
  static const List<double> imperialPlates = [45, 35, 25, 10, 5, 2.5];

  static PlateLoadResult calculate({
    required double targetWeight,
    required WeightUnit unit,
    double? barWeight,
    List<double>? availablePlates,
  }) {
    final bar = barWeight ?? (unit == WeightUnit.kg ? 20 : 45);
    final plates = availablePlates ??
        (unit == WeightUnit.kg ? metricPlates : imperialPlates);
    if (targetWeight <= bar) {
      return PlateLoadResult(
        platesPerSide: const {},
        achievedWeight: bar,
        remainder: 0,
      );
    }

    var remainingPerSide = (targetWeight - bar) / 2;
    final loaded = <double, int>{};
    for (final plate in plates) {
      if (plate <= 0) continue;
      final count = (remainingPerSide + 1e-6) ~/ plate;
      if (count > 0) {
        loaded[plate] = count;
        remainingPerSide -= plate * count;
      }
    }
    final sideTotal = loaded.entries.fold<double>(
      0,
      (sum, entry) => sum + entry.key * entry.value,
    );
    final achieved = bar + sideTotal * 2;
    final remainder = (targetWeight - achieved).abs() < 0.01
        ? 0.0
        : double.parse((targetWeight - achieved).toStringAsFixed(2));
    return PlateLoadResult(
      platesPerSide: loaded,
      achievedWeight: double.parse(achieved.toStringAsFixed(2)),
      remainder: remainder,
    );
  }
}

/// Pure-Dart Warm-Up Set Generator.
abstract final class WarmUpCalculator {
  static double _roundToStep(double value, double step) =>
      (value / step).round() * step;

  static List<WarmUpSetRecommendation> generate({
    required double workingWeight,
    required WeightUnit unit,
    double? barWeight,
  }) {
    final bar = barWeight ?? (unit == WeightUnit.kg ? 20 : 45);
    final step = unit == WeightUnit.kg ? 2.5 : 5.0;
    if (workingWeight <= bar) {
      return [
        WarmUpSetRecommendation(
          weight: workingWeight,
          reps: 8,
          percentOfWorking: 100,
        ),
      ];
    }

    final scheme = [
      (percent: 0, reps: 10, weight: bar),
      (
        percent: 50,
        reps: 5,
        weight: _roundToStep(workingWeight * 0.5, step),
      ),
      (
        percent: 70,
        reps: 3,
        weight: _roundToStep(workingWeight * 0.7, step),
      ),
      (
        percent: 85,
        reps: 1,
        weight: _roundToStep(workingWeight * 0.85, step),
      ),
    ];

    final out = <WarmUpSetRecommendation>[];
    for (final item in scheme) {
      final w = item.weight < bar ? bar : item.weight;
      if (w >= workingWeight) continue;
      if (out.isNotEmpty && out.last.weight == w) continue;
      out.add(
        WarmUpSetRecommendation(
          weight: w,
          reps: item.reps,
          percentOfWorking: item.percent,
        ),
      );
    }
    return out;
  }
}

/// Pure-Dart 1RM Calculator (Epley & Brzycki) with percentage rep table.
abstract final class OneRmCalculator {
  static double epley({required double weight, required int reps}) {
    if (weight <= 0 || reps <= 0) return 0;
    if (reps == 1) return weight;
    return weight * (1 + reps / 30);
  }

  static double brzycki({required double weight, required int reps}) {
    if (weight <= 0 || reps <= 0) return 0;
    if (reps == 1) return weight;
    final denominator = 1.0278 - 0.0278 * reps;
    if (denominator <= 0) return weight;
    return weight / denominator;
  }

  static List<({int reps, int percent, double weight})> repTable(double oneRm) {
    const entries = [
      (reps: 1, percent: 100),
      (reps: 2, percent: 95),
      (reps: 4, percent: 90),
      (reps: 6, percent: 85),
      (reps: 8, percent: 80),
      (reps: 10, percent: 75),
      (reps: 12, percent: 70),
    ];
    return [
      for (final e in entries)
        (
          reps: e.reps,
          percent: e.percent,
          weight: double.parse((oneRm * e.percent / 100).toStringAsFixed(1)),
        ),
    ];
  }
}

/// Helper to look up previous session sets for an exercise (for PREVIOUS column).
abstract final class PreviousSetsLookup {
  static List<WorkoutSetEntity> latestSetsForExercise({
    required List<WorkoutSessionEntity> history,
    required String exerciseId,
  }) {
    for (final session in history) {
      for (final ex in session.exercises) {
        if (ex.exerciseId.value == exerciseId && ex.sets.isNotEmpty) {
          return ex.sets;
        }
      }
    }
    return const [];
  }
}
