import 'package:fitness_tracker/core/auth/domain/auth_ids.dart';
import 'package:fitness_tracker/core/auth/domain/cloud_sync_repository.dart';
import 'package:fitness_tracker/core/utils/result.dart';
import 'package:fitness_tracker/core/utils/typedefs.dart';
import 'package:injectable/injectable.dart';

@Environment('mock')
@LazySingleton(as: CloudSyncRepository)
class LocalCloudSyncRepository implements CloudSyncRepository {
  DateTime? _lastSyncedAt;

  @override
  ResultFuture<SyncSummary> syncNow(UserId userId) async {
    final now = DateTime.now().toUtc();
    _lastSyncedAt = now;
    return Result.success(
      SyncSummary(syncedAt: now, pushedCount: 0, pulledCount: 0),
    );
  }

  @override
  ResultFuture<DateTime?> getLastSyncedAt(UserId userId) async =>
      Result.success(_lastSyncedAt);
}
