import 'dart:io';

import 'package:field_app/app/boot_problem_page.dart';
import 'package:field_app/app/bootstrap.dart';
import 'package:field_app/data/db/app_database.dart';
import 'package:field_app/data/db/key_store.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqlite3/sqlite3.dart';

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

final Object? _skipUnlessCipher = _cipherAvailable()
    ? null
    : 'SQLite3MultipleCiphers not linked under flutter test';

void main() {
  late Directory tempDir;
  late File dbFile;
  late InMemoryKeyStore keys;
  late List<Widget> apps;
  late List<AppDatabase> dbs;

  setUp(() {
    tempDir = Directory.systemTemp.createTempSync('field_app_boot_test_');
    dbFile = File('${tempDir.path}/boot.db');
    keys = InMemoryKeyStore();
    apps = <Widget>[];
    dbs = <AppDatabase>[];
  });

  tearDown(() async {
    for (final AppDatabase db in dbs) {
      await db.close();
    }
    if (tempDir.existsSync()) tempDir.deleteSync(recursive: true);
  });

  Future<void> boot() => bootstrapApp(
    keyStore: keys,
    databaseFile: dbFile,
    run: apps.add,
    onDatabaseOpened: dbs.add,
  );

  test('fresh install opens the database and starts the app', () async {
    await boot();
    expect(apps, hasLength(1));
    expect(apps.single, isA<ProviderScope>());
    expect(dbFile.existsSync(), isTrue);
    expect(isValidDatabaseKey(await keys.read() ?? ''), isTrue);
  }, skip: _skipUnlessCipher);

  test('a lost key shows the key-lost screen with reset', () async {
    await boot();
    await dbs.single.close();
    await keys.delete();
    apps.clear();
    await boot();
    final Widget problem = apps.single;
    expect(problem, isA<BootProblemApp>());
    expect((problem as BootProblemApp).problem, BootProblem.keyLost);
    expect(problem.onReset, isNotNull);
  }, skip: _skipUnlessCipher);

  test('a wrong key shows the unreadable screen with reset', () async {
    await boot();
    await dbs.single.close();
    await keys.write(generateDatabaseKey());
    apps.clear();
    await boot();
    final Widget problem = apps.single;
    expect(problem, isA<BootProblemApp>());
    expect((problem as BootProblemApp).problem, BootProblem.unreadable);
    expect(problem.onReset, isNotNull);
  }, skip: _skipUnlessCipher);
}
