import 'package:fitness_tracker/features/body_measurements/domain/entities/body_measurement_entity.dart';
import 'package:fitness_tracker/features/data_export/domain/services/workout_csv_formatter.dart';
import 'package:fitness_tracker/features/exercises/domain/entities/exercise_enums.dart';
import 'package:fitness_tracker/features/settings/domain/entities/user_preferences_entity.dart';
import 'package:fitness_tracker/features/workout_log/domain/entities/workout_session_entity.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final sampleWorkout = WorkoutSessionEntity(
    id: const WorkoutId('w1'),
    name: 'Push, "Heavy"',
    startedAt: DateTime.utc(2026, 7, 15, 9, 52),
    finishedAt: DateTime.utc(2026, 7, 15, 10, 48),
    notes: 'Line 1\nLine 2',
    exercises: const [
      WorkoutExerciseEntity(
        id: WorkoutExerciseId('we1'),
        exerciseId: ExerciseId('ex_bench'),
        exerciseName: 'Bench Press (Barbell)',
        sortOrder: 0,
        notes: 'Paused reps',
        sets: [
          WorkoutSetEntity(
            id: WorkoutSetId('s0'),
            sortOrder: 0,
            setType: WorkoutSetType.warmup,
            weightKg: 40,
            reps: 10,
            isCompleted: true,
          ),
          WorkoutSetEntity(
            id: WorkoutSetId('s1'),
            sortOrder: 1,
            weightKg: 80,
            reps: 5,
            rpe: 8.5,
            isCompleted: true,
          ),
          WorkoutSetEntity(
            id: WorkoutSetId('s2'),
            sortOrder: 2,
            setType: WorkoutSetType.drop,
            weightKg: 60,
            reps: 12,
            isCompleted: true,
          ),
          WorkoutSetEntity(
            id: WorkoutSetId('s3'),
            sortOrder: 3,
            setType: WorkoutSetType.failure,
            weightKg: 50,
            reps: 15,
            isCompleted: true,
          ),
        ],
      ),
    ],
  );

  test('exports Hevy-compatible 14-column metric workouts CSV with escaping', () {
    final csv = WorkoutCsvFormatter.formatWorkouts(
      [sampleWorkout],
      weightUnit: WeightUnit.kg,
    );
    final lines = csv.trimRight().split('\n');
    expect(
      lines.first,
      'title,start_time,end_time,description,exercise_title,superset_id,'
      'exercise_notes,set_index,set_type,weight_kg,reps,distance_km,'
      'duration_seconds,rpe',
    );
    expect(csv, contains('"Push, ""Heavy"""'));
    expect(csv, contains('"Line 1\nLine 2"'));
    expect(csv, contains(',0,warmup,40,10,,,'));
    expect(csv, contains(',1,normal,80,5,,,8.5'));
    expect(csv, contains(',2,dropset,60,12,,,'));
    expect(csv, contains(',3,failure,50,15,,,'));
  });

  test('adapts workout CSV header and values to imperial units', () {
    final csv = WorkoutCsvFormatter.formatWorkouts(
      [sampleWorkout],
      weightUnit: WeightUnit.lb,
    );
    expect(
      csv.split('\n').first,
      contains('weight_lbs,reps,distance_miles,duration_seconds,rpe'),
    );
    expect(csv, contains(',normal,176.37,5,,,8.5'));
  });

  test('exports body measurements CSV with selected units', () {
    final measurements = [
      BodyMeasurementEntity(
        id: const MeasurementId('bm1'),
        recordedAt: DateTime.utc(2026, 7, 15, 8),
        weightKg: 76.5,
        bodyFatPercent: 16.7,
        waistCm: 81.5,
        notes: 'Morning, fasted',
      ),
    ];
    final csv = WorkoutCsvFormatter.formatMeasurements(
      measurements,
      weightUnit: WeightUnit.kg,
      lengthUnit: LengthUnit.cm,
    );
    final lines = csv.trimRight().split('\n');
    expect(
      lines.first,
      'date,weight_kg,body_fat_percent,neck_cm,shoulders_cm,chest_cm,'
      'waist_cm,hips_cm,left_arm_cm,right_arm_cm,left_thigh_cm,right_thigh_cm,'
      'calves_cm,notes',
    );
    expect(lines[1], contains('76.5,16.7,,,,81.5'));
    expect(lines[1], contains('"Morning, fasted"'));
  });
}
