import 'package:drift/drift.dart';
import 'package:field_app/data/db/converters.dart';
import 'package:field_app/data/db/enums.dart';
import 'package:field_app/data/db/tables/field_tables.dart';

@DataClassName('MediaAsset')
@TableIndex(
  name: 'idx_media_upload',
  columns: <Symbol>{#status, #nextAttemptAt},
)
@TableIndex(name: 'idx_media_record', columns: <Symbol>{#recordId})
/// A photo attached to a record, with its own upload state.
class MediaAssets extends Table {
  TextColumn get id => text()();
  TextColumn get recordId => text().references(FieldRecords, #id)();
  TextColumn get fieldName => text()();
  TextColumn get localPath => text()();
  TextColumn get mimeType =>
      text().withDefault(const Constant<String>('image/webp'))();
  IntColumn get byteSize => integer()();
  TextColumn get status =>
      textEnum<MediaStatus>().withDefault(const Constant<String>('pending'))();
  IntColumn get attemptCount => integer().withDefault(const Constant<int>(0))();
  IntColumn get nextAttemptAt =>
      integer().map(const UtcMillisConverter()).nullable()();
  TextColumn get lastError => text().nullable()();
  TextColumn get serverMediaId => text().nullable()();
  IntColumn get createdAt => integer().map(const UtcMillisConverter())();
  IntColumn get updatedAt => integer().map(const UtcMillisConverter())();
  IntColumn get deletedAt =>
      integer().map(const UtcMillisConverter()).nullable()();

  @override
  Set<Column<Object>> get primaryKey => <Column<Object>>{id};
}
