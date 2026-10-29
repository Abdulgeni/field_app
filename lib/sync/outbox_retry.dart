// ignore_for_file: prefer_initializing_formals
import 'package:drift/drift.dart';
import 'package:field_app/data/db/app_database.dart';
import 'package:field_app/data/db/enums.dart';

final class OutboxRetry {
  OutboxRetry({required AppDatabase db}) : _db = db;
  final AppDatabase _db;

  Future<int> retryEntity(EntityType entityType, String entityId) {
    return (_db.update(_db.outboxOps)..where(
          (t) =>
              t.entityType.equalsValue(entityType) &
              t.entityId.equals(entityId) &
              (t.status.equalsValue(OutboxStatus.dead) |
                  t.status.equalsValue(OutboxStatus.pending)),
        ))
        .write(
          const OutboxOpsCompanion(
            status: Value<OutboxStatus>(OutboxStatus.pending),
            attemptCount: Value<int>(0),
            nextAttemptAt: Value<DateTime?>(null),
            lastError: Value<String?>(null),
          ),
        );
  }
}
