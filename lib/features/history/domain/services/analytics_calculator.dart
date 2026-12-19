import 'package:fitness_tracker/features/exercises/domain/entities/exercise_entity.dart';
import 'package:fitness_tracker/features/exercises/domain/entities/exercise_enums.dart';
import 'package:fitness_tracker/features/workout_log/domain/entities/workout_session_entity.dart';
import 'package:fitness_tracker/features/workout_log/domain/services/workout_stats_calculator.dart';

final class StreakStats {
  const StreakStats({
    required this.currentWeekStreak,
    required this.bestWeekStreak,
    required this.activeDays,
    required this.workoutsThisMonth,
  });

  final int currentWeekStreak;
  final int bestWeekStreak;
  final Set<DateTime> activeDays;
  final int workoutsThisMonth;
}

final class ExerciseProgressPoint {
  const ExerciseProgressPoint({
    required this.date,
    required this.maxWeightKg,
    required this.estimatedOneRepMaxKg,
    required this.sessionVolumeKg,
  });

  final DateTime date;
  final double maxWeightKg;
  final double estimatedOneRepMaxKg;
  final double sessionVolumeKg;
}

abstract final class AnalyticsCalculator {
  static DateTime _dayOnly(DateTime dt) {
    final local = dt.toLocal();
    return DateTime(local.year, local.month, local.day);
  }

  static DateTime _weekStart(DateTime day) =>
      day.subtract(Duration(days: day.weekday - 1));

  static StreakStats computeStreaks(
    List<WorkoutSessionEntity> history, {
    required DateTime referenceDate,
  }) {
    final activeDays = <DateTime>{};
    final activeWeeks = <DateTime>{};
    var thisMonthCount = 0;
    final ref = referenceDate.toLocal();

    for (final session in history) {
      final d = _dayOnly(session.finishedAt ?? session.startedAt);
      activeDays.add(d);
      activeWeeks.add(_weekStart(d));
      if (d.year == ref.year && d.month == ref.month) {
        thisMonthCount++;
      }
    }

    var currentStreak = 0;
    var cursor = _weekStart(DateTime(ref.year, ref.month, ref.day));
    if (!activeWeeks.contains(cursor)) {
      cursor = cursor.subtract(const Duration(days: 7));
    }
    while (activeWeeks.contains(cursor)) {
      currentStreak++;
      cursor = cursor.subtract(const Duration(days: 7));
    }

    final sortedWeeks = activeWeeks.toList()..sort();
    var bestStreak = 0;
    var run = 0;
    DateTime? prev;
    for (final w in sortedWeeks) {
      if (prev != null && w.difference(prev).inDays == 7) {
        run++;
      } else {
        run = 1;
      }
      if (run > bestStreak) bestStreak = run;
      prev = w;
    }

    return StreakStats(
      currentWeekStreak: currentStreak,
      bestWeekStreak: bestStreak,
      activeDays: activeDays,
      workoutsThisMonth: thisMonthCount,
    );
  }

  /// Counts completed working/failure/drop sets over the last [days] days.
  /// Primary muscle receives 1.0 credit, each secondary muscle receives 0.5.
  static Map<MuscleGroup, double> weeklyMuscleSets({
    required List<WorkoutSessionEntity> history,
    required List<ExerciseEntity> catalog,
    required DateTime referenceDate,
    int days = 7,
  }) {
    final byId = {for (final e in catalog) e.id.value: e};
    final cutoff = referenceDate.toUtc().subtract(Duration(days: days));
    final counts = <MuscleGroup, double>{};

    for (final session in history) {
      final ts = (session.finishedAt ?? session.startedAt).toUtc();
      if (ts.isBefore(cutoff)) continue;
      for (final ex in session.exercises) {
        final meta = byId[ex.exerciseId.value];
        if (meta == null) continue;
        final workingSets = ex.sets
            .where((s) => s.isCompleted && s.setType != WorkoutSetType.warmup)
            .length;
        if (workingSets == 0) continue;
        counts[meta.primaryMuscle] =
            (counts[meta.primaryMuscle] ?? 0) + workingSets;
        for (final sec in meta.secondaryMuscles) {
          counts[sec] = (counts[sec] ?? 0) + workingSets * 0.5;
        }
      }
    }
    final sorted = counts.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    return {for (final e in sorted) e.key: e.value};
  }

  /// Returns chronological progression series for one exercise (oldest first).
  static List<ExerciseProgressPoint> exerciseProgression({
    required List<WorkoutSessionEntity> history,
    required String exerciseId,
  }) {
    final points = <ExerciseProgressPoint>[];
    for (final session in history) {
      final date = session.finishedAt ?? session.startedAt;
      for (final ex in session.exercises) {
        if (ex.exerciseId.value != exerciseId) continue;
        var maxWeight = 0.0;
        var best1Rm = 0.0;
        for (final set in ex.sets) {
          if (!set.isCompleted || set.setType == WorkoutSetType.warmup) {
            continue;
          }
          final w = set.weightKg ?? 0;
          final r = set.reps ?? 0;
          if (w > maxWeight) maxWeight = w;
          final e1rm =
              WorkoutStatsCalculator.estimatedOneRepMaxKg(weightKg: w, reps: r);
          if (e1rm > best1Rm) best1Rm = e1rm;
        }
        final vol = WorkoutStatsCalculator.exerciseVolumeKg(ex);
        if (maxWeight > 0 || vol > 0) {
          points.add(
            ExerciseProgressPoint(
              date: date,
              maxWeightKg: maxWeight,
              estimatedOneRepMaxKg: best1Rm,
              sessionVolumeKg: vol,
            ),
          );
        }
      }
    }
    points.sort((a, b) => a.date.compareTo(b.date));
    return points;
  }
}
