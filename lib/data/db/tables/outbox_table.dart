import 'package:drift/drift.dart';
import 'package:field_app/data/db/converters.dart';
import 'package:field_app/data/db/enums.dart';

@DataClassName('OutboxOp')
@TableIndex(
  name: 'idx_outbox_drain',
  columns: <Symbol>{#status, #nextAttemptAt},
)
@TableIndex(
  name: 'idx_outbox_entity',
  columns: <Symbol>{#entityType, #entityId},
)
/// The transactional outbox: one row per pending change to send.
class OutboxOps extends Table {
  IntColumn get seq => integer().autoIncrement()();
  TextColumn get opId => text().unique()();
  TextColumn get entityType => textEnum<EntityType>()();
  TextColumn get entityId => text()();
  TextColumn get opType => textEnum<OutboxOpType>()();
  TextColumn get payload => text()();
  IntColumn get clientTs => integer().map(const UtcMillisConverter())();
  IntColumn get baseServerVersion => integer().nullable()();
  IntColumn get attemptCount => integer().withDefault(const Constant<int>(0))();
  IntColumn get nextAttemptAt =>
      integer().map(const UtcMillisConverter()).nullable()();
  TextColumn get lastError => text().nullable()();
  TextColumn get status =>
      textEnum<OutboxStatus>().withDefault(const Constant<String>('pending'))();
  TextColumn get deviceId => text()();
  TextColumn get userId => text()();
  TextColumn get appVersion => text()();
}
