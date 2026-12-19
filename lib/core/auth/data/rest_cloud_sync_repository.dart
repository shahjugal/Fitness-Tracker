import 'package:dio/dio.dart';
import 'package:fitness_tracker/core/auth/domain/auth_ids.dart';
import 'package:fitness_tracker/core/auth/domain/cloud_sync_repository.dart';
import 'package:fitness_tracker/core/error/dio_error_adapter.dart';
import 'package:fitness_tracker/core/utils/result.dart';
import 'package:fitness_tracker/core/utils/typedefs.dart';
import 'package:injectable/injectable.dart';

/// Swap-ready REST API sync adapter (`env: ['rest']`).
@LazySingleton(as: CloudSyncRepository, env: ['rest'])
class RestCloudSyncRepository implements CloudSyncRepository {
  RestCloudSyncRepository(this._dio);

  final Dio _dio;
  DateTime? _lastSyncedAt;

  @override
  ResultFuture<SyncSummary> syncNow(UserId userId) async {
    try {
      final response = await _dio.post<Map<String, Object?>>(
        '/sync',
        data: {'user_id': userId.value},
      );
      final now = DateTime.now().toUtc();
      _lastSyncedAt = now;
      final data = response.data;
      return Result.success(
        SyncSummary(
          syncedAt: now,
          pushedCount: (data?['pushed'] as int?) ?? 0,
          pulledCount: (data?['pulled'] as int?) ?? 0,
        ),
      );
    } on DioException catch (e) {
      return Result.failure(DioErrorAdapter.toFailure(e));
    }
  }

  @override
  ResultFuture<DateTime?> getLastSyncedAt(UserId userId) async =>
      Result.success(_lastSyncedAt);
}
