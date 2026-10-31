import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:field_app/data/db/converters.dart';
import 'package:field_app/data/db/enums.dart';
import 'package:field_app/data/db/tables/app_meta.dart';
import 'package:field_app/data/db/tables/conflict_tables.dart';
import 'package:field_app/data/db/tables/field_tables.dart';
import 'package:field_app/data/db/tables/media_table.dart';
import 'package:field_app/data/db/tables/outbox_table.dart';

part 'app_database.g.dart';

@DriftDatabase(
  tables: <Type>[
    AppMeta,
    FieldForms,
    FieldRecords,
    OutboxOps,
    ConflictHistories,
    ManualReviewItems,
    MediaAssets,
  ],
)
/// The app's single Drift database (encrypted at rest on device).
///
/// The sole source of truth: all UI reads come from reactive
/// `watch()` queries on this class.
class AppDatabase extends _$AppDatabase {
  AppDatabase(super.executor);
  AppDatabase.inMemory() : super(NativeDatabase.memory());

  /// How long a connection waits for another connection's write lock.
  /// The background sync isolate and the app use separate connections to
  /// the same file; without this, one could fail immediately with
  /// "database is locked", even a user's save.
  static const int busyTimeoutMs = 5000;

  @override
  int get schemaVersion => 2;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (Migrator m) => m.createAll(),
    onUpgrade: (Migrator m, int from, int to) async {
      if (from < 2) await _migrateV1ToV2(m);
      if (to > 2) {
        throw StateError('No migration path from schema $from to $to');
      }
    },
    beforeOpen: (OpeningDetails details) async {
      await customStatement('PRAGMA foreign_keys = ON');
          await customStatement(
              'PRAGMA busy_timeout = $busyTimeoutMs');
    },
  );

  Future<void> _migrateV1ToV2(Migrator m) async {
    await m.createTable(fieldForms);
    await m.createTable(fieldRecords);
    await m.createTable(outboxOps);
    await m.createTable(conflictHistories);
    await m.createTable(manualReviewItems);
    await m.createTable(mediaAssets);
    for (final Index index in allSchemaEntities.whereType<Index>()) {
      await _createIndexIfMissing(m, index);
    }
  }

  Future<void> _createIndexIfMissing(Migrator m, Index index) async {
    final List<QueryRow> existing = await customSelect(
      "SELECT 1 FROM sqlite_master WHERE type = 'index' AND name = ?",
      variables: <Variable<String>>[Variable.withString(index.entityName)],
    ).get();
    if (existing.isEmpty) await m.create(index);
  }
}
