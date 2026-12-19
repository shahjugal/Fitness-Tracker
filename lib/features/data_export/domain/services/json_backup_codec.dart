import 'dart:convert';

import 'package:fitness_tracker/features/body_measurements/domain/entities/body_measurement_entity.dart';
import 'package:fitness_tracker/features/exercises/domain/entities/exercise_entity.dart';
import 'package:fitness_tracker/features/exercises/domain/entities/exercise_enums.dart';
import 'package:fitness_tracker/features/routines/domain/entities/routine_entity.dart';
import 'package:fitness_tracker/features/workout_log/domain/entities/workout_session_entity.dart';

final class FullBackupData {
  const FullBackupData({
    required this.customExercises,
    required this.folders,
    required this.routines,
    required this.workouts,
    required this.measurements,
  });

  final List<ExerciseEntity> customExercises;
  final List<RoutineFolderEntity> folders;
  final List<RoutineEntity> routines;
  final List<WorkoutSessionEntity> workouts;
  final List<BodyMeasurementEntity> measurements;
}

/// Pure-Dart versioned JSON backup encoder/decoder for full offline portability.
abstract final class JsonBackupCodec {
  static const int currentSchemaVersion = 1;

  static String encode(FullBackupData data) {
    final map = <String, Object?>{
      'schema_version': currentSchemaVersion,
      'exported_at': DateTime.now().toUtc().toIso8601String(),
      'custom_exercises': [
        for (final e in data.customExercises)
          {
            'id': e.id.value,
            'name': e.name,
            'primary_muscle': e.primaryMuscle.name,
            'secondary_muscles': [for (final m in e.secondaryMuscles) m.name],
            'equipment': e.equipment.name,
            'category': e.category.name,
            'instructions': e.instructions,
            'is_custom': e.isCustom,
          },
      ],
      'folders': [
        for (final f in data.folders)
          {'id': f.id.value, 'name': f.name, 'sort_order': f.sortOrder},
      ],
      'routines': [
        for (final r in data.routines)
          {
            'id': r.id.value,
            'name': r.name,
            'folder_id': r.folderId?.value,
            'notes': r.notes,
            'created_at': r.createdAt.toUtc().toIso8601String(),
            'updated_at': r.updatedAt.toUtc().toIso8601String(),
            'exercises': [
              for (final ex in r.exercises)
                {
                  'id': ex.id.value,
                  'exercise_id': ex.exerciseId.value,
                  'exercise_name': ex.exerciseName,
                  'sort_order': ex.sortOrder,
                  'target_sets': ex.targetSets,
                  'target_min_reps': ex.targetMinReps,
                  'target_max_reps': ex.targetMaxReps,
                  'target_weight_kg': ex.targetWeightKg,
                  'rest_seconds': ex.restSeconds,
                  'notes': ex.notes,
                },
            ],
          },
      ],
      'workouts': [
        for (final w in data.workouts)
          {
            'id': w.id.value,
            'name': w.name,
            'routine_id': w.routineId?.value,
            'started_at': w.startedAt.toUtc().toIso8601String(),
            'finished_at': w.finishedAt?.toUtc().toIso8601String(),
            'notes': w.notes,
            'exercises': [
              for (final ex in w.exercises)
                {
                  'id': ex.id.value,
                  'exercise_id': ex.exerciseId.value,
                  'exercise_name': ex.exerciseName,
                  'sort_order': ex.sortOrder,
                  'rest_seconds': ex.restSeconds,
                  'superset_id': ex.supersetId,
                  'notes': ex.notes,
                  'sets': [
                    for (final s in ex.sets)
                      {
                        'id': s.id.value,
                        'sort_order': s.sortOrder,
                        'set_type': s.setType.name,
                        'weight_kg': s.weightKg,
                        'reps': s.reps,
                        'duration_seconds': s.durationSeconds,
                        'rpe': s.rpe,
                        'is_completed': s.isCompleted,
                      },
                  ],
                },
            ],
          },
      ],
      'measurements': [
        for (final m in data.measurements)
          {
            'id': m.id.value,
            'recorded_at': m.recordedAt.toUtc().toIso8601String(),
            'weight_kg': m.weightKg,
            'body_fat_percent': m.bodyFatPercent,
            'neck_cm': m.neckCm,
            'shoulders_cm': m.shouldersCm,
            'chest_cm': m.chestCm,
            'waist_cm': m.waistCm,
            'hips_cm': m.hipsCm,
            'left_arm_cm': m.leftArmCm,
            'right_arm_cm': m.rightArmCm,
            'left_thigh_cm': m.leftThighCm,
            'right_thigh_cm': m.rightThighCm,
            'calves_cm': m.calvesCm,
            'notes': m.notes,
          },
      ],
    };
    return const JsonEncoder.withIndent('  ').convert(map);
  }

