import 'package:drift/drift.dart';
import 'package:field_app/data/db/converters.dart';

@DataClassName('FieldForm')
class FieldForms extends Table {
  TextColumn get id => text()();
  TextColumn get name => text()();
  TextColumn get definitionJson => text()();
  IntColumn get definitionVersion =>
      integer().withDefault(const Constant<int>(1))();
  IntColumn get createdAt => integer().map(const UtcMillisConverter())();
  IntColumn get updatedAt => integer().map(const UtcMillisConverter())();
  IntColumn get serverVersion => integer().nullable()();
  IntColumn get serverUpdatedAt =>
      integer().map(const UtcMillisConverter()).nullable()();
  IntColumn get deletedAt =>
      integer().map(const UtcMillisConverter()).nullable()();

  @override
  Set<Column<Object>> get primaryKey => <Column<Object>>{id};
}

@DataClassName('FieldRecord')
@TableIndex(name: 'idx_records_form', columns: <Symbol>{#formId, #deletedAt})
class FieldRecords extends Table {
  TextColumn get id => text()();
  TextColumn get formId => text().references(FieldForms, #id)();
  TextColumn get dataJson => text().withDefault(const Constant<String>('{}'))();
  TextColumn get fieldServerTimestampsJson =>
      text().withDefault(const Constant<String>('{}'))();
  IntColumn get createdAt => integer().map(const UtcMillisConverter())();
  IntColumn get updatedAt => integer().map(const UtcMillisConverter())();
  IntColumn get serverVersion => integer().nullable()();
  IntColumn get serverUpdatedAt =>
      integer().map(const UtcMillisConverter()).nullable()();
  IntColumn get deletedAt =>
      integer().map(const UtcMillisConverter()).nullable()();

  @override
  Set<Column<Object>> get primaryKey => <Column<Object>>{id};
}
