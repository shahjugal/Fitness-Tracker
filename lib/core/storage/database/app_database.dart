import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';

part 'app_database.g.dart';

class ExercisesTable extends Table {
  TextColumn get id => text()();
  TextColumn get name => text()();
  TextColumn get primaryMuscle => text()();
  TextColumn get secondaryMusclesJson => text().withDefault(const Constant('[]'))();
  TextColumn get equipment => text()();
  TextColumn get category => text()();
  TextColumn get instructions => text().withDefault(const Constant(''))();
  BoolColumn get isCustom => boolean().withDefault(const Constant(false))();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

class RoutineFoldersTable extends Table {
  TextColumn get id => text()();
  TextColumn get name => text()();
  IntColumn get sortOrder => integer().withDefault(const Constant(0))();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

class RoutinesTable extends Table {
  TextColumn get id => text()();
  TextColumn get name => text()();
  TextColumn get folderId => text().nullable()();
  TextColumn get notes => text().withDefault(const Constant(''))();
  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get updatedAt => dateTime()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

class RoutineExercisesTable extends Table {
  TextColumn get id => text()();
  TextColumn get routineId => text().references(RoutinesTable, #id, onDelete: KeyAction.cascade)();
  TextColumn get exerciseId => text()();
  TextColumn get exerciseName => text()();
  IntColumn get sortOrder => integer()();
  IntColumn get targetSets => integer().withDefault(const Constant(3))();
  IntColumn get targetMinReps => integer().withDefault(const Constant(8))();
  IntColumn get targetMaxReps => integer().withDefault(const Constant(12))();
  RealColumn get targetWeightKg => real().nullable()();
  IntColumn get restSeconds => integer().withDefault(const Constant(90))();
  TextColumn get notes => text().withDefault(const Constant(''))();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

class WorkoutsTable extends Table {
  TextColumn get id => text()();
  TextColumn get name => text()();
  TextColumn get routineId => text().nullable()();
  DateTimeColumn get startedAt => dateTime()();
  DateTimeColumn get finishedAt => dateTime().nullable()();
  BoolColumn get isActive => boolean().withDefault(const Constant(false))();
  TextColumn get notes => text().withDefault(const Constant(''))();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

class WorkoutExercisesTable extends Table {
  TextColumn get id => text()();
  TextColumn get workoutId => text().references(WorkoutsTable, #id, onDelete: KeyAction.cascade)();
  TextColumn get exerciseId => text()();
  TextColumn get exerciseName => text()();
  IntColumn get sortOrder => integer()();
  IntColumn get restSeconds => integer().withDefault(const Constant(90))();
  TextColumn get supersetId => text().nullable()();
  TextColumn get notes => text().withDefault(const Constant(''))();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

class WorkoutSetsTable extends Table {
  TextColumn get id => text()();
  TextColumn get workoutExerciseId => text().references(WorkoutExercisesTable, #id, onDelete: KeyAction.cascade)();
  IntColumn get sortOrder => integer()();
  TextColumn get setType => text().withDefault(const Constant('working'))();
  RealColumn get weightKg => real().nullable()();
  IntColumn get reps => integer().nullable()();
  IntColumn get durationSeconds => integer().nullable()();
  RealColumn get rpe => real().nullable()();
  BoolColumn get isCompleted => boolean().withDefault(const Constant(false))();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

class BodyMeasurementsTable extends Table {
  TextColumn get id => text()();
  DateTimeColumn get recordedAt => dateTime()();
  RealColumn get weightKg => real().nullable()();
  RealColumn get bodyFatPercent => real().nullable()();
  RealColumn get neckCm => real().nullable()();
  RealColumn get shouldersCm => real().nullable()();
  RealColumn get chestCm => real().nullable()();
  RealColumn get waistCm => real().nullable()();
  RealColumn get hipsCm => real().nullable()();
  RealColumn get leftArmCm => real().nullable()();
  RealColumn get rightArmCm => real().nullable()();
  RealColumn get leftThighCm => real().nullable()();
  RealColumn get rightThighCm => real().nullable()();
  RealColumn get calvesCm => real().nullable()();
  TextColumn get notes => text().withDefault(const Constant(''))();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

@DriftDatabase(
  tables: [
    ExercisesTable,
    RoutineFoldersTable,
    RoutinesTable,
    RoutineExercisesTable,
    WorkoutsTable,
    WorkoutExercisesTable,
    WorkoutSetsTable,
    BodyMeasurementsTable,
  ],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase([QueryExecutor? executor])
      : super(executor ?? _openConnection());

  @override
  int get schemaVersion => 2;

  @override
  MigrationStrategy get migration => MigrationStrategy(
        onUpgrade: (migrator, from, to) async {
          if (from < 2) {
            await migrator.addColumn(
              workoutExercisesTable,
              workoutExercisesTable.supersetId,
            );
          }
        },
      );

  static QueryExecutor _openConnection() => driftDatabase(
        name: 'fitness_tracker_db',
      );

  Future<void> clearAllData() async {
    await transaction(() async {
      await delete(workoutSetsTable).go();
      await delete(workoutExercisesTable).go();
      await delete(workoutsTable).go();
      await delete(routineExercisesTable).go();
      await delete(routinesTable).go();
      await delete(routineFoldersTable).go();
      await delete(bodyMeasurementsTable).go();
      await delete(exercisesTable).go();
    });
  }
}
