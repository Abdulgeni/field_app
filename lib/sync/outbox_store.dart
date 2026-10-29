// ignore_for_file: prefer_initializing_formals
import 'package:drift/drift.dart';
import 'package:field_app/data/db/app_database.dart';
import 'package:field_app/data/db/enums.dart';
import 'package:field_app/data/remote/sync_api.dart';

final class OutboxStore {
  OutboxStore({required this._db});
  final AppDatabase _db;

  static const int maxReasonLength = 200;

  Future<OutboxOp?> nextPending() {
    return (_db.select(_db.outboxOps)
          ..where((t) => t.status.equals(OutboxStatus.pending.name))
          ..orderBy([(t) => OrderingTerm.asc(t.seq)])
          ..limit(1))
        .getSingleOrNull();
  }

  Future<bool> markInflight(OutboxOp op) async {
    final int changed =
        await (_db.update(_db.outboxOps)..where(
              (t) =>
                  t.seq.equals(op.seq) &
                  t.status.equals(OutboxStatus.pending.name),
            ))
            .write(
              OutboxOpsCompanion(
                status: const Value<OutboxStatus>(OutboxStatus.inflight),
                attemptCount: Value<int>(op.attemptCount + 1),
              ),
            );
    return changed == 1;
  }

  Future<void> applyAck(OutboxOp op, PushAck ack) {
    return _db.transaction(() async {
      final int deleted = await (_db.delete(
        _db.outboxOps,
      )..where((t) => t.seq.equals(op.seq))).go();
      if (deleted != 1) {
        throw StateError('outbox row ${op.seq} missing on ack');
      }
      switch (op.entityType) {
        case EntityType.fieldForm:
          final FieldForm? current = await (_db.select(
            _db.fieldForms,
          )..where((t) => t.id.equals(op.entityId))).getSingleOrNull();
          if (current != null) {
            final int? cur = current.serverVersion;
            if (cur == null || cur < ack.serverVersion) {
              await (_db.update(
                _db.fieldForms,
              )..where((t) => t.id.equals(op.entityId))).write(
                FieldFormsCompanion(
                  serverVersion: Value<int?>(ack.serverVersion),
                  serverUpdatedAt: Value<DateTime?>(ack.serverTs),
                ),
              );
            }
          }
        case EntityType.fieldRecord:
          final FieldRecord? current = await (_db.select(
            _db.fieldRecords,
          )..where((t) => t.id.equals(op.entityId))).getSingleOrNull();
          if (current != null) {
            final int? cur = current.serverVersion;
            if (cur == null || cur < ack.serverVersion) {
              await (_db.update(
                _db.fieldRecords,
              )..where((t) => t.id.equals(op.entityId))).write(
                FieldRecordsCompanion(
                  serverVersion: Value<int?>(ack.serverVersion),
                  serverUpdatedAt: Value<DateTime?>(ack.serverTs),
                ),
              );
            }
          }
        case EntityType.mediaAsset:
          break;
      }
      final List<OutboxOp> later =
          await (_db.select(_db.outboxOps)..where(
                (t) =>
                    t.entityType.equals(op.entityType.name) &
                    t.entityId.equals(op.entityId) &
                    t.seq.isBiggerThanValue(op.seq) &
                    t.status.equals(OutboxStatus.pending.name),
              ))
              .get();
      for (final OutboxOp row in later) {
        final int? cur = row.baseServerVersion;
        if (cur == null || cur < ack.serverVersion) {
          await (_db.update(
            _db.outboxOps,
          )..where((t) => t.seq.equals(row.seq))).write(
            OutboxOpsCompanion(
              baseServerVersion: Value<int?>(ack.serverVersion),
            ),
          );
        }
      }
    });
  }

  Future<void> scheduleRetry(
    OutboxOp op, {
    required DateTime nextAttemptAt,
    required String reason,
  }) async {
    await (_db.update(_db.outboxOps)..where((t) => t.seq.equals(op.seq))).write(
      OutboxOpsCompanion(
        status: const Value<OutboxStatus>(OutboxStatus.pending),
        nextAttemptAt: Value<DateTime?>(nextAttemptAt),
        lastError: Value<String?>(_clip(reason)),
      ),
    );
  }

  Future<void> deadLetter(OutboxOp op, String reason) async {
    await (_db.update(_db.outboxOps)..where((t) => t.seq.equals(op.seq))).write(
      OutboxOpsCompanion(
        status: const Value<OutboxStatus>(OutboxStatus.dead),
        nextAttemptAt: const Value<DateTime?>(null),
        lastError: Value<String?>(_clip(reason)),
      ),
    );
  }

  Future<int> recoverInflight() {
    return (_db.update(
      _db.outboxOps,
    )..where((t) => t.status.equals(OutboxStatus.inflight.name))).write(
      const OutboxOpsCompanion(
        status: Value<OutboxStatus>(OutboxStatus.pending),
        nextAttemptAt: Value<DateTime?>(null),
      ),
    );
  }

  String _clip(String reason) => reason.length <= maxReasonLength
      ? reason
      : reason.substring(0, maxReasonLength);
}
