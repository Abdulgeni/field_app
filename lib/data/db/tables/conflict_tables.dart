import 'package:drift/drift.dart';
import 'package:field_app/data/db/converters.dart';
import 'package:field_app/data/db/enums.dart';

@DataClassName('ConflictHistory')
@TableIndex(
  name: 'idx_conflict_entity',
  columns: <Symbol>{#entityType, #entityId, #fieldName},
)
/// Permanent record of values that lost a conflict. Insert-only.
class ConflictHistories extends Table {
  TextColumn get id => text()();
  TextColumn get entityType => textEnum<EntityType>()();
  TextColumn get entityId => text()();
  TextColumn get fieldName => text()();
  TextColumn get losingValue => text()();
  TextColumn get winningValue => text()();
  IntColumn get losingServerTs => integer().map(const UtcMillisConverter())();
  IntColumn get winningServerTs => integer().map(const UtcMillisConverter())();
  TextColumn get losingDeviceId => text()();
  TextColumn get losingUserId => text()();
  TextColumn get winningDeviceId => text()();
  TextColumn get winningUserId => text()();
  TextColumn get outcome => textEnum<ConflictOutcome>()();
  IntColumn get recordedAt => integer().map(const UtcMillisConverter())();

  @override
  Set<Column<Object>> get primaryKey => <Column<Object>>{id};
}

@DataClassName('ManualReviewItem')
@TableIndex(name: 'idx_review_status', columns: <Symbol>{#status})
@TableIndex(
  name: 'idx_review_entity',
  columns: <Symbol>{#entityType, #entityId},
)
/// A same-field collision waiting for a person to decide.
class ManualReviewItems extends Table {
  TextColumn get id => text()();
  TextColumn get entityType => textEnum<EntityType>()();
  TextColumn get entityId => text()();
  TextColumn get fieldName => text()();
  TextColumn get localValue => text()();
  TextColumn get remoteValue => text()();
  IntColumn get localServerTs =>
      integer().map(const UtcMillisConverter()).nullable()();
  IntColumn get remoteServerTs => integer().map(const UtcMillisConverter())();
  TextColumn get localDeviceId => text()();
  TextColumn get localUserId => text()();
  TextColumn get remoteDeviceId => text()();
  TextColumn get remoteUserId => text()();
  IntColumn get createdAt => integer().map(const UtcMillisConverter())();
  TextColumn get status =>
      textEnum<ReviewStatus>().withDefault(const Constant<String>('open'))();
  TextColumn get resolution => textEnum<ReviewResolution>().nullable()();
  TextColumn get resolvedValue => text().nullable()();
  IntColumn get resolvedAt =>
      integer().map(const UtcMillisConverter()).nullable()();

  @override
  Set<Column<Object>> get primaryKey => <Column<Object>>{id};
}
