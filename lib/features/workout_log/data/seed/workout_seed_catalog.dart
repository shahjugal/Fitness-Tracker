import 'package:fitness_tracker/features/exercises/domain/entities/exercise_enums.dart';
import 'package:fitness_tracker/features/routines/domain/entities/routine_entity.dart';
import 'package:fitness_tracker/features/workout_log/domain/entities/workout_session_entity.dart';

abstract final class WorkoutSeedCatalog {
  static List<WorkoutSessionEntity> history() {
    final now = DateTime.now().toUtc();
    final today = DateTime.utc(now.year, now.month, now.day, 18);
    return [
      WorkoutSessionEntity(
        id: const WorkoutId('wk_seed_1'),
        name: 'Push Day',
        routineId: const RoutineId('routine_push'),
        startedAt: today.subtract(const Duration(days: 2, minutes: 58)),
        finishedAt: today.subtract(const Duration(days: 2)),
        notes: 'Solid bench session; felt strong on top set.',
        exercises: const [
          WorkoutExerciseEntity(
            id: WorkoutExerciseId('wke_1_1'),
            exerciseId: ExerciseId('ex_bench_press_barbell'),
            exerciseName: 'Bench Press (Barbell)',
            sortOrder: 0,
            restSeconds: 120,
            sets: [
              WorkoutSetEntity(
                id: WorkoutSetId('wks_1_1_1'),
                sortOrder: 0,
                setType: WorkoutSetType.warmup,
                weightKg: 40,
                reps: 10,
                isCompleted: true,
              ),
              WorkoutSetEntity(
                id: WorkoutSetId('wks_1_1_2'),
                sortOrder: 1,
                weightKg: 70,
                reps: 8,
                rpe: 7.5,
                isCompleted: true,
              ),
              WorkoutSetEntity(
                id: WorkoutSetId('wks_1_1_3'),
                sortOrder: 2,
                weightKg: 72.5,
                reps: 8,
                rpe: 8.5,
                isCompleted: true,
              ),
              WorkoutSetEntity(
                id: WorkoutSetId('wks_1_1_4'),
                sortOrder: 3,
                weightKg: 75,
                reps: 6,
                rpe: 9,
                isCompleted: true,
              ),
            ],
          ),
          WorkoutExerciseEntity(
            id: WorkoutExerciseId('wke_1_2'),
            exerciseId: ExerciseId('ex_lateral_raise'),
            exerciseName: 'Lateral Raise (Dumbbell)',
            sortOrder: 1,
            restSeconds: 60,
            sets: [
              WorkoutSetEntity(
                id: WorkoutSetId('wks_1_2_1'),
                sortOrder: 0,
                weightKg: 10,
                reps: 14,
                isCompleted: true,
              ),
              WorkoutSetEntity(
                id: WorkoutSetId('wks_1_2_2'),
                sortOrder: 1,
                weightKg: 10,
                reps: 13,
                isCompleted: true,
              ),
              WorkoutSetEntity(
                id: WorkoutSetId('wks_1_2_3'),
                sortOrder: 2,
                weightKg: 10,
                reps: 12,
                isCompleted: true,
              ),
            ],
          ),
        ],
      ),
      WorkoutSessionEntity(
        id: const WorkoutId('wk_seed_2'),
        name: 'Leg Day',
        routineId: const RoutineId('routine_legs'),
        startedAt: today.subtract(const Duration(days: 5, minutes: 64)),
        finishedAt: today.subtract(const Duration(days: 5)),
        notes: 'Controlled squat tempo.',
        exercises: const [
          WorkoutExerciseEntity(
            id: WorkoutExerciseId('wke_2_1'),
            exerciseId: ExerciseId('ex_back_squat'),
            exerciseName: 'Squat (Barbell)',
            sortOrder: 0,
            restSeconds: 150,
            sets: [
              WorkoutSetEntity(
                id: WorkoutSetId('wks_2_1_1'),
                sortOrder: 0,
                setType: WorkoutSetType.warmup,
                weightKg: 60,
                reps: 8,
                isCompleted: true,
              ),
              WorkoutSetEntity(
                id: WorkoutSetId('wks_2_1_2'),
                sortOrder: 1,
                weightKg: 90,
                reps: 8,
                rpe: 8,
                isCompleted: true,
              ),
              WorkoutSetEntity(
                id: WorkoutSetId('wks_2_1_3'),
                sortOrder: 2,
                weightKg: 95,
                reps: 6,
                rpe: 8.5,
                isCompleted: true,
              ),
            ],
          ),
          WorkoutExerciseEntity(
            id: WorkoutExerciseId('wke_2_2'),
            exerciseId: ExerciseId('ex_rdl'),
            exerciseName: 'Romanian Deadlift (Barbell)',
            sortOrder: 1,
            restSeconds: 120,
            sets: [
              WorkoutSetEntity(
                id: WorkoutSetId('wks_2_2_1'),
                sortOrder: 0,
                weightKg: 75,
                reps: 10,
                isCompleted: true,
              ),
              WorkoutSetEntity(
                id: WorkoutSetId('wks_2_2_2'),
                sortOrder: 1,
                weightKg: 75,
                reps: 9,
                isCompleted: true,
              ),
            ],
          ),
        ],
      ),
      WorkoutSessionEntity(
        id: const WorkoutId('wk_seed_3'),
        name: 'Pull Day',
        routineId: const RoutineId('routine_pull'),
        startedAt: today.subtract(const Duration(days: 9, minutes: 52)),
        finishedAt: today.subtract(const Duration(days: 9)),
        exercises: const [
          WorkoutExerciseEntity(
            id: WorkoutExerciseId('wke_3_1'),
            exerciseId: ExerciseId('ex_lat_pulldown'),
            exerciseName: 'Lat Pulldown (Cable)',
            sortOrder: 0,
            sets: [
              WorkoutSetEntity(
                id: WorkoutSetId('wks_3_1_1'),
                sortOrder: 0,
                weightKg: 55,
                reps: 10,
                isCompleted: true,
              ),
              WorkoutSetEntity(
                id: WorkoutSetId('wks_3_1_2'),
                sortOrder: 1,
                weightKg: 60,
                reps: 8,
                isCompleted: true,
              ),
            ],
          ),
          WorkoutExerciseEntity(
            id: WorkoutExerciseId('wke_3_2'),
            exerciseId: ExerciseId('ex_barbell_row'),
            exerciseName: 'Bent Over Row (Barbell)',
            sortOrder: 1,
            sets: [
              WorkoutSetEntity(
                id: WorkoutSetId('wks_3_2_1'),
                sortOrder: 0,
                weightKg: 60,
                reps: 10,
                isCompleted: true,
              ),
              WorkoutSetEntity(
                id: WorkoutSetId('wks_3_2_2'),
                sortOrder: 1,
                weightKg: 62.5,
                reps: 8,
                isCompleted: true,
              ),
            ],
          ),
        ],
      ),
      WorkoutSessionEntity(
        id: const WorkoutId('wk_seed_4'),
        name: 'Push Day',
        routineId: const RoutineId('routine_push'),
        startedAt: today.subtract(const Duration(days: 14, minutes: 55)),
        finishedAt: today.subtract(const Duration(days: 14)),
        exercises: const [
          WorkoutExerciseEntity(
            id: WorkoutExerciseId('wke_4_1'),
            exerciseId: ExerciseId('ex_bench_press_barbell'),
            exerciseName: 'Bench Press (Barbell)',
            sortOrder: 0,
            sets: [
              WorkoutSetEntity(
                id: WorkoutSetId('wks_4_1_1'),
                sortOrder: 0,
                weightKg: 67.5,
                reps: 8,
                isCompleted: true,
              ),
              WorkoutSetEntity(
                id: WorkoutSetId('wks_4_1_2'),
                sortOrder: 1,
                weightKg: 70,
                reps: 7,
                isCompleted: true,
              ),
            ],
          ),
        ],
      ),
    ];
  }
}
