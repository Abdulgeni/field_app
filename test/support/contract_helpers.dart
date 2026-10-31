import 'dart:convert';

import 'package:field_app/data/db/app_database.dart';

/// Installs an audit that records the `seq` of every outbox row that is
/// ever deleted, so a test can prove an op was cleared EXACTLY once.
Future<void> auditOutboxDeletes(AppDatabase db) async {
  await db.customStatement(
    'CREATE TABLE audit_outbox_deletes (seq INTEGER NOT NULL)',
  );
  await db.customStatement(
    'CREATE TRIGGER audit_outbox_delete AFTER DELETE ON outbox_ops '
    'BEGIN INSERT INTO audit_outbox_deletes (seq) VALUES (OLD.seq); END;',
  );
}

/// The `seq` values of every audited outbox delete, in order.
Future<List<int>> auditedDeletes(AppDatabase db) async {
  final rows = await db
      .customSelect('SELECT seq FROM audit_outbox_deletes ORDER BY rowid')
      .get();
  return <int>[for (final row in rows) row.read<int>('seq')];
}

void _collect(Object? value, Set<String> out) {
  if (value is String) {
    out.add(value);
  } else if (value is List<Object?>) {
    for (final Object? item in value) {
      _collect(item, out);
    }
  } else if (value is Map<Object?, Object?>) {
    for (final Object? item in value.values) {
      _collect(item, out);
    }
  }
}

void _collectJson(String json, Set<String> out) {
  try {
    _collect(jsonDecode(json), out);
  } on FormatException {
    out.add(json);
  }
}

/// Every string value stored anywhere a user's words can live.
Future<Set<String>> storedStrings(AppDatabase db) async {
  final Set<String> out = <String>{};
  for (final FieldRecord record in await db.select(db.fieldRecords).get()) {
    _collectJson(record.dataJson, out);
  }
  for (final OutboxOp op in await db.select(db.outboxOps).get()) {
    _collectJson(op.payload, out);
  }
  for (final ManualReviewItem item
      in await db.select(db.manualReviewItems).get()) {
    _collectJson(item.localValue, out);
    _collectJson(item.remoteValue, out);
    final String? resolved = item.resolvedValue;
    if (resolved != null) _collectJson(resolved, out);
  }
  for (final ConflictHistory row
      in await db.select(db.conflictHistories).get()) {
    _collectJson(row.losingValue, out);
    _collectJson(row.winningValue, out);
  }
  return out;
}
