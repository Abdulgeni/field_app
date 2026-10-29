import 'package:field_app/data/db/enums.dart';
import 'package:field_app/domain/record_sync_status.dart';
import 'package:flutter_test/flutter_test.dart';

OutboxSnapshot op(OutboxStatus status, {int attempts = 0, String? error}) =>
    OutboxSnapshot(status: status, attemptCount: attempts, lastError: error);

void main() {
  test('no ops + server version → synced', () {
    final s = deriveRecordSyncState(serverVersion: 3, ops: const []);
    expect(s.status, SyncStatus.synced);
    expect(s.reason, isNull);
  });

  test('no ops + no server version → pending (not falsely synced)', () {
    final s = deriveRecordSyncState(serverVersion: null, ops: const []);
    expect(s.status, SyncStatus.pending);
  });

  test('pending op → pending, no reason before any attempt', () {
    final s = deriveRecordSyncState(
      serverVersion: null,
      ops: [op(OutboxStatus.pending)],
    );
    expect(s.status, SyncStatus.pending);
    expect(s.reason, isNull);
    expect(s.attemptCount, 0);
  });

  test('pending op after a failed attempt carries reason + attempts', () {
    final s = deriveRecordSyncState(
      serverVersion: null,
      ops: [op(OutboxStatus.pending, attempts: 2, error: 'HTTP 503')],
    );
    expect(s.status, SyncStatus.pending);
    expect(s.reason, 'HTTP 503');
    expect(s.attemptCount, 2);
  });

  test('previously synced with pending update → pending', () {
    final s = deriveRecordSyncState(
      serverVersion: 4,
      ops: [op(OutboxStatus.pending)],
    );
    expect(s.status, SyncStatus.pending);
  });

  test('inflight op → syncing', () {
    final s = deriveRecordSyncState(
      serverVersion: null,
      ops: [op(OutboxStatus.inflight, attempts: 1)],
    );
    expect(s.status, SyncStatus.syncing);
    expect(s.attemptCount, 1);
  });

  test('syncing beats pending', () {
    final s = deriveRecordSyncState(
      serverVersion: 1,
      ops: [op(OutboxStatus.inflight, attempts: 1), op(OutboxStatus.pending)],
    );
    expect(s.status, SyncStatus.syncing);
  });

  test('dead op → failed with server reason', () {
    final s = deriveRecordSyncState(
      serverVersion: null,
      ops: [op(OutboxStatus.dead, attempts: 1, error: 'HTTP 422: bad shape')],
    );
    expect(s.status, SyncStatus.failed);
    expect(s.reason, 'HTTP 422: bad shape');
    expect(s.attemptCount, 1);
  });

  test('failed beats inflight and pending', () {
    final s = deriveRecordSyncState(
      serverVersion: 2,
      ops: [
        op(OutboxStatus.dead, error: 'HTTP 400'),
        op(OutboxStatus.inflight),
        op(OutboxStatus.pending),
      ],
    );
    expect(s.status, SyncStatus.failed);
  });

  test('dead op with no reason gets default', () {
    final s = deriveRecordSyncState(
      serverVersion: null,
      ops: [op(OutboxStatus.dead)],
    );
    expect(s.reason, defaultFailureReason);
  });

  test('equal content states are equal', () {
    const a = RecordSyncState(
      status: SyncStatus.failed,
      reason: 'x',
      attemptCount: 1,
    );
    const b = RecordSyncState(
      status: SyncStatus.failed,
      reason: 'x',
      attemptCount: 1,
    );
    const c = RecordSyncState(
      status: SyncStatus.failed,
      reason: 'y',
      attemptCount: 1,
    );
    expect(a, b);
    expect(a.hashCode, b.hashCode);
    expect(a, isNot(c));
  });
}
