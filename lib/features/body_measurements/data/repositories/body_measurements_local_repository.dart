import 'dart:async';

import 'package:fitness_tracker/core/error/failures.dart';
import 'package:fitness_tracker/core/utils/result.dart';
import 'package:fitness_tracker/core/utils/typedefs.dart';
import 'package:fitness_tracker/features/body_measurements/data/seed/body_measurement_seed_catalog.dart';
import 'package:fitness_tracker/features/body_measurements/domain/entities/body_measurement_entity.dart';
import 'package:fitness_tracker/features/body_measurements/domain/repositories/body_measurements_repository.dart';
import 'package:injectable/injectable.dart';

@Environment('mock')
@LazySingleton(as: BodyMeasurementsRepository)
class BodyMeasurementsLocalRepository implements BodyMeasurementsRepository {
  @factoryMethod
  BodyMeasurementsLocalRepository() : this.seeded();

  BodyMeasurementsLocalRepository.seeded({List<BodyMeasurementEntity>? seed})
      : _items = {
          for (final item in seed ?? BodyMeasurementSeedCatalog.defaults())
            item.id.value: item,
        };

  final Map<String, BodyMeasurementEntity> _items;
  final StreamController<Result<List<BodyMeasurementEntity>, Failure>>
      _controller =
      StreamController<Result<List<BodyMeasurementEntity>, Failure>>.broadcast();
  bool shouldFail = false;

  List<BodyMeasurementEntity> _sorted() => _items.values.toList()
    ..sort((a, b) => b.recordedAt.compareTo(a.recordedAt));

  void _emit() {
    if (!_controller.isClosed) {
      _controller.add(Result.success(_sorted()));
    }
  }

  @override
  ResultStream<List<BodyMeasurementEntity>> watchMeasurements() async* {
    if (shouldFail) {
      yield const Result.failure(CacheFailure());
      return;
    }
    yield Result.success(_sorted());
    yield* _controller.stream;
  }

  @override
  ResultFuture<List<BodyMeasurementEntity>> getMeasurements() async {
    if (shouldFail) return const Result.failure(CacheFailure());
    return Result.success(_sorted());
  }

  @override
  ResultFuture<BodyMeasurementEntity> saveMeasurement(
    BodyMeasurementEntity measurement,
  ) async {
    if (shouldFail) return const Result.failure(CacheFailure());
    _items[measurement.id.value] = measurement;
    _emit();
    return Result.success(measurement);
  }

  @override
  ResultVoid deleteMeasurement(MeasurementId id) async {
    if (shouldFail) return const Result.failure(CacheFailure());
    if (_items.remove(id.value) == null) {
      return const Result.failure(
        NotFoundFailure(message: 'Measurement not found'),
      );
    }
    _emit();
    return const Result.success(null);
  }

  @override
  ResultVoid restoreMeasurement(BodyMeasurementEntity measurement) async {
    if (shouldFail) return const Result.failure(CacheFailure());
    _items[measurement.id.value] = measurement;
    _emit();
    return const Result.success(null);
  }
}
