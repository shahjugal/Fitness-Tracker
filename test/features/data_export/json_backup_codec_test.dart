import 'package:fitness_tracker/features/body_measurements/domain/entities/body_measurement_entity.dart';
import 'package:fitness_tracker/features/data_export/domain/services/json_backup_codec.dart';
import 'package:fitness_tracker/features/exercises/domain/entities/exercise_entity.dart';
import 'package:fitness_tracker/features/exercises/domain/entities/exercise_enums.dart';
import 'package:fitness_tracker/features/routines/domain/entities/routine_entity.dart';
import 'package:fitness_tracker/features/workout_log/domain/entities/workout_session_entity.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('round-trips full JSON backup preserving all entities and supersetId', () {
    final original = FullBackupData(
      customExercises: const [
        ExerciseEntity(
          id: ExerciseId('ex_custom_1'),
          name: 'Belt Squat',
          primaryMuscle: MuscleGroup.quadriceps,
          secondaryMuscles: [MuscleGroup.glutes],
          equipment: EquipmentType.machine,
          category: ExerciseCategory.weightedReps,
          isCustom: true,
        ),
      ],
      folders: const [
        RoutineFolderEntity(
          id: RoutineFolderId('f1'),
          name: 'Strength',
        ),
      ],
      routines: [
        RoutineEntity(
          id: const RoutineId('r1'),
          name: 'Lower A',
          folderId: const RoutineFolderId('f1'),
          createdAt: DateTime.utc(2026, 12),
          updatedAt: DateTime.utc(2026, 12, 2),
        ),
      ],
      workouts: [
        WorkoutSessionEntity(
          id: const WorkoutId('w1'),
          name: 'Lower A',
          routineId: const RoutineId('r1'),
          startedAt: DateTime.utc(2026, 12, 18, 9),
          finishedAt: DateTime.utc(2026, 12, 18, 10),
          exercises: const [
            WorkoutExerciseEntity(
              id: WorkoutExerciseId('we1'),
              exerciseId: ExerciseId('ex_custom_1'),
              exerciseName: 'Belt Squat',
              sortOrder: 0,
              supersetId: 'ss_a',
              sets: [
                WorkoutSetEntity(
                  id: WorkoutSetId('s1'),
                  sortOrder: 0,
                  weightKg: 100,
                  reps: 8,
                  isCompleted: true,
                ),
              ],
            ),
          ],
        ),
      ],
      measurements: [
        BodyMeasurementEntity(
          id: const MeasurementId('bm1'),
          recordedAt: DateTime.utc(2026, 12, 18, 8),
          weightKg: 76.2,
          neckCm: 38.5,
          calvesCm: 37.2,
        ),
      ],
    );

    final encoded = JsonBackupCodec.encode(original);
    final decoded = JsonBackupCodec.decode(encoded);

    expect(decoded.customExercises.single.name, 'Belt Squat');
    expect(decoded.folders.single.name, 'Strength');
    expect(decoded.routines.single.folderId?.value, 'f1');
    expect(decoded.workouts.single.exercises.single.supersetId, 'ss_a');
    expect(decoded.measurements.single.neckCm, 38.5);
    expect(decoded.measurements.single.calvesCm, 37.2);
  });
}
