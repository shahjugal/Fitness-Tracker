import 'package:fitness_tracker/features/exercises/domain/entities/exercise_enums.dart';
import 'package:fitness_tracker/features/settings/domain/entities/user_preferences_entity.dart';
import 'package:fitness_tracker/features/workout_log/domain/entities/workout_session_entity.dart';
import 'package:fitness_tracker/features/workout_log/domain/services/gym_calculators.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('PlateCalculator computes metric plates per side accurately', () {
    final result = PlateCalculator.calculate(
      targetWeight: 100,
      unit: WeightUnit.kg,
    );
    expect(result.achievedWeight, 100);
    expect(result.remainder, 0);
    expect(result.platesPerSide, {25.0: 1, 15.0: 1});
  });

  test('PlateCalculator handles empty bar and non-loadable remainder', () {
    final empty = PlateCalculator.calculate(
      targetWeight: 20,
      unit: WeightUnit.kg,
    );
    expect(empty.platesPerSide, isEmpty);
    expect(empty.achievedWeight, 20);

    final odd = PlateCalculator.calculate(
      targetWeight: 101,
      unit: WeightUnit.kg,
    );
    expect(odd.achievedWeight, 100);
    expect(odd.remainder, 1);
  });

  test('WarmUpCalculator generates progressive ramp below working weight', () {
    final sets = WarmUpCalculator.generate(
      workingWeight: 100,
      unit: WeightUnit.kg,
    );
    expect(sets.length, 4);
    expect(sets.first.weight, 20);
    expect(sets.last.weight, 85);
    expect(sets.every((s) => s.weight < 100), isTrue);
  });

  test('OneRmCalculator computes Epley, Brzycki, and rep table', () {
    expect(OneRmCalculator.epley(weight: 100, reps: 5), closeTo(116.67, 0.01));
    expect(OneRmCalculator.brzycki(weight: 100, reps: 5), closeTo(112.51, 0.05));
    final table = OneRmCalculator.repTable(100);
    expect(table.first.reps, 1);
    expect(table.first.weight, 100);
  });

  test('PreviousSetsLookup returns latest session sets for exercise', () {
    final history = [
      WorkoutSessionEntity(
        id: const WorkoutId('w1'),
        name: 'Push',
        startedAt: DateTime.utc(2026, 12, 18),
        exercises: const [
          WorkoutExerciseEntity(
            id: WorkoutExerciseId('we1'),
            exerciseId: ExerciseId('ex_bench'),
            exerciseName: 'Bench',
            sortOrder: 0,
            sets: [
              WorkoutSetEntity(
                id: WorkoutSetId('s1'),
                sortOrder: 0,
                weightKg: 75,
                reps: 8,
                isCompleted: true,
              ),
            ],
          ),
        ],
      ),
    ];
    final prev = PreviousSetsLookup.latestSetsForExercise(
      history: history,
      exerciseId: 'ex_bench',
    );
    expect(prev.length, 1);
    expect(prev.first.weightKg, 75);
  });
}
