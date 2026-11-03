import 'dart:async';

import 'package:field_app/core/logging/app_logger.dart';
import 'package:field_app/data/db/app_database.dart';
import 'package:field_app/data/db/enums.dart';
import 'package:field_app/data/location/location_service.dart';
import 'package:field_app/data/remote/pull_api.dart';
import 'package:field_app/data/remote/sync_api.dart';
import 'package:field_app/data/repositories/review_repository.dart';
import 'package:field_app/data/speech/speech_gateway.dart';
import 'package:field_app/domain/dictation.dart';
import 'package:field_app/domain/sync_policy.dart';
import 'package:field_app/features/dictation/dictation_controller.dart';
import 'package:field_app/sync/background_sync.dart';
import 'package:field_app/sync/media_store.dart';
import 'package:field_app/sync/media_uploader.dart';
import 'package:field_app/sync/outbox_drainer.dart';
import 'package:field_app/sync/outbox_store.dart';
import 'package:field_app/sync/pull_worker.dart';
import 'package:field_app/sync/remote_applier.dart';
import 'package:field_app/sync/sync_coordinator.dart';
import 'package:field_app/sync/triggers/outbox_signals.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:logging/logging.dart';

import '../support/fake_pull_api.dart';
import '../support/fake_sync_api.dart';
import '../support/fake_triggers.dart';
import '../support/fakes.dart';
import '../support/media_fakes.dart';
import '../support/speech_fakes.dart';
import '../support/test_env.dart';

final class _FixedLocation implements LocationGateway {
  @override
  Future<bool> isServiceEnabled() async => true;
  @override
  Future<LocationAccess> checkAccess() async => LocationAccess.granted;
  @override
  Future<LocationAccess> requestAccess() async => LocationAccess.granted;
  @override
  Future<DeviceFix> currentPosition({required Duration timeout}) async =>
      (lat: 9.987654, lng: 38.456789, accuracy: 5.0);
  @override
  Future<bool> openAppSettings() async => true;
}

