import 'package:drift/drift.dart';

/// Key/value table for app-level metadata (not domain data).
class AppMeta extends Table {
  TextColumn get entryKey => text()();
  TextColumn get entryValue => text()();

  @override
  Set<Column<Object>> get primaryKey => <Column<Object>>{entryKey};
}
