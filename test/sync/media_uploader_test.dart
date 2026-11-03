import 'dart:async';
import 'dart:io';

import 'package:field_app/data/db/app_database.dart';
import 'package:field_app/data/db/enums.dart';
import 'package:field_app/sync/backoff.dart';
import 'package:field_app/sync/media_store.dart';
import 'package:field_app/sync/media_uploader.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/fake_sync_api.dart';
import '../support/media_fakes.dart';

void main() {
  const BackoffPolicy policy = BackoffPolicy();
  late MediaTestEnv env;
  late FakeMediaApi api;
  late MediaUploader uploader;

  MediaUploader build({int? maxPerDrain}) {
    return MediaUploader(
      store: MediaStore(db: env.db, clock: env.base.clock),
      api: api,
      files: env.files,
      clock: env.base.clock,
      random: seededRandom(),
      maxPerDrain: maxPerDrain,
    );
  }

  setUp(() {
    env = MediaTestEnv.create();
    api = FakeMediaApi();
    uploader = build();
  });
  tearDown(() => env.dispose());

  test(
    'uploads in order, records the server id, removes the local file',
    () async {
      final String record = await env.newRecord();
      final String first = await env.attach(record);
      env.base.clock.advance(const Duration(minutes: 1));
      final String second = await env.attach(record);
      final String firstPath = (await env.asset(first)).localPath;
      final MediaSummary summary = await uploader.drain();
      expect(summary.uploaded, 2);
      expect(summary.stop, MediaStop.queueEmpty);
      expect(api.uploadLog, [first, second]);
      final MediaAsset row = await env.asset(first);
      expect(row.status, MediaStatus.uploaded);
      expect(File(firstPath).existsSync(), isFalse);
    },
  );

  test('a photo waits for its record to be acked without failing', () async {
    final String record = await env.newRecord(acked: false);
    final String id = await env.attach(record);
    final MediaSummary waiting = await uploader.drain();
    expect(waiting.uploaded, 0);
    expect(api.uploadLog, isEmpty);
    expect((await env.asset(id)).attemptCount, 0);
    await env.ack(record);
    expect((await uploader.drain()).uploaded, 1);
  });

  test(
    'a permanent rejection fails that photo, later ones still upload',
    () async {
      final String record = await env.newRecord();
      final String bad = await env.attach(record);
      env.base.clock.advance(const Duration(minutes: 1));
      final String good = await env.attach(record);
      api.script.add(const MediaFakeStep.reject(422, reason: 'bad image'));
      final MediaSummary summary = await uploader.drain();
      expect(summary.failed, 1);
      expect(summary.uploaded, 1);
      expect((await env.asset(bad)).status, MediaStatus.failed);
      expect((await env.asset(good)).status, MediaStatus.uploaded);
    },
  );

  test('a retryable failure retries later with the same media id', () async {
    final String record = await env.newRecord();
    final String flaky = await env.attach(record);
    api.script.add(const MediaFakeStep.retryLater(503));
    final MediaSummary first = await uploader.drain();
    expect(first.retriesScheduled, 1);
    expect((await env.asset(flaky)).status, MediaStatus.pending);
    env.base.clock.advance(policy.maxDelay + const Duration(seconds: 1));
    await uploader.drain();
    expect(api.stored, hasLength(1));
    expect((await env.asset(flaky)).status, MediaStatus.uploaded);
  });

  test('concurrent drains coalesce into one loop', () async {
    final String record = await env.newRecord();
    await env.attach(record);
    final Completer<void> gate = Completer<void>();
    api.gate = gate;
    final List<Future<MediaSummary>> calls = <Future<MediaSummary>>[
      for (int i = 0; i < 4; i++) uploader.drain(),
    ];
    await pumpUntil(() => api.uploadLog.isNotEmpty);
    gate.complete();
    await Future.wait(calls);
    expect(uploader.loopsStarted, 1);
    expect(api.maxConcurrent, 1);
  });

  test(
    'first drain of a process resets uploading assets and uploads once',
    () async {
      final String record = await env.newRecord();
      final String id = await env.attach(record);
      await MediaStore(
        db: env.db,
        clock: env.base.clock,
      ).markUploading(await env.asset(id));
      final MediaSummary summary = await build().drain();
      expect(summary.uploaded, 1);
      expect(api.stored, hasLength(1));
    },
  );

  test('a missing local file fails the photo permanently', () async {
    final String record = await env.newRecord();
    final String id = await env.attach(record);
    File((await env.asset(id)).localPath).deleteSync();
    final MediaSummary summary = await uploader.drain();
    expect(summary.failed, 1);
    final MediaAsset row = await env.asset(id);
    expect(row.status, MediaStatus.failed);
    expect(row.lastError, 'The photo file is missing');
  });

  test('maxPerDrain limits one loop; the rest uploads next time', () async {
    final String record = await env.newRecord();
    for (int i = 0; i < 3; i++) {
      await env.attach(record);
      env.base.clock.advance(const Duration(minutes: 1));
    }
    final MediaUploader chunked = build(maxPerDrain: 2);
    final MediaSummary first = await chunked.drain();
    final MediaSummary second = await chunked.drain();
    expect(first.uploaded, 2);
    expect(first.stop, MediaStop.limitReached);
    expect(second.uploaded, 1);
    expect(second.stop, MediaStop.queueEmpty);
  });
}