void main() {
  test('LOG CANARY: user data never reaches the log sink', () async {
    final List<String> lines = <String>[];
    final StreamSubscription<LogRecord> logs = AppLogging.install(
      level: Level.ALL,
      sink: lines.add,
    );
    addTearDown(logs.cancel);
    final MediaTestEnv menv = MediaTestEnv.create();
    addTearDown(menv.dispose);
    final TestEnv env = menv.base;
    final FakeServer server = FakeServer();
    final OutboxStore store = OutboxStore(
      db: env.db,
      ids: SequentialIdGenerator(prefix: 'rv'),
    );
    final OutboxDrainer drainer = OutboxDrainer(
      store: store,
      api: server,
      clock: env.clock,
      random: seededRandom(),
    );

    // 1. Local writes full of user data + drains with every outcome.
    final String formId = await env.forms.createForm(
      name: 'CANARY-FORM Zelalem',
      definitionJson: '{"fields":[{"key":"field_1","label":"CANARY-LABEL"}]}',
    );
    final String recordId = await env.records.createRecord(
      formId: formId,
      fields: <String, Object?>{'field_1': 'CANARY-NOTES Zelalem'},
    );
    await env.records.updateRecord(recordId, <String, Object?>{
      'field_1': 'CANARY-EDIT Zelalem',
    });
    server.script
      ..add(const FakeStep.ok())
      ..add(const FakeStep.ok())
      ..add(const FakeStep.reject(422, reason: 'CANARY-REASON Zelalem'));
    await drainer.drain();
    await env.records.createRecord(
      formId: formId,
      fields: <String, Object?>{'field_1': 'CANARY-SECOND Zelalem'},
    );
    server.script.add(const FakeStep.timeoutBeforeApply());
    await drainer.drain();
    env.clock.advance(const Duration(minutes: 5));
    await drainer.drain();

    // 2. Pull with a collision + review resolution + ack conflict.
    final FakePullApi pullApi = FakePullApi();
    final PullWorker worker = PullWorker(
      db: env.db,
      api: pullApi,
      applier: RemoteApplier(
        db: env.db,
        ids: SequentialIdGenerator(prefix: 'c'),
      ),
    );
    await env.records.updateRecord(recordId, <String, Object?>{
      'field_1': 'CANARY-LOCAL-PENDING Zelalem',
    });
    pullApi.pages.add(
      pullPage(<RemoteChange>[
        remoteRecord(
          id: recordId,
          version: 5,
          ts: 50,
          fields: <String, Object?>{'field_1': 'CANARY-REMOTE Zelalem'},
          device: 'dev-x',
          user: 'user-x',
        ),
      ], next: 'c1'),
    );
    await worker.pull();
    final ReviewRepository reviews = ReviewRepository(
      db: env.db,
      writer: env.writer,
      clock: env.clock,
      ids: SequentialIdGenerator(prefix: 'h'),
    );
    final ManualReviewItem item =
        (await env.db.select(env.db.manualReviewItems).get()).first;
    await reviews.resolve(item.id, ReviewResolution.keptLocal);
    final OutboxOp last = (await env.outbox()).last;
    await store.applyAck(
      last,
      PushAck(
        serverVersion: 9,
        serverTs: serverTime(60),
        conflicts: <FieldConflict>[
          FieldConflict(
            fieldName: 'field_1',
            remoteValue: 'CANARY-ACKREMOTE Zelalem',
            remoteServerTs: serverTime(55),
            remoteDeviceId: 'dev-y',
            remoteUserId: 'user-y',
          ),
        ],
      ),
    );

    // 3. Media upload rejected with user text in the reason.
    await menv.attach(recordId);
    final FakeMediaApi mediaApi = FakeMediaApi();
    mediaApi.script.add(
      const MediaFakeStep.reject(422, reason: 'CANARY-MEDIA Zelalem'),
    );
    await MediaUploader(
      store: MediaStore(db: env.db, clock: env.clock),
      api: mediaApi,
      files: menv.files,
      clock: env.clock,
      random: seededRandom(),
    ).drain();

    // 4. Dictation: transcript then failure.
    final FakeSpeechGateway speech = FakeSpeechGateway();
    final DictationController dictation = DictationController(gateway: speech);
    await dictation.start();
    await pumpEventQueue();
    speech.emit(const SpeechHeard('CANARY-SPOKEN Zelalem', isFinal: true));
    await pumpEventQueue();
    dictation.reset();
    await dictation.start();
    await pumpEventQueue();
    speech.emit(const SpeechFailed(SpeechFailureKind.unknown));
    await pumpEventQueue();
    dictation.dispose();

    // 5. Location: distinctive coordinates.
    final LocationResult fix = await LocationService(_FixedLocation())
        .current();
    expect(fix, isA<LocationFix>());

    // 6. Coordinator + background run.
    final FakeConnectivity connectivity = FakeConnectivity();
    final StreamController<void> signals = StreamController<void>.broadcast();
    final SyncCoordinator coordinator = SyncCoordinator(
      drainer: drainer,
      connectivity: connectivity,
      probe: FakeProbe(),
      scheduler: ManualScheduler(env.clock),
      clock: env.clock,
      random: seededRandom(3),
      hasPendingWork: () => outboxHasPendingWork(env.db),
      writeSignals: signals.stream,
      pull: () async {
        await worker.pull();
      },
    );
    await coordinator.requestSync(SyncReason.manual);
    await coordinator.dispose();
    await connectivity.close();
    await signals.close();
    await BackgroundSyncRunner(
      readPower: () async => const PowerSnapshot(
        network: NetworkKind.wifi,
        charging: false,
        batteryPercent: 80,
      ),
      policy: const BackgroundSyncPolicy(),
      probe: FakeProbe(),
      drainerFor: (int? maxOps) => OutboxDrainer(
        store: store,
        api: server,
        clock: env.clock,
        random: seededRandom(),
        maxOpsPerDrain: maxOps,
      ),
      pull: () async {
        await worker.pull();
      },
    ).run();

    // The logs must be real (so this test cannot pass vacuously)...
    final String all = lines.join('\n');
    for (final String expected in <String>[
      'op acknowledged',
      'op dead-lettered',
      'op will be retried',
      'pull finished',
      'photo rejected',
      'dictation draft ready',
      'dictation failed',
      'background sync decision',
    ]) {
      expect(
        all,
        contains(expected),
        reason: 'expected a "$expected" log line',
      );
    }
    // ...and must contain none of the user's data.
    final String lower = all.toLowerCase();
    for (final String secret in <String>[
      'canary-',
      'zelalem',
      '9.987654',
      '38.456789',
    ]) {
      expect(
        lower,
        isNot(contains(secret)),
        reason: 'leaked "$secret" into logs',
      );
    }
  });
}
