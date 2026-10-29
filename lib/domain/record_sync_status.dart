import 'package:field_app/data/db/enums.dart';

/// What the user sees for one record's sync progress.
enum SyncStatus {
  pending,
  syncing,
  synced,
  failed,
}

/// The fields of one outbox row that matter for display.
final class OutboxSnapshot {
  const OutboxSnapshot({
    required this.status,
    required this.attemptCount,
    required this.lastError,
  });

  final OutboxStatus status;
  final int attemptCount;
  final String? lastError;
}

/// Shown when the server rejected an op without giving a reason.
const String defaultFailureReason = 'Rejected by the server';

/// The derived sync state of one record. Value-equal.
final class RecordSyncState {
  const RecordSyncState({
    required this.status,
    this.reason,
    this.attemptCount = 0,
  });

  final SyncStatus status;
  final String? reason;
  final int attemptCount;

  @override
  bool operator ==(Object other) =>
      other is RecordSyncState &&
      other.status == status &&
      other.reason == reason &&
      other.attemptCount == attemptCount;

  @override
  int get hashCode => Object.hash(status, reason, attemptCount);

  @override
  String toString() =>
      'RecordSyncState(${status.name}, attempts: $attemptCount)';
}

/// Derives a record's [RecordSyncState] from its queued outbox rows.
///
/// Priority: dead → failed; inflight → syncing; any pending → pending;
/// else synced if serverVersion is set. Nothing queued and no server
/// version is shown as pending (not falsely synced).
RecordSyncState deriveRecordSyncState({
  required int? serverVersion,
  required Iterable<OutboxSnapshot> ops,
}) {
  OutboxSnapshot? dead;
  OutboxSnapshot? inflight;
  OutboxSnapshot? retrying;
  bool anyPending = false;
  int maxAttempts = 0;
  for (final OutboxSnapshot op in ops) {
    switch (op.status) {
      case OutboxStatus.dead:
        dead ??= op;
      case OutboxStatus.inflight:
        inflight ??= op;
      case OutboxStatus.pending:
        anyPending = true;
        if (op.attemptCount > 0 && op.lastError != null) {
          retrying ??= op;
        }
    }
    if (op.attemptCount > maxAttempts) {
      maxAttempts = op.attemptCount;
    }
  }
  if (dead != null) {
    return RecordSyncState(
      status: SyncStatus.failed,
      reason: dead.lastError ?? defaultFailureReason,
      attemptCount: dead.attemptCount,
    );
  }
  if (inflight != null) {
    return RecordSyncState(
      status: SyncStatus.syncing,
      attemptCount: inflight.attemptCount,
    );
  }
  if (anyPending) {
    return RecordSyncState(
      status: SyncStatus.pending,
      reason: retrying?.lastError,
      attemptCount: maxAttempts,
    );
  }
  return serverVersion != null
      ? const RecordSyncState(status: SyncStatus.synced)
      : const RecordSyncState(status: SyncStatus.pending);
}
