import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:fitness_tracker/core/auth/domain/auth_ids.dart';
import 'package:fitness_tracker/core/auth/domain/cloud_sync_repository.dart';
import 'package:fitness_tracker/core/error/failures.dart';
import 'package:fitness_tracker/core/logging/app_logger.dart';
import 'package:fitness_tracker/core/storage/preferences_service.dart';
import 'package:fitness_tracker/core/utils/result.dart';
import 'package:fitness_tracker/core/utils/typedefs.dart';
import 'package:fitness_tracker/features/body_measurements/domain/repositories/body_measurements_repository.dart';
import 'package:fitness_tracker/features/routines/domain/repositories/routines_repository.dart';
import 'package:fitness_tracker/features/workout_log/domain/repositories/workout_log_repository.dart';
import 'package:injectable/injectable.dart';

/// Cloud Firestore sync adapter (`dev` / `staging` / `prod`).
/// Pushes local Drift workouts, routines, and body measurements under
/// `users/{uid}/{collection}/{id}`. Swap to `RestCloudSyncRepository` via DI
/// when migrating to a custom REST server.
@LazySingleton(as: CloudSyncRepository, env: ['dev', 'staging', 'prod'])
class FirestoreCloudSyncRepository implements CloudSyncRepository {
  FirestoreCloudSyncRepository(
    this._workouts,
    this._routines,
    this._measurements,
    this._prefs,
    this._logger,
  );

  static const String _lastSyncPrefix = 'sync.last_at.';

  final WorkoutLogRepository _workouts;
  final RoutinesRepository _routines;
  final BodyMeasurementsRepository _measurements;
  final PreferencesService _prefs;
  final AppLogger _logger;

  @override
  ResultFuture<SyncSummary> syncNow(UserId userId) async {
    if (userId.value == 'guest_local') {
      return const Result.failure(
        ValidationFailure(
          message: 'Sign in with a cloud account to sync your data.',
        ),
      );
    }
    if (Firebase.apps.isEmpty) {
      return const Result.failure(
        ValidationFailure(
          message:
              'Firestore is not configured yet. Run "flutterfire configure" '
              'to enable cloud sync.',
        ),
      );
    }
    try {
      final db = FirebaseFirestore.instance;
      final userDoc = db.collection('users').doc(userId.value);
      final batch = db.batch();
      var pushed = 0;

      final historyRes = await _workouts.getHistory();
      if (historyRes case Success(:final value)) {
        for (final w in value) {
          batch.set(
            userDoc.collection('workouts').doc(w.id.value),
            {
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
            SetOptions(merge: true),
          );
          pushed++;
        }
      }

      final routinesRes = await _routines.getRoutines();
      if (routinesRes case Success(:final value)) {
        for (final r in value) {
          batch.set(
            userDoc.collection('routines').doc(r.id.value),
            {
              'name': r.name,
              'folder_id': r.folderId?.value,
              'notes': r.notes,
              'updated_at': r.updatedAt.toUtc().toIso8601String(),
            },
            SetOptions(merge: true),
          );
          pushed++;
        }
      }

      final bmRes = await _measurements.getMeasurements();
      if (bmRes case Success(:final value)) {
        for (final m in value) {
          batch.set(
            userDoc.collection('measurements').doc(m.id.value),
            {
              'recorded_at': m.recordedAt.toUtc().toIso8601String(),
              'weight_kg': m.weightKg,
              'body_fat_percent': m.bodyFatPercent,
              'waist_cm': m.waistCm,
              'chest_cm': m.chestCm,
              'right_arm_cm': m.rightArmCm,
              'right_thigh_cm': m.rightThighCm,
              'notes': m.notes,
            },
            SetOptions(merge: true),
          );
          pushed++;
        }
      }

      final now = DateTime.now().toUtc();
      batch.set(
        userDoc,
        {'last_synced_at': now.toIso8601String()},
        SetOptions(merge: true),
      );
      await batch.commit();
      await _prefs.setString(
        '$_lastSyncPrefix${userId.value}',
        now.toIso8601String(),
      );
      return Result.success(
        SyncSummary(syncedAt: now, pushedCount: pushed, pulledCount: 0),
      );
    } on Object catch (e, st) {
      _logger.error('Firestore sync failed', e, st);
      return Result.failure(
        ServerFailure(message: 'Sync failed: $e'),
      );
    }
  }

  @override
  ResultFuture<DateTime?> getLastSyncedAt(UserId userId) async {
    final raw = await _prefs.getString('$_lastSyncPrefix${userId.value}');
    return Result.success(raw == null ? null : DateTime.tryParse(raw));
  }
}
