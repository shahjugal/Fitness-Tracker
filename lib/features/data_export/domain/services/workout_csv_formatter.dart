import 'package:fitness_tracker/features/body_measurements/domain/entities/body_measurement_entity.dart';
import 'package:fitness_tracker/features/settings/domain/entities/user_preferences_entity.dart';
import 'package:fitness_tracker/features/workout_log/domain/entities/workout_session_entity.dart';
import 'package:intl/intl.dart';

/// Pure-Dart formatter producing Hevy-compatible 14-column workout CSVs
/// and body-measurement CSVs using RFC-4180 escaping.
abstract final class WorkoutCsvFormatter {
  static final DateFormat _hevyTimestamp = DateFormat('d MMM yyyy, HH:mm');
  static final DateFormat _dateOnly = DateFormat('yyyy-MM-dd');

  static String formatWorkouts(
    List<WorkoutSessionEntity> workouts, {
    required WeightUnit weightUnit,
  }) {
    final weightHeader = weightUnit == WeightUnit.kg ? 'weight_kg' : 'weight_lbs';
    final distanceHeader =
        weightUnit == WeightUnit.kg ? 'distance_km' : 'distance_miles';
    final buffer = StringBuffer()
      ..writeln(
        'title,start_time,end_time,description,exercise_title,superset_id,'
        'exercise_notes,set_index,set_type,$weightHeader,reps,$distanceHeader,'
        'duration_seconds,rpe',
      );

    for (final workout in workouts) {
      final startTime = _hevyTimestamp.format(workout.startedAt.toLocal());
      final endTime = workout.finishedAt == null
          ? ''
          : _hevyTimestamp.format((workout.finishedAt ?? workout.startedAt).toLocal());
      for (final exercise in workout.exercises) {
        for (var i = 0; i < exercise.sets.length; i++) {
          final set = exercise.sets[i];
          final weightValue = set.weightKg == null
              ? ''
              : _formatNumber(weightUnit.fromKg(set.weightKg ?? 0));
          final row = [
            workout.name,
            startTime,
            endTime,
            workout.notes,
            exercise.exerciseName,
            exercise.supersetId ?? '',
            exercise.notes,
            '$i',
            _csvSetType(set.setType),
            weightValue,
            set.reps?.toString() ?? '',
            '', // distance (reserved for upcoming cardio distance input)
            set.durationSeconds?.toString() ?? '',
            if (set.rpe case final rpe?) _formatNumber(rpe) else '',
          ];
          buffer.writeln(row.map(_escapeCsv).join(','));
        }
      }
    }
    return buffer.toString();
  }

  static String formatMeasurements(
    List<BodyMeasurementEntity> measurements, {
    required WeightUnit weightUnit,
    required LengthUnit lengthUnit,
  }) {
    final wUnit = weightUnit == WeightUnit.kg ? 'kg' : 'lbs';
    final lUnit = lengthUnit == LengthUnit.cm ? 'cm' : 'in';
    final buffer = StringBuffer()
      ..writeln(
        'date,weight_$wUnit,body_fat_percent,neck_$lUnit,shoulders_$lUnit,'
        'chest_$lUnit,waist_$lUnit,hips_$lUnit,left_arm_$lUnit,right_arm_$lUnit,'
        'left_thigh_$lUnit,right_thigh_$lUnit,calves_$lUnit,notes',
      );

    for (final m in measurements) {
      String fmtWeight(double? kg) =>
          kg == null ? '' : _formatNumber(weightUnit.fromKg(kg));
      String fmtLen(double? cm) =>
          cm == null ? '' : _formatNumber(lengthUnit.fromCm(cm));
      final row = [
        _dateOnly.format(m.recordedAt.toLocal()),
        fmtWeight(m.weightKg),
        if (m.bodyFatPercent case final bf?) _formatNumber(bf) else '',
        fmtLen(m.neckCm),
        fmtLen(m.shouldersCm),
        fmtLen(m.chestCm),
        fmtLen(m.waistCm),
        fmtLen(m.hipsCm),
        fmtLen(m.leftArmCm),
        fmtLen(m.rightArmCm),
        fmtLen(m.leftThighCm),
        fmtLen(m.rightThighCm),
        fmtLen(m.calvesCm),
        m.notes,
      ];
      buffer.writeln(row.map(_escapeCsv).join(','));
    }
    return buffer.toString();
  }

  static String _csvSetType(WorkoutSetType type) => switch (type) {
        WorkoutSetType.working => 'normal',
        WorkoutSetType.warmup => 'warmup',
        WorkoutSetType.drop => 'dropset',
        WorkoutSetType.failure => 'failure',
      };

  static String _formatNumber(double value) {
    final rounded = double.parse(value.toStringAsFixed(2));
    return rounded == rounded.roundToDouble()
        ? rounded.toStringAsFixed(0)
        : rounded.toString();
  }

  static String _escapeCsv(String field) {
    final needsQuoting = field.contains(',') ||
        field.contains('"') ||
        field.contains('\n') ||
        field.contains('\r');
    if (!needsQuoting) return field;
    final escaped = field.replaceAll('"', '""');
    return '"$escaped"';
  }
}
