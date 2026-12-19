import 'package:fitness_tracker/features/data_export/domain/services/workout_csv_formatter.dart';
import 'package:fitness_tracker/features/data_export/domain/services/workout_csv_parser.dart';
import 'package:fitness_tracker/features/exercises/domain/entities/exercise_enums.dart';
import 'package:fitness_tracker/features/settings/domain/entities/user_preferences_entity.dart';
import 'package:fitness_tracker/features/workout_log/domain/entities/workout_session_entity.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('round-trips Hevy 14-column CSV including superset_id, quotes, and newlines', () {
    final original = WorkoutSessionEntity(
      id: const WorkoutId('w1'),
      name: 'Upper, "A"',
      startedAt: DateTime.utc(2026, 7, 15, 9, 52),
      finishedAt: DateTime.utc(2026, 7, 15, 10, 48),
      notes: 'Note 1\nNote 2',
      exercises: const [
        WorkoutExerciseEntity(
          id: WorkoutExerciseId('we1'),
          exerciseId: ExerciseId('ex_bench'),
          exerciseName: 'Bench Press (Barbell)',
          sortOrder: 0,
          supersetId: 'ss_1',
          notes: 'Paused',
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
              reps: 6,
              rpe: 8.5,
              isCompleted: true,
            ),
          ],
        ),
        WorkoutExerciseEntity(
          id: WorkoutExerciseId('we2'),
          exerciseId: ExerciseId('ex_row'),
          exerciseName: 'Barbell Row',
          sortOrder: 1,
          supersetId: 'ss_1',
          sets: [
            WorkoutSetEntity(
              id: WorkoutSetId('s3'),
              sortOrder: 0,
              setType: WorkoutSetType.drop,
              weightKg: 60,
              reps: 10,
              isCompleted: true,
            ),
          ],
        ),
      ],
    );

    final csv = WorkoutCsvFormatter.formatWorkouts(
      [original],
      weightUnit: WeightUnit.kg,
    );
    final imported = WorkoutCsvParser.parseWorkouts(csv);
    expect(imported.skippedRows, 0);
    expect(imported.workouts.length, 1);

    final parsed = imported.workouts.first;
    expect(parsed.name, 'Upper, "A"');
    expect(parsed.notes, 'Note 1\nNote 2');
    expect(parsed.exercises.length, 2);
    expect(parsed.exercises[0].supersetId, 'ss_1');
    expect(parsed.exercises[0].sets[0].setType, WorkoutSetType.warmup);
    expect(parsed.exercises[0].sets[1].rpe, 8.5);
    expect(parsed.exercises[1].supersetId, 'ss_1');
    expect(parsed.exercises[1].sets[0].setType, WorkoutSetType.drop);
  });

  test('converts imperial weight_lbs back to kg on import', () {
    const csv = 'title,start_time,end_time,description,exercise_title,'
        'superset_id,exercise_notes,set_index,set_type,weight_lbs,reps,'
        'distance_miles,duration_seconds,rpe\n'
        'Push,"15 Jul 2026, 09:52","15 Jul 2026, 10:30",,Bench,,,0,normal,220.46,5,,,\n';
    final parsed = WorkoutCsvParser.parseWorkouts(csv);
    expect(parsed.workouts.single.exercises.single.sets.single.weightKg, closeTo(100, 0.05));
  });

  test('throws FormatException when required columns are missing', () {
    expect(
      () => WorkoutCsvParser.parseWorkouts('foo,bar\n1,2\n'),
      throwsFormatException,
    );
  });
}
