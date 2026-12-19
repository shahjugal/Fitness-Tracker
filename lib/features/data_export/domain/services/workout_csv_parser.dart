import 'package:fitness_tracker/features/exercises/domain/entities/exercise_enums.dart';
import 'package:fitness_tracker/features/settings/domain/entities/user_preferences_entity.dart';
import 'package:fitness_tracker/features/workout_log/domain/entities/workout_session_entity.dart';
import 'package:intl/intl.dart';

final class CsvImportResult {
  const CsvImportResult({
    required this.workouts,
    required this.skippedRows,
  });

  final List<WorkoutSessionEntity> workouts;
  final int skippedRows;
}

/// Pure-Dart RFC-4180 parser for Hevy-compatible 14-column workout CSVs.
/// Supports metric (`weight_kg`) and imperial (`weight_lbs`) headers, quoted
/// multiline fields, `superset_id`, `set_type`, `duration_seconds`, and `rpe`.
abstract final class WorkoutCsvParser {
  static final DateFormat _hevyTimestamp = DateFormat('d MMM yyyy, HH:mm');

  static CsvImportResult parseWorkouts(
    String csvContent, {
    String idPrefix = 'csv_import',
  }) {
    final rows = parseRows(csvContent);
    if (rows.length < 2) {
      return const CsvImportResult(workouts: [], skippedRows: 0);
    }

    final headers = rows.first.map((h) => h.trim().toLowerCase()).toList();
    int col(String name) => headers.indexOf(name);

    final titleIdx = col('title');
    final startIdx = col('start_time');
    final endIdx = col('end_time');
    final descIdx = col('description');
    final exTitleIdx = col('exercise_title');
    final supersetIdx = col('superset_id');
    final exNotesIdx = col('exercise_notes');
    final setIdx = col('set_index');
    final setTypeIdx = col('set_type');
    final weightKgIdx = col('weight_kg');
    final weightLbsIdx = col('weight_lbs');
    final repsIdx = col('reps');
    final durationIdx = col('duration_seconds');
    final rpeIdx = col('rpe');

    if (titleIdx < 0 || exTitleIdx < 0) {
      throw const FormatException(
        'CSV must include "title" and "exercise_title" header columns.',
      );
    }

    final useLbs = weightKgIdx < 0 && weightLbsIdx >= 0;
    final weightCol = weightKgIdx >= 0 ? weightKgIdx : weightLbsIdx;

    String cell(List<String> row, int index) =>
        (index >= 0 && index < row.length) ? row[index].trim() : '';

    final workoutsMap = <String, _MutableWorkout>{};
    var skipped = 0;

    for (var r = 1; r < rows.length; r++) {
      final row = rows[r];
      if (row.every((c) => c.trim().isEmpty)) continue;

      final title = cell(row, titleIdx);
      final exTitle = cell(row, exTitleIdx);
      if (title.isEmpty || exTitle.isEmpty) {
        skipped++;
        continue;
      }

      final startRaw = cell(row, startIdx);
      final endRaw = cell(row, endIdx);
      final startedAt = _parseTimestamp(startRaw) ?? DateTime.now().toUtc();
      final finishedAt = _parseTimestamp(endRaw) ?? startedAt;
      final workoutKey = '$title|$startRaw';

      final workout = workoutsMap.putIfAbsent(
        workoutKey,
        () => _MutableWorkout(
          id: WorkoutId('${idPrefix}_${workoutsMap.length}_${startedAt.millisecondsSinceEpoch}'),
          name: title,
          startedAt: startedAt,
          finishedAt: finishedAt,
          notes: cell(row, descIdx),
        ),
      );

      final supersetRaw = cell(row, supersetIdx);
      final supersetId = supersetRaw.isEmpty ? null : supersetRaw;
      final exNotes = cell(row, exNotesIdx);

      final exKey = '$exTitle|${supersetId ?? ''}|$exNotes';
      final exercise = workout.exercises.lastOrNull?.key == exKey
          ? workout.exercises.last
          : workout.addExercise(
              key: exKey,
              name: exTitle,
              supersetId: supersetId,
              notes: exNotes,
            );

      final weightRaw = double.tryParse(cell(row, weightCol));
      final weightKg = weightRaw == null
          ? null
          : (useLbs ? WeightUnit.lb.toKg(weightRaw) : weightRaw);
      final reps = int.tryParse(cell(row, repsIdx));
      final duration = int.tryParse(cell(row, durationIdx));
      final rpe = double.tryParse(cell(row, rpeIdx));
      final sortOrder = int.tryParse(cell(row, setIdx)) ?? exercise.sets.length;

      exercise.sets.add(
        WorkoutSetEntity(
          id: WorkoutSetId(
            '${exercise.id.value}_s_${exercise.sets.length}',
          ),
          sortOrder: sortOrder,
          setType: _parseSetType(cell(row, setTypeIdx)),
          weightKg: weightKg,
          reps: reps,
          durationSeconds: duration,
          rpe: rpe,
          isCompleted: true,
        ),
      );
    }

    return CsvImportResult(
      workouts: [for (final w in workoutsMap.values) w.toEntity()],
      skippedRows: skipped,
    );
  }

