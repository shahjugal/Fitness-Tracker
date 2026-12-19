import 'package:fitness_tracker/features/exercises/domain/entities/exercise_enums.dart';
import 'package:fitness_tracker/features/workout_log/domain/entities/workout_session_entity.dart';

abstract final class WorkoutStatsCalculator {
  /// Calculates total lifted volume across completed working/failure/drop sets.
  static double totalVolumeKg(WorkoutSessionEntity session) {
    var total = 0.0;
    for (final exercise in session.exercises) {
      total += exerciseVolumeKg(exercise);
    }
    return total;
  }

  static double exerciseVolumeKg(WorkoutExerciseEntity exercise) {
    var total = 0.0;
    for (final set in exercise.sets) {
      if (!set.isCompleted) continue;
      final weight = set.weightKg ?? 0;
      final reps = set.reps ?? 0;
      if (weight > 0 && reps > 0) {
        total += weight * reps;
      }
    }
    return total;
  }

  static int completedSetCount(WorkoutSessionEntity session) {
    var count = 0;
    for (final exercise in session.exercises) {
      for (final set in exercise.sets) {
        if (set.isCompleted) count++;
      }
    }
    return count;
  }

  static Duration sessionDuration(
    WorkoutSessionEntity session, {
    DateTime? now,
  }) {
    final end = session.finishedAt ?? now ?? session.startedAt;
    final diff = end.difference(session.startedAt);
    return diff.isNegative ? Duration.zero : diff;
  }

  /// Epley estimated 1RM formula. Returns weight itself when reps <= 1.
  static double estimatedOneRepMaxKg({
    required double weightKg,
    required int reps,
  }) {
    if (weightKg <= 0 || reps <= 0) return 0;
    if (reps == 1) return weightKg;
    return weightKg * (1 + reps / 30);
  }

  static Map<ExerciseId, ExercisePersonalRecord> computePersonalRecords(
    List<WorkoutSessionEntity> history,
  ) {
    final records = <String, ExercisePersonalRecord>{};
    for (final session in history) {
      final date = session.finishedAt ?? session.startedAt;
      for (final exercise in session.exercises) {
        final sessionVolume = exerciseVolumeKg(exercise);
        for (final set in exercise.sets) {
          if (!set.isCompleted || set.setType == WorkoutSetType.warmup) {
            continue;
          }
          final weight = set.weightKg ?? 0;
          final reps = set.reps ?? 0;
          if (weight <= 0 || reps <= 0) continue;
          final e1rm = estimatedOneRepMaxKg(weightKg: weight, reps: reps);
          final existing = records[exercise.exerciseId.value];
          if (existing == null) {
            records[exercise.exerciseId.value] = ExercisePersonalRecord(
              exerciseId: exercise.exerciseId,
              exerciseName: exercise.exerciseName,
              maxWeightKg: weight,
              maxRepsAtWeight: reps,
              estimatedOneRepMaxKg: e1rm,
              maxSessionVolumeKg: sessionVolume,
              achievedAt: date,
            );
          } else {
            final isBetterWeight = weight > existing.maxWeightKg ||
                (weight == existing.maxWeightKg &&
                    reps > existing.maxRepsAtWeight);
            records[exercise.exerciseId.value] = existing.copyWith(
              maxWeightKg: isBetterWeight ? weight : existing.maxWeightKg,
              maxRepsAtWeight: isBetterWeight ? reps : existing.maxRepsAtWeight,
              estimatedOneRepMaxKg: e1rm > existing.estimatedOneRepMaxKg
                  ? e1rm
                  : existing.estimatedOneRepMaxKg,
              maxSessionVolumeKg: sessionVolume > existing.maxSessionVolumeKg
                  ? sessionVolume
                  : existing.maxSessionVolumeKg,
              achievedAt: (isBetterWeight || e1rm > existing.estimatedOneRepMaxKg)
                  ? date
                  : existing.achievedAt,
            );
          }
        }
      }
    }
    return {
      for (final entry in records.entries) ExerciseId(entry.key): entry.value,
    };
  }

  /// Returns weekly volume buckets for the last [weeks] weeks (oldest first).
  static List<WeeklyVolumeBucket> weeklyVolumeBuckets(
    List<WorkoutSessionEntity> history, {
    required DateTime referenceDate,
    int weeks = 8,
  }) {
    final startOfCurrentWeek = _startOfWeek(referenceDate);
    final buckets = <DateTime, double>{};
    for (var i = weeks - 1; i >= 0; i--) {
      buckets[startOfCurrentWeek.subtract(Duration(days: i * 7))] = 0;
    }
    for (final session in history) {
      final weekStart = _startOfWeek(session.finishedAt ?? session.startedAt);
      final current = buckets[weekStart];
      if (current != null) {
        buckets[weekStart] = current + totalVolumeKg(session);
      }
    }
    return buckets.entries
        .map((e) => WeeklyVolumeBucket(weekStart: e.key, volumeKg: e.value))
        .toList();
  }

  static DateTime _startOfWeek(DateTime date) {
    final normalized = DateTime.utc(date.year, date.month, date.day);
    return normalized.subtract(Duration(days: normalized.weekday - 1));
  }
}

final class WeeklyVolumeBucket {
  const WeeklyVolumeBucket({
    required this.weekStart,
    required this.volumeKg,
  });

  final DateTime weekStart;
  final double volumeKg;
}
