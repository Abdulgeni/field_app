import 'package:drift/drift.dart';
import 'package:field_app/data/db/app_database.dart';
import 'package:field_app/data/db/enums.dart';

Stream<void> outboxInsertSignals(AppDatabase db) {
  return db
      .tableUpdates(
        TableUpdateQuery.onTable(
          db.outboxOps,
          limitUpdateKind: UpdateKind.insert,
        ),
      )
      .map<void>((_) {});
}

Future<bool> outboxHasPendingWork(AppDatabase db) async {
  final OutboxOp? row =
      await (db.select(db.outboxOps)
            ..where((t) => t.status.equals(OutboxStatus.pending.name))
            ..limit(1))
          .getSingleOrNull();
  return row != null;
}