  static WorkoutSetType _parseSetType(String raw) => switch (raw.toLowerCase()) {
        'warmup' => WorkoutSetType.warmup,
        'dropset' || 'drop' => WorkoutSetType.drop,
        'failure' => WorkoutSetType.failure,
        _ => WorkoutSetType.working,
      };

  static DateTime? _parseTimestamp(String raw) {
    if (raw.isEmpty) return null;
    try {
      return _hevyTimestamp.parse(raw).toUtc();
    } on Object {
      return DateTime.tryParse(raw)?.toUtc();
    }
  }

  /// RFC-4180 CSV tokenizer handling quoted fields, escaped quotes (`""`),
  /// and embedded newlines.
  static List<List<String>> parseRows(String input) {
    final rows = <List<String>>[];
    var row = <String>[];
    final field = StringBuffer();
    var inQuotes = false;

    for (var i = 0; i < input.length; i++) {
      final ch = input[i];
      if (inQuotes) {
        if (ch == '"') {
          if (i + 1 < input.length && input[i + 1] == '"') {
            field.write('"');
            i++;
          } else {
            inQuotes = false;
          }
        } else {
          field.write(ch);
        }
      } else {
        if (ch == '"') {
          inQuotes = true;
        } else if (ch == ',') {
          row.add(field.toString());
          field.clear();
        } else if (ch == '\r') {
          continue;
        } else if (ch == '\n') {
          row.add(field.toString());
          field.clear();
          rows.add(row);
          row = <String>[];
        } else {
          field.write(ch);
        }
      }
    }

    if (field.isNotEmpty || row.isNotEmpty) {
      row.add(field.toString());
      rows.add(row);
    }
    return rows;
  }
}

class _MutableWorkout {
  _MutableWorkout({
    required this.id,
    required this.name,
    required this.startedAt,
    required this.finishedAt,
    required this.notes,
  });

  final WorkoutId id;
  final String name;
  final DateTime startedAt;
  final DateTime finishedAt;
  final String notes;
  final List<_MutableExercise> exercises = [];

  _MutableExercise addExercise({
    required String key,
    required String name,
    required String? supersetId,
    required String notes,
  }) {
    final slug = name
        .toLowerCase()
        .replaceAll(RegExp('[^a-z0-9]+'), '_')
        .replaceAll(RegExp(r'^_+|_+$'), '');
    final ex = _MutableExercise(
      key: key,
      id: WorkoutExerciseId('${id.value}_e_${exercises.length}'),
      exerciseId: ExerciseId('ex_imp_$slug'),
      name: name,
      sortOrder: exercises.length,
      supersetId: supersetId,
      notes: notes,
    );
    exercises.add(ex);
    return ex;
  }

  WorkoutSessionEntity toEntity() => WorkoutSessionEntity(
        id: id,
        name: name,
        startedAt: startedAt,
        finishedAt: finishedAt,
        notes: notes,
        exercises: [
          for (final e in exercises)
            WorkoutExerciseEntity(
              id: e.id,
              exerciseId: e.exerciseId,
              exerciseName: e.name,
              sortOrder: e.sortOrder,
              supersetId: e.supersetId,
              notes: e.notes,
              sets: e.sets,
            ),
        ],
      );
}

class _MutableExercise {
  _MutableExercise({
    required this.key,
    required this.id,
    required this.exerciseId,
    required this.name,
    required this.sortOrder,
    required this.supersetId,
    required this.notes,
  });

  final String key;
  final WorkoutExerciseId id;
  final ExerciseId exerciseId;
  final String name;
  final int sortOrder;
  final String? supersetId;
  final String notes;
  final List<WorkoutSetEntity> sets = [];
}