  static FullBackupData decode(String rawJson) {
    final decoded = jsonDecode(rawJson);
    if (decoded is! Map<String, Object?>) {
      throw const FormatException('Backup JSON must be an object.');
    }
    double? asDouble(Object? v) => v is num ? v.toDouble() : null;
    int? asInt(Object? v) => v is int ? v : (v is num ? v.toInt() : null);
    String asStr(Object? v, [String fallback = '']) =>
        v is String ? v : fallback;
    List<Map<String, Object?>> asMaps(Object? v) => v is List
        ? v.whereType<Map<String, Object?>>().toList()
        : const [];

    final exercises = [
      for (final m in asMaps(decoded['custom_exercises']))
        ExerciseEntity(
          id: ExerciseId(asStr(m['id'])),
          name: asStr(m['name']),
          primaryMuscle: MuscleGroup.fromKey(asStr(m['primary_muscle'])),
          secondaryMuscles: switch (m['secondary_muscles']) {
            final List<Object?> list =>
              list.whereType<String>().map(MuscleGroup.fromKey).toList(),
            _ => const [],
          },
          equipment: EquipmentType.fromKey(asStr(m['equipment'])),
          category: ExerciseCategory.fromKey(asStr(m['category'])),
          instructions: asStr(m['instructions']),
          isCustom: m['is_custom'] == true,
        ),
    ];

    final folders = [
      for (final m in asMaps(decoded['folders']))
        RoutineFolderEntity(
          id: RoutineFolderId(asStr(m['id'])),
          name: asStr(m['name']),
          sortOrder: asInt(m['sort_order']) ?? 0,
        ),
    ];

    final routines = [
      for (final m in asMaps(decoded['routines']))
        RoutineEntity(
          id: RoutineId(asStr(m['id'])),
          name: asStr(m['name']),
          folderId: switch (m['folder_id']) {
            final String id => RoutineFolderId(id),
            _ => null,
          },
          notes: asStr(m['notes']),
          createdAt: DateTime.tryParse(asStr(m['created_at'])) ??
              DateTime.now().toUtc(),
          updatedAt: DateTime.tryParse(asStr(m['updated_at'])) ??
              DateTime.now().toUtc(),
          exercises: [
            for (final ex in asMaps(m['exercises']))
              RoutineExerciseEntity(
                id: RoutineExerciseId(asStr(ex['id'])),
                exerciseId: ExerciseId(asStr(ex['exercise_id'])),
                exerciseName: asStr(ex['exercise_name']),
                sortOrder: asInt(ex['sort_order']) ?? 0,
                targetSets: asInt(ex['target_sets']) ?? 3,
                targetMinReps: asInt(ex['target_min_reps']) ?? 8,
                targetMaxReps: asInt(ex['target_max_reps']) ?? 12,
                targetWeightKg: asDouble(ex['target_weight_kg']),
                restSeconds: asInt(ex['rest_seconds']) ?? 90,
                notes: asStr(ex['notes']),
              ),
          ],
        ),
    ];

    final workouts = [
      for (final m in asMaps(decoded['workouts']))
        WorkoutSessionEntity(
          id: WorkoutId(asStr(m['id'])),
          name: asStr(m['name']),
          routineId: switch (m['routine_id']) {
            final String id => RoutineId(id),
            _ => null,
          },
          startedAt: DateTime.tryParse(asStr(m['started_at'])) ??
              DateTime.now().toUtc(),
          finishedAt: DateTime.tryParse(asStr(m['finished_at'])),
          notes: asStr(m['notes']),
          exercises: [
            for (final ex in asMaps(m['exercises']))
              WorkoutExerciseEntity(
                id: WorkoutExerciseId(asStr(ex['id'])),
                exerciseId: ExerciseId(asStr(ex['exercise_id'])),
                exerciseName: asStr(ex['exercise_name']),
                sortOrder: asInt(ex['sort_order']) ?? 0,
                restSeconds: asInt(ex['rest_seconds']) ?? 90,
                supersetId: ex['superset_id'] as String?,
                notes: asStr(ex['notes']),
                sets: [
                  for (final s in asMaps(ex['sets']))
                    WorkoutSetEntity(
                      id: WorkoutSetId(asStr(s['id'])),
                      sortOrder: asInt(s['sort_order']) ?? 0,
                      setType: WorkoutSetType.fromKey(asStr(s['set_type'])),
                      weightKg: asDouble(s['weight_kg']),
                      reps: asInt(s['reps']),
                      durationSeconds: asInt(s['duration_seconds']),
                      rpe: asDouble(s['rpe']),
                      isCompleted: s['is_completed'] == true,
                    ),
                ],
              ),
          ],
        ),
    ];

    final measurements = [
      for (final m in asMaps(decoded['measurements']))
        BodyMeasurementEntity(
          id: MeasurementId(asStr(m['id'])),
          recordedAt: DateTime.tryParse(asStr(m['recorded_at'])) ??
              DateTime.now().toUtc(),
          weightKg: asDouble(m['weight_kg']),
          bodyFatPercent: asDouble(m['body_fat_percent']),
          neckCm: asDouble(m['neck_cm']),
          shouldersCm: asDouble(m['shoulders_cm']),
          chestCm: asDouble(m['chest_cm']),
          waistCm: asDouble(m['waist_cm']),
          hipsCm: asDouble(m['hips_cm']),
          leftArmCm: asDouble(m['left_arm_cm']),
          rightArmCm: asDouble(m['right_arm_cm']),
          leftThighCm: asDouble(m['left_thigh_cm']),
          rightThighCm: asDouble(m['right_thigh_cm']),
          calvesCm: asDouble(m['calves_cm']),
          notes: asStr(m['notes']),
        ),
    ];

    return FullBackupData(
      customExercises: exercises,
      folders: folders,
      routines: routines,
      workouts: workouts,
      measurements: measurements,
    );
  }
}
