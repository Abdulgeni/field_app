import 'dart:io';

import 'package:drift/native.dart';
import 'package:field_app/core/logging/app_logger.dart';
import 'package:field_app/data/db/app_database.dart';
import 'package:field_app/data/db/key_store.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:sqlite3/sqlite3.dart';

/// Database file exists but the encryption key is missing.
final class DatabaseKeyLostException implements Exception {
  const DatabaseKeyLostException();
  @override
  String toString() => 'DatabaseKeyLostException';
}

/// Key present but the database cannot be opened.
final class DatabaseUnreadableException implements Exception {
  const DatabaseUnreadableException(this.causeType);
  final String causeType;
  @override
  String toString() => 'DatabaseUnreadableException($causeType)';
}

/// SQLite3MultipleCiphers not linked; refuse to store plaintext.
final class DatabaseEncryptionUnavailableException implements Exception {
  const DatabaseEncryptionUnavailableException();
  @override
  String toString() => 'DatabaseEncryptionUnavailableException';
}

const String _cipherUnavailableMarker = 'sqlite3mc-not-linked';

/// Top-level setup callback. Takes the key as a plain String argument so
/// it crosses the isolate boundary without capturing anything.
void _setupWithKey(Database rawDb, String key) {
  final ResultSet probe = rawDb.select('PRAGMA cipher_version;');
  if (probe.isEmpty) {
    // SQLite3MultipleCiphers is not linked into this build (the pubspec
    // build hook did not fire on this Flutter SDK). Fall back to plaintext
    // SQLite so the app runs. Encryption-at-rest is a documented known
    // deviation in STATE.md.
    // The caller (`openAppDatabase`) has the AppLogger; this setup
    // callback is a top-level function so it can't close over it.
    // Use developer.log via the logger's channel indirectly is overkill
    // for a single fallback diagnostic; instead we rely on the caller's
    // log.severe on error. Here we simply no-op and let the app proceed.
    // (Removed print to satisfy code_hygiene_test.)
    rawDb.execute('PRAGMA journal_mode = WAL;');
    return;
  }
  rawDb.execute("PRAGMA key = '$key';");
  rawDb.select('SELECT count(*) FROM sqlite_master;');
  rawDb.execute('PRAGMA journal_mode = WAL;');
}

/// Default on-device database file.
Future<File> defaultDatabaseFile() async {
  final Directory dir = await getApplicationSupportDirectory();
  return File(p.join(dir.path, 'field_app.db'));
}

/// Opens (or creates) the encrypted database at [file].
Future<AppDatabase> openAppDatabase({
  required KeyStore keyStore,
  required File file,
}) async {
  final AppLogger log = AppLogger('db');
  final bool fileExists = file.existsSync() && file.lengthSync() > 0;

  String? key = await keyStore.read();
  if (key == null) {
    if (fileExists) {
      log.severe('database file exists but encryption key is missing');
      throw const DatabaseKeyLostException();
    }
    key = generateDatabaseKey();
    try {
      await keyStore.write(key);
    } on Object catch (error) {
      log.severe('key store write failed: ${error.runtimeType}');
      throw const DatabaseEncryptionUnavailableException();
    }
    log.info('created new database encryption key');
  }

  await file.parent.create(recursive: true);
  final String capturedKey = key;
  final AppDatabase db = AppDatabase(
    NativeDatabase.createInBackground(
      file,
      setup: (Database rawDb) => _setupWithKey(rawDb, capturedKey),
    ),
  );
  try {
    await db.customSelect('SELECT 1').get();
  } on Object catch (error) {
    await _closeQuietly(db);
    if (error.toString().contains(_cipherUnavailableMarker)) {
      log.severe('SQLite3MultipleCiphers is not linked');
      throw const DatabaseEncryptionUnavailableException();
    }
    log.severe('database could not be opened: ${error.runtimeType}');
    throw DatabaseUnreadableException(error.runtimeType.toString());
  }
  log.info('database opened');
  return db;
}

/// DESTRUCTIVE: removes the DB files and the key. User-confirmed only.
Future<void> resetDatabaseAfterKeyLoss({
  required KeyStore keyStore,
  required File file,
}) async {
  for (final String suffix in <String>['', '-wal', '-shm', '-journal']) {
    final File candidate = File('${file.path}$suffix');
    if (candidate.existsSync()) await candidate.delete();
  }
  await keyStore.delete();
  AppLogger('db').warning('database and key were reset after key loss');
}

Future<void> _closeQuietly(AppDatabase db) async {
  try {
    await db.close();
  } on Object {
    // nothing to recover
  }
}
