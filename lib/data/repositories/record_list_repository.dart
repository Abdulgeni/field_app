// ignore_for_file: prefer_initializing_formals
import 'package:drift/drift.dart';
import 'package:field_app/data/db/app_database.dart';
import 'package:field_app/data/db/enums.dart';
import 'package:field_app/domain/record_sync_status.dart';

/// A record together with its derived sync state.
final class RecordListItem {
  const RecordListItem({required this.record, required this.sync});
  final FieldRecord record;
  final RecordSyncState sync;
}

/// Read-only, reactive view of a form's records with sync state.
final class RecordListRepository {
  RecordListRepository({required AppDatabase db}) : _db = db;
  final AppDatabase _db;

  Stream<List<RecordListItem>> watchItems(String formId) {
    final query =
        _db.select(_db.fieldRecords).join(<Join<HasResultSet, dynamic>>[
            leftOuterJoin(
              _db.outboxOps,
              _db.outboxOps.entityId.equalsExp(_db.fieldRecords.id) &
                  _db.outboxOps.entityType.equalsValue(EntityType.fieldRecord),
            ),
          ])
          ..where(
            _db.fieldRecords.formId.equals(formId) &
                _db.fieldRecords.deletedAt.isNull(),
          )
          ..orderBy(<OrderingTerm>[
            OrderingTerm.desc(_db.fieldRecords.updatedAt),
            OrderingTerm.asc(_db.fieldRecords.id),
            OrderingTerm.asc(_db.outboxOps.seq),
          ]);
    return query.watch().map(_group);
  }

  List<RecordListItem> _group(List<TypedResult> rows) {
    final Map<String, FieldRecord> records = <String, FieldRecord>{};
    final Map<String, List<OutboxSnapshot>> ops =
        <String, List<OutboxSnapshot>>{};
    for (final TypedResult row in rows) {
      final FieldRecord record = row.readTable(_db.fieldRecords);
      records.putIfAbsent(record.id, () => record);
      final List<OutboxSnapshot> snapshots = ops.putIfAbsent(
        record.id,
        () => <OutboxSnapshot>[],
      );
      final OutboxOp? op = row.readTableOrNull(_db.outboxOps);
      if (op != null) {
        snapshots.add(
          OutboxSnapshot(
            status: op.status,
            attemptCount: op.attemptCount,
            lastError: op.lastError,
          ),
        );
      }
    }
    return <RecordListItem>[
      for (final MapEntry<String, FieldRecord> entry in records.entries)
        RecordListItem(
          record: entry.value,
          sync: deriveRecordSyncState(
            serverVersion: entry.value.serverVersion,
            ops: ops[entry.key] ?? const <OutboxSnapshot>[],
          ),
        ),
    ];
  }
}
