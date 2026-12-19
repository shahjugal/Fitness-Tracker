import 'package:drift/drift.dart';
import 'package:fitness_tracker/core/error/failures.dart';
import 'package:fitness_tracker/core/logging/app_logger.dart';
import 'package:fitness_tracker/core/storage/database/app_database.dart';
import 'package:fitness_tracker/core/utils/result.dart';
import 'package:fitness_tracker/core/utils/typedefs.dart';
import 'package:fitness_tracker/features/body_measurements/data/seed/body_measurement_seed_catalog.dart';
import 'package:fitness_tracker/features/body_measurements/domain/entities/body_measurement_entity.dart';
import 'package:fitness_tracker/features/body_measurements/domain/repositories/body_measurements_repository.dart';
import 'package:injectable/injectable.dart';

/// Cache strategy: Drift-first reactive source of truth (offline-first).
@LazySingleton(as: BodyMeasurementsRepository, env: ['dev', 'staging', 'prod'])
class BodyMeasurementsRepositoryImpl implements BodyMeasurementsRepository {
  BodyMeasurementsRepositoryImpl(this._db, this._logger);

  final AppDatabase _db;
  final AppLogger _logger;
  bool _seeded = false;

  Future<void> _ensureSeeded() async {
    if (_seeded) return;
    final count = await _db.bodyMeasurementsTable.count().getSingle();
    if (count == 0) {
      await _db.batch((batch) {
        batch.insertAllOnConflictUpdate(
          _db.bodyMeasurementsTable,
          BodyMeasurementSeedCatalog.defaults().map(_toCompanion).toList(),
        );
      });
    }
    _seeded = true;
  }

  BodyMeasurementEntity _toEntity(BodyMeasurementsTableData row) =>
      BodyMeasurementEntity(
        id: MeasurementId(row.id),
        recordedAt: row.recordedAt,
        weightKg: row.weightKg,
        bodyFatPercent: row.bodyFatPercent,
        neckCm: row.neckCm,
        shouldersCm: row.shouldersCm,
        chestCm: row.chestCm,
        waistCm: row.waistCm,
        hipsCm: row.hipsCm,
        leftArmCm: row.leftArmCm,
        rightArmCm: row.rightArmCm,
        leftThighCm: row.leftThighCm,
        rightThighCm: row.rightThighCm,
        calvesCm: row.calvesCm,
        notes: row.notes,
      );

  BodyMeasurementsTableCompanion _toCompanion(BodyMeasurementEntity m) =>
      BodyMeasurementsTableCompanion.insert(
        id: m.id.value,
        recordedAt: m.recordedAt,
        weightKg: Value(m.weightKg),
        bodyFatPercent: Value(m.bodyFatPercent),
        neckCm: Value(m.neckCm),
        shouldersCm: Value(m.shouldersCm),
        chestCm: Value(m.chestCm),
        waistCm: Value(m.waistCm),
        hipsCm: Value(m.hipsCm),
        leftArmCm: Value(m.leftArmCm),
        rightArmCm: Value(m.rightArmCm),
        leftThighCm: Value(m.leftThighCm),
        rightThighCm: Value(m.rightThighCm),
        calvesCm: Value(m.calvesCm),
        notes: Value(m.notes),
      );

  @override
  ResultStream<List<BodyMeasurementEntity>> watchMeasurements() async* {
    try {
      await _ensureSeeded();
      final query = _db.select(_db.bodyMeasurementsTable)
        ..orderBy([(t) => OrderingTerm.desc(t.recordedAt)]);
      yield* query
          .watch()
          .map((rows) => Result.success(rows.map(_toEntity).toList()));
    } on Object catch (e, st) {
      _logger.error('Failed to watch body measurements', e, st);
      yield const Result.failure(CacheFailure());
    }
  }

  @override
  ResultFuture<List<BodyMeasurementEntity>> getMeasurements() async {
    try {
      await _ensureSeeded();
      final rows = await (_db.select(_db.bodyMeasurementsTable)
            ..orderBy([(t) => OrderingTerm.desc(t.recordedAt)]))
          .get();
      return Result.success(rows.map(_toEntity).toList());
    } on Object catch (e, st) {
      _logger.error('Failed to load body measurements', e, st);
      return const Result.failure(CacheFailure());
    }
  }

  @override
  ResultFuture<BodyMeasurementEntity> saveMeasurement(
    BodyMeasurementEntity measurement,
  ) async {
    try {
      await _db.into(_db.bodyMeasurementsTable).insertOnConflictUpdate(
            _toCompanion(measurement),
          );
      return Result.success(measurement);
    } on Object catch (e, st) {
      _logger.error('Failed to save body measurement', e, st);
      return const Result.failure(CacheFailure());
    }
  }

  @override
  ResultVoid deleteMeasurement(MeasurementId id) async {
    try {
      final deleted = await (_db.delete(_db.bodyMeasurementsTable)
            ..where((t) => t.id.equals(id.value)))
          .go();
      if (deleted == 0) {
        return const Result.failure(
          NotFoundFailure(message: 'Measurement not found'),
        );
      }
      return const Result.success(null);
    } on Object catch (e, st) {
      _logger.error('Failed to delete body measurement', e, st);
      return const Result.failure(CacheFailure());
    }
  }

  @override
  ResultVoid restoreMeasurement(BodyMeasurementEntity measurement) async {
    try {
      await _db.into(_db.bodyMeasurementsTable).insertOnConflictUpdate(
            _toCompanion(measurement),
          );
      return const Result.success(null);
    } on Object catch (e, st) {
      _logger.error('Failed to restore body measurement', e, st);
      return const Result.failure(CacheFailure());
    }
  }
}
