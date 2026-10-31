import 'dart:async';
import 'dart:io';
import 'dart:math';
import 'dart:ui' show DartPluginRegistrant;

import 'package:field_app/core/clock/clock.dart';
import 'package:field_app/core/ids/id_generator.dart';
import 'package:field_app/core/logging/app_logger.dart';
import 'package:field_app/data/db/app_database.dart';
import 'package:field_app/data/db/database_opener.dart';
import 'package:field_app/data/db/key_store.dart';
import 'package:field_app/data/power/power_status.dart';
import 'package:field_app/data/remote/pull_api.dart';
import 'package:field_app/data/remote/sync_api.dart';
import 'package:field_app/domain/sync_policy.dart';
import 'package:field_app/sync/background_scheduler.dart';
import 'package:field_app/sync/background_sync.dart';
import 'package:field_app/sync/demo/demo_sync_api.dart';
import 'package:field_app/sync/outbox_drainer.dart';
import 'package:field_app/sync/outbox_store.dart';
import 'package:field_app/sync/pull_worker.dart';
import 'package:field_app/sync/remote_applier.dart';
import 'package:field_app/sync/triggers/reachability_probe.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:logging/logging.dart';
import 'package:workmanager/workmanager.dart';

const bool _demoRequested = bool.fromEnvironment('SYNC_DEMO');

final class BackgroundSession {
  const BackgroundSession({required this.run, required this.close});
  final Future<BackgroundSyncResult> Function() run;
  final Future<void> Function() close;
}

Future<bool> executeBackgroundTask({
  required String task,
  required Future<BackgroundSession?> Function() openSession,
  required BackgroundScheduler? scheduler,
}) async {
  final AppLogger log = AppLogger('sync.background');
  if (task != periodicTaskName && task != followUpTaskName) {
    log.warning('unknown background task');
    return true;
  }
  BackgroundSession? session;
  try {
    session = await openSession();
    if (session == null) return true;
    final BackgroundSyncResult result = await session.run();
    final Duration? followUp = result.followUp;
    if (result.outcome == BackgroundOutcome.moreWork && followUp != null) {
      await scheduler?.scheduleFollowUp(followUp);
    }
    log.info(
      'background sync finished',
      fields: <String, Object?>{
        'status': result.outcome.name,
        'count': result.acked,
      },
    );
    return result.outcome != BackgroundOutcome.retry;
  } on Object catch (error) {
    log.severe('background task failed: ${error.runtimeType}');
    return false;
  } finally {
    try {
      await session?.close();
    } on Object {
      // nothing to recover
    }
  }
}

typedef _Endpoints = ({
  SyncApi api,
  PullApi? pull,
  ReachabilityProbe probe,
});

/// The seam for real server clients. Only debug builds started with
/// SYNC_DEMO=true get an endpoint (the demo server); everything else
/// returns null and background runs do nothing.
_Endpoints? _endpoints() {
  if (kDebugMode && _demoRequested) {
    final DemoSyncApi demo =
        DemoSyncApi(clock: const SystemClock(), latency: Duration.zero);
    return (api: demo, pull: demo, probe: const DemoReachabilityProbe());
  }
  return null;
}

Future<BackgroundSession?> openProductionSession() async {
  final _Endpoints? endpoints = _endpoints();
  if (endpoints == null) return null;
  final File file = await defaultDatabaseFile();
  final AppDatabase db;
  try {
    db = await openAppDatabase(keyStore: SecureKeyStore(), file: file);
  } on DatabaseKeyLostException {
    return null;
  } on DatabaseUnreadableException {
    return null;
  } on DatabaseEncryptionUnavailableException {
    return null;
  }
  const SystemClock clock = SystemClock();
  final Random random = Random();
  final OutboxStore store = OutboxStore(db: db);
  final PullApi? pullApi = endpoints.pull;
  final BackgroundSyncRunner runner = BackgroundSyncRunner(
    readPower: PlusPowerStatusSource().read,
    policy: const BackgroundSyncPolicy(),
    probe: endpoints.probe,
    drainerFor: (int? maxOps) => OutboxDrainer(
      store: store,
      api: endpoints.api,
      clock: clock,
      random: random,
      maxOpsPerDrain: maxOps,
    ),
    pull: () async {
      if (pullApi == null) return;
      await PullWorker(
        db: db,
        api: pullApi,
        applier: RemoteApplier(db: db, ids: UuidV7Generator()),
      ).pull();
    },
  );
  return BackgroundSession(run: runner.run, close: db.close);
}

@pragma('vm:entry-point')
void backgroundCallbackDispatcher() {
  Workmanager().executeTask((String task, Map<String, dynamic>? inputData) async {
    DartPluginRegistrant.ensureInitialized();
    WidgetsFlutterBinding.ensureInitialized();
    final StreamSubscription<LogRecord> logs = AppLogging.install();
    try {
      return await executeBackgroundTask(
        task: task,
        openSession: openProductionSession,
        scheduler: BackgroundScheduler(
          client: const WorkmanagerClient(),
          dispatcher: backgroundCallbackDispatcher,
        ),
      );
    } finally {
      await logs.cancel();
    }
  });
}
