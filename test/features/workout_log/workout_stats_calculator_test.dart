import 'package:fitness_tracker/features/exercises/domain/entities/exercise_enums.dart';
import 'package:fitness_tracker/features/workout_log/domain/entities/workout_session_entity.dart';
import 'package:fitness_tracker/features/workout_log/domain/services/workout_stats_calculator.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final sample = WorkoutSessionEntity(
    id: const WorkoutId('w1'),
    name: 'Push',
    startedAt: DateTime.utc(2026, 12, 18, 10),
    finishedAt: DateTime.utc(2026, 12, 18, 11),
    exercises: const [
      WorkoutExerciseEntity(
        id: WorkoutExerciseId('we1'),
        exerciseId: ExerciseId('ex_bench'),
        exerciseName: 'Bench Press',
        sortOrder: 0,
        sets: [
          WorkoutSetEntity(
            id: WorkoutSetId('s1'),
            sortOrder: 0,
            setType: WorkoutSetType.warmup,
            weightKg: 40,
            reps: 10,
            isCompleted: true,
          ),
          WorkoutSetEntity(
            id: WorkoutSetId('s2'),
            sortOrder: 1,
            weightKg: 80,
            reps: 5,
            isCompleted: true,
          ),
          WorkoutSetEntity(
            id: WorkoutSetId('s3'),
            sortOrder: 2,
            weightKg: 100,
            reps: 5,
          ),
        ],
      ),
    ],
  );

  test('computes volume and completed sets excluding unchecked sets', () {
    expect(WorkoutStatsCalculator.totalVolumeKg(sample), 800);
    expect(WorkoutStatsCalculator.completedSetCount(sample), 2);
    expect(WorkoutStatsCalculator.sessionDuration(sample), const Duration(hours: 1));
  });

  test('computes Epley 1RM and ignores warmup sets for PRs', () {
    expect(
      WorkoutStatsCalculator.estimatedOneRepMaxKg(weightKg: 100, reps: 1),
      100,
    );
    expect(
      WorkoutStatsCalculator.estimatedOneRepMaxKg(weightKg: 80, reps: 5),
      closeTo(93.33, 0.01),
    );
    final prs = WorkoutStatsCalculator.computePersonalRecords([sample]);
    final bench = prs[const ExerciseId('ex_bench')];
    expect(bench, isNotNull);
    expect(bench?.maxWeightKg, 80);
    expect(bench?.maxRepsAtWeight, 5);
  });

  test('builds 8 weekly volume buckets ending in reference week', () {
    final buckets = WorkoutStatsCalculator.weeklyVolumeBuckets(
      [sample],
      referenceDate: DateTime.utc(2026, 12, 19),
    );
    expect(buckets.length, 8);
    expect(buckets.last.volumeKg, 800);
  });
}
