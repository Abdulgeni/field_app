import 'dart:io';

import 'package:field_app/app/app.dart';
import 'package:field_app/app/boot_problem_page.dart';
import 'package:field_app/app/device_identity.dart';
import 'package:field_app/app/providers.dart';
import 'package:field_app/core/clock/clock.dart';
import 'package:field_app/core/ids/id_generator.dart';
import 'package:field_app/core/logging/app_logger.dart';
import 'package:field_app/data/db/app_database.dart';
import 'package:field_app/data/db/database_opener.dart';
import 'package:field_app/data/db/key_store.dart';
import 'package:field_app/data/remote/http_sync_api.dart';
import 'package:field_app/data/remote/sync_api.dart';
import 'package:field_app/sync/demo/demo_sync_api.dart';
import 'package:field_app/sync/triggers/reachability_probe.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

const bool _demoRequested = bool.fromEnvironment('SYNC_DEMO');
const String _syncUrl = String.fromEnvironment('SYNC_URL');

Future<void> bootstrapApp({
  KeyStore? keyStore,
  File? databaseFile,
  void Function(Widget app) run = runApp,
  SyncApi? syncApi,
  ReachabilityProbe? reachabilityProbe,
  void Function(AppDatabase db)? onDatabaseOpened,
}) async {
  final KeyStore keys = keyStore ?? SecureKeyStore();
  final File file = databaseFile ?? await defaultDatabaseFile();
  final AppLogger log = AppLogger('boot');

  Future<void> reset() async {
    await resetDatabaseAfterKeyLoss(keyStore: keys, file: file);
    await bootstrapApp(
      keyStore: keys,
      databaseFile: file,
      run: run,
      syncApi: syncApi,
      reachabilityProbe: reachabilityProbe,
      onDatabaseOpened: onDatabaseOpened,
    );
  }

  AppDatabase? db;
  try {
    db = await openAppDatabase(keyStore: keys, file: file);
    final String deviceId = await loadOrCreateDeviceId(db, UuidV7Generator());
    onDatabaseOpened?.call(db);
    const bool demo = kDebugMode && _demoRequested;
    // Prefer an explicitly-injected syncApi (tests), then a real HTTP server
    // (SYNC_URL dart-define), then the in-app demo server (SYNC_DEMO in debug).
    final SyncApi? fromEnv = _syncUrl.isNotEmpty
        ? HttpSyncApi(baseUrl: _syncUrl)
        : null;
    final SyncApi? api =
        syncApi ??
        fromEnv ??
        (demo ? DemoSyncApi(clock: const SystemClock()) : null);
    final ReachabilityProbe? probe =
        reachabilityProbe ?? (demo ? const DemoReachabilityProbe() : null);
    run(
      ProviderScope(
        overrides: [
          databaseProvider.overrideWithValue(db),
          deviceIdProvider.overrideWithValue(deviceId),
          if (api != null) syncApiProvider.overrideWithValue(api),
          if (probe != null) reachabilityProbeProvider.overrideWithValue(probe),
        ],
        child: const FieldApp(),
      ),
    );
  } on DatabaseKeyLostException {
    run(BootProblemApp(problem: BootProblem.keyLost, onReset: reset));
  } on DatabaseUnreadableException {
    run(BootProblemApp(problem: BootProblem.unreadable, onReset: reset));
  } on DatabaseEncryptionUnavailableException {
    run(const BootProblemApp(problem: BootProblem.encryptionUnavailable));
  } on Object catch (error) {
    log.severe('startup failed: ${error.runtimeType}');
    await _closeQuietly(db);
    run(const BootProblemApp(problem: BootProblem.unexpected));
  }
}

Future<void> _closeQuietly(AppDatabase? db) async {
  try {
    await db?.close();
  } on Object {
    // nothing to recover
  }
}
