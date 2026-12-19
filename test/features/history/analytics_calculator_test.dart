import 'package:fitness_tracker/features/exercises/domain/entities/exercise_entity.dart';
import 'package:fitness_tracker/features/exercises/domain/entities/exercise_enums.dart';
import 'package:fitness_tracker/features/history/domain/services/analytics_calculator.dart';
import 'package:fitness_tracker/features/workout_log/domain/entities/workout_session_entity.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const bench = ExerciseEntity(
    id: ExerciseId('ex_bench'),
    name: 'Bench Press',
    primaryMuscle: MuscleGroup.chest,
    secondaryMuscles: [MuscleGroup.triceps, MuscleGroup.shoulders],
    equipment: EquipmentType.barbell,
    category: ExerciseCategory.weightedReps,
  );

  final w1 = WorkoutSessionEntity(
    id: const WorkoutId('w1'),
    name: 'Push 1',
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
            reps: 8,
            isCompleted: true,
          ),
          WorkoutSetEntity(
            id: WorkoutSetId('s3'),
            sortOrder: 2,
            weightKg: 85,
            reps: 5,
            isCompleted: true,
          ),
        ],
      ),
    ],
  );

  final w2 = WorkoutSessionEntity(
    id: const WorkoutId('w2'),
    name: 'Push 2',
    startedAt: DateTime.utc(2026, 12, 10, 10),
    finishedAt: DateTime.utc(2026, 12, 10, 11),
    exercises: const [
      WorkoutExerciseEntity(
        id: WorkoutExerciseId('we2'),
        exerciseId: ExerciseId('ex_bench'),
        exerciseName: 'Bench Press',
        sortOrder: 0,
        sets: [
          WorkoutSetEntity(
            id: WorkoutSetId('s4'),
            sortOrder: 0,
            weightKg: 75,
            reps: 8,
            isCompleted: true,
          ),
        ],
      ),
    ],
  );

  test('computeStreaks calculates consecutive week streaks and active days', () {
    final stats = AnalyticsCalculator.computeStreaks(
      [w1, w2],
      referenceDate: DateTime.utc(2026, 12, 19),
    );
    expect(stats.currentWeekStreak, 2);
    expect(stats.bestWeekStreak, 2);
    expect(stats.workoutsThisMonth, 2);
    expect(stats.activeDays.length, 2);
  });

  test('weeklyMuscleSets credits primary 1.0 and secondary 0.5 excluding warmups', () {
    final sets = AnalyticsCalculator.weeklyMuscleSets(
      history: [w1, w2],
      catalog: const [bench],
      referenceDate: DateTime.utc(2026, 12, 19),
    );
    expect(sets[MuscleGroup.chest], 2.0);
    expect(sets[MuscleGroup.triceps], 1.0);
    expect(sets[MuscleGroup.shoulders], 1.0);
  });

  test('exerciseProgression orders points chronologically oldest first', () {
    final series = AnalyticsCalculator.exerciseProgression(
      history: [w1, w2],
      exerciseId: 'ex_bench',
    );
    expect(series.length, 2);
    expect(series.first.maxWeightKg, 75);
    expect(series.last.maxWeightKg, 85);
    expect(
      series.last.estimatedOneRepMaxKg,
      greaterThan(series.first.estimatedOneRepMaxKg),
    );
  });
}
