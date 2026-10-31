// ignore_for_file: prefer_initializing_formals
import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:field_app/core/ids/id_generator.dart';
import 'package:field_app/data/db/app_database.dart';
import 'package:field_app/data/db/enums.dart';
import 'package:field_app/data/remote/sync_api.dart';
import 'package:field_app/domain/form_definition.dart';
import 'package:field_app/domain/json_fields.dart';
import 'package:field_app/domain/merge.dart';
import 'package:field_app/sync/conflict_store.dart';

/// Every state change of an outbox row made by the sync engine.
///
/// Rows are CREATED only by `OutboxWriter`; this class only moves, updates
/// and removes them.
final class OutboxStore {
  OutboxStore({required AppDatabase db, IdGenerator? ids})
    : _db = db,
      _conflicts = ConflictWriter(db: db, ids: ids ?? UuidV7Generator());

  final AppDatabase _db;
  final ConflictWriter _conflicts;

  static const int maxReasonLength = 200;

  Future<OutboxOp?> nextPending() {
    return (_db.select(_db.outboxOps)
          ..where((t) => t.status.equalsValue(OutboxStatus.pending))
          ..orderBy([(t) => OrderingTerm.asc(t.seq)])
          ..limit(1))
        .getSingleOrNull();
  }

  Future<bool> markInflight(OutboxOp op) async {
    final int changed =
        await (_db.update(_db.outboxOps)..where(
              (t) =>
                  t.seq.equals(op.seq) &
                  t.status.equalsValue(OutboxStatus.pending),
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
        throw StateError('outbox row ${op.seq} missing while acknowledging');
      }
      switch (op.entityType) {
        case EntityType.fieldForm:
          await (_db.update(_db.fieldForms)..where(
                (t) =>
                    t.id.equals(op.entityId) &
                    (t.serverVersion.isNull() |
                        t.serverVersion.isSmallerThanValue(ack.serverVersion)),
              ))
              .write(
                FieldFormsCompanion(
                  serverVersion: Value<int?>(ack.serverVersion),
                  serverUpdatedAt: Value<DateTime?>(ack.serverTs),
                ),
              );
        case EntityType.fieldRecord:
          await _applyRecordAck(op, ack);
        case EntityType.mediaAsset:
          break;
      }
      await (_db.update(_db.outboxOps)..where(
            (t) =>
                t.entityType.equalsValue(op.entityType) &
                t.entityId.equals(op.entityId) &
                t.seq.isBiggerThanValue(op.seq) &
                t.status.equalsValue(OutboxStatus.pending) &
                (t.baseServerVersion.isNull() |
                    t.baseServerVersion.isSmallerThanValue(ack.serverVersion)),
          ))
          .write(
            OutboxOpsCompanion(
              baseServerVersion: Value<int?>(ack.serverVersion),
            ),
          );
    });
  }

  Future<void> _applyRecordAck(OutboxOp op, PushAck ack) async {
    final FieldRecord? row = await (_db.select(
      _db.fieldRecords,
    )..where((t) => t.id.equals(op.entityId))).getSingleOrNull();
    if (row == null) return;
    final Map<String, Object?> data = decodeRecordData(row.dataJson);
    final Map<String, int> stamps = decodeFieldStamps(
      row.fieldServerTimestampsJson,
    );
    final Map<String, Object?> sent = _sentFields(op.payload);
    final Set<String> conflicted = <String>{
      for (final FieldConflict c in ack.conflicts) c.fieldName,
    };
    final int ackMs = ack.serverTs.millisecondsSinceEpoch;
    for (final String field in sent.keys) {
      if (conflicted.contains(field)) continue;
      final int? current = stamps[field];
      if (current == null || current < ackMs) stamps[field] = ackMs;
    }
    for (final FieldConflict conflict in ack.conflicts) {
      if (conflict.remoteValue == null) {
        data.remove(conflict.fieldName);
      } else {
        data[conflict.fieldName] = conflict.remoteValue;
      }
      stamps[conflict.fieldName] =
          conflict.remoteServerTs.millisecondsSinceEpoch;
      await _conflicts.addReview(
        entityType: EntityType.fieldRecord,
        entityId: op.entityId,
        draft: ReviewDraft(
          fieldName: conflict.fieldName,
          localValue: sent[conflict.fieldName],
          remoteValue: conflict.remoteValue,
          localServerTs: null,
          remoteServerTs: conflict.remoteServerTs,
          localDeviceId: op.deviceId,
          localUserId: op.userId,
          remoteDeviceId: conflict.remoteDeviceId,
          remoteUserId: conflict.remoteUserId,
        ),
        createdAt: ack.serverTs,
      );
    }
    final int? currentVersion = row.serverVersion;
    final bool raise =
        currentVersion == null || currentVersion < ack.serverVersion;
    await (_db.update(
      _db.fieldRecords,
    )..where((t) => t.id.equals(op.entityId))).write(
      FieldRecordsCompanion(
        dataJson: ack.conflicts.isEmpty
            ? const Value<String>.absent()
            : Value<String>(jsonEncode(data)),
        fieldServerTimestampsJson: Value<String>(jsonEncode(stamps)),
        serverVersion: raise
            ? Value<int?>(ack.serverVersion)
            : const Value<int?>.absent(),
        serverUpdatedAt: raise
            ? Value<DateTime?>(ack.serverTs)
            : const Value<DateTime?>.absent(),
      ),
    );
  }

  Map<String, Object?> _sentFields(String payload) {
    final Map<String, Object?> decoded;
    try {
      decoded = decodeJsonObject(payload);
    } on FormatException {
      return <String, Object?>{};
    }
    final Object? fields = decoded['fields'];
    if (fields is Map<Object?, Object?>) {
      return Map<String, Object?>.from(fields);
    }
    return <String, Object?>{};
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
    )..where((t) => t.status.equalsValue(OutboxStatus.inflight))).write(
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
