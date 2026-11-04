import 'dart:io';
import 'dart:typed_data';

import 'package:field_app/data/db/app_database.dart';
import 'package:field_app/data/db/database_opener.dart';
import 'package:field_app/data/db/key_store.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqlite3/sqlite3.dart';

/// True when the SQLite library that `package:sqlite3` loaded in this
/// process bundles SQLite3MultipleCiphers.
///
/// On `flutter test` (host VM), the sqlite3 build hook does not reliably
/// run, so this is false on Windows/macOS/Linux test hosts. On a real
/// device build (`flutter test integration_test/...`) it is true. The
/// encryption tests below are skipped when false, so this file stays
/// honest about what it can prove on this machine.
bool _cipherAvailable() {
  try {
    final Database db = sqlite3.openInMemory();
    try {
      final ResultSet probe = db.select('PRAGMA cipher_version;');
      return probe.isNotEmpty;
    } finally {
      db.close();
    }
  } on Object {
    return false;
  }
}

/// Skip reason, evaluated once at suite load.
///
/// On desktop test hosts (Windows, macOS, Linux) the `flutter test`
/// runner uses the plain platform sqlite3, which has no
/// `PRAGMA cipher_version`. On a real Android device, the sqlcipher
/// hook compiles and loads libsqlcipher.so, so these tests run there.
/// See STATE.md "Loop 20" for the on-device verification that proves
/// encryption at rest works.
final Object? _skipUnlessCipher = _cipherAvailable()
    ? null
    : 'Desktop test host uses plain sqlite3 (no cipher); '
          'encryption verified on Android device in Loop 20. '
          'See STATE.md.';

void main() {
  late Directory tempDir;
  late File dbFile;
  late InMemoryKeyStore keyStore;

  setUp(() {
    tempDir = Directory.systemTemp.createTempSync('field_app_db_test_');
    dbFile = File('${tempDir.path}/test.db');
    keyStore = InMemoryKeyStore();
  });

  tearDown(() {
    if (tempDir.existsSync()) tempDir.deleteSync(recursive: true);
  });

  Future<void> insertMeta(AppDatabase db, String key, String value) {
    return db
        .into(db.appMeta)
        .insert(AppMetaCompanion.insert(entryKey: key, entryValue: value));
  }

  Future<List<AppMetaData>> readMeta(AppDatabase db) {
    return db.select(db.appMeta).get();
  }

  test(
    'new install creates a valid key and an encrypted file on disk',
    () async {
      final AppDatabase db = await openAppDatabase(
        keyStore: keyStore,
        file: dbFile,
      );
      await insertMeta(db, 'installed', 'yes');
      await db.close();

      final String? key = await keyStore.read();
      expect(key, isNotNull);
      expect(isValidDatabaseKey(key ?? ''), isTrue);

      expect(dbFile.lengthSync(), greaterThanOrEqualTo(16));
      final RandomAccessFile handle = dbFile.openSync();
      final Uint8List header = handle.readSync(16);
      handle.closeSync();
      final Uint8List plainHeader = Uint8List.fromList(
        'SQLite format 3\u0000'.codeUnits,
      );
      expect(header, isNot(equals(plainHeader)));
    },
    skip: _skipUnlessCipher,
  );

  test('reopening with the same key returns the stored data', () async {
    final AppDatabase first = await openAppDatabase(
      keyStore: keyStore,
      file: dbFile,
    );
    await insertMeta(first, 'installed', 'yes');
    await first.close();

    final AppDatabase second = await openAppDatabase(
      keyStore: keyStore,
      file: dbFile,
    );
    final List<AppMetaData> rows = await readMeta(second);
    await second.close();

    expect(rows, hasLength(1));
    expect(rows.single.entryKey, 'installed');
    expect(rows.single.entryValue, 'yes');
  }, skip: _skipUnlessCipher);

  test(
    'missing key with existing file throws DatabaseKeyLostException',
    () async {
      final AppDatabase db = await openAppDatabase(
        keyStore: keyStore,
        file: dbFile,
      );
      await insertMeta(db, 'installed', 'yes');
      await db.close();
      final int sizeBefore = dbFile.lengthSync();
      await keyStore.delete();

      await expectLater(
        openAppDatabase(keyStore: keyStore, file: dbFile),
        throwsA(isA<DatabaseKeyLostException>()),
      );

      expect(dbFile.existsSync(), isTrue);
      expect(dbFile.lengthSync(), sizeBefore);
    },
    skip: _skipUnlessCipher,
  );

  test('a wrong key throws DatabaseUnreadableException', () async {
    final AppDatabase db = await openAppDatabase(
      keyStore: keyStore,
      file: dbFile,
    );
    await insertMeta(db, 'installed', 'yes');
    await db.close();
    await keyStore.write(generateDatabaseKey());

    await expectLater(
      openAppDatabase(keyStore: keyStore, file: dbFile),
      throwsA(isA<DatabaseUnreadableException>()),
    );
  }, skip: _skipUnlessCipher);

  test('reset after key loss removes file and key, then opens empty', () async {
    final AppDatabase db = await openAppDatabase(
      keyStore: keyStore,
      file: dbFile,
    );
    await insertMeta(db, 'installed', 'yes');
    await db.close();
    await keyStore.delete();

    await resetDatabaseAfterKeyLoss(keyStore: keyStore, file: dbFile);
    expect(dbFile.existsSync(), isFalse);

    final AppDatabase fresh = await openAppDatabase(
      keyStore: keyStore,
      file: dbFile,
    );
    final List<AppMetaData> rows = await readMeta(fresh);
    await fresh.close();

    expect(rows, isEmpty);
  }, skip: _skipUnlessCipher);

  test('in-memory database supports insert and select', () async {
    final AppDatabase db = AppDatabase.inMemory();
    addTearDown(db.close);
    await insertMeta(db, 'a', 'b');
    expect(await readMeta(db), hasLength(1));
  });
}
