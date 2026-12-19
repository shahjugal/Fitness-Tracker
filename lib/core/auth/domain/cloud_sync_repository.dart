import 'package:fitness_tracker/core/auth/domain/auth_ids.dart';
import 'package:fitness_tracker/core/utils/typedefs.dart';

final class SyncSummary {
  const SyncSummary({
    required this.syncedAt,
    required this.pushedCount,
    required this.pulledCount,
  });

  final DateTime syncedAt;
  final int pushedCount;
  final int pulledCount;
}

/// Provider-agnostic cloud sync contract.
/// Swap Firestore (`dev`/`staging`/`prod`) ↔ REST API (`rest`) ↔ NoOp (`mock`)
/// with a single DI environment binding.
abstract interface class CloudSyncRepository {
  ResultFuture<SyncSummary> syncNow(UserId userId);
  ResultFuture<DateTime?> getLastSyncedAt(UserId userId);
}
