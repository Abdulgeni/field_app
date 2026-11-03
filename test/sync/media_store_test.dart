import 'package:field_app/data/db/enums.dart';
import 'package:field_app/data/db/app_database.dart';
import 'package:field_app/sync/media_store.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/media_fakes.dart';

void main() {
  late MediaTestEnv env;
  late MediaStore store;

  setUp(() {
    env = MediaTestEnv.create();
    store = MediaStore(db: env.db, clock: env.base.clock);
  });
  tearDown(() => env.dispose());

  DateTime now() => env.base.clock.now();

  test('pickNext returns the oldest eligible asset first', () async {
    final String record = await env.newRecord();
    final String first = await env.attach(record);
    env.base.clock.advance(const Duration(minutes: 1));
    await env.attach(record);
    final MediaPick pick = await store.pickNext(now());
    expect(pick.asset?.id, first);
  });

  test(
    'an unacked record makes its photos ineligible, not a failure',
    () async {
      final String record = await env.newRecord(acked: false);
      await env.attach(record);
      final MediaPick pick = await store.pickNext(now());
      expect(pick.asset, isNull);
      expect(await store.hasUploadableWork(), isFalse);
      await env.ack(record);
      expect((await store.pickNext(now())).asset, isNotNull);
    },
  );

  test('deleted records and removed assets are ineligible', () async {
    final String gone = await env.newRecord();
    await env.attach(gone);
    await env.base.records.deleteRecord(gone);
    final String live = await env.newRecord();
    final String removed = await env.attach(live);
    await env.repo.deleteAsset(removed);
    expect((await store.pickNext(now())).asset, isNull);
  });

  test('waiting assets are skipped and reported as the next wake', () async {
    final String record = await env.newRecord();
    final String waiting = await env.attach(record);
    final DateTime due = now().add(const Duration(minutes: 5));
    await store.scheduleRetry(
      await env.asset(waiting),
      nextAttemptAt: due,
      reason: 'HTTP 503',
    );
    final MediaPick pick = await store.pickNext(now());
    expect(pick.asset, isNull);
    expect(pick.nextWake, due);
    env.base.clock.advance(const Duration(minutes: 5));
    expect((await store.pickNext(now())).asset?.id, waiting);
  });

  test('markUploading claims once and counts the attempt', () async {
    final String record = await env.newRecord();
    final String id = await env.attach(record);
    final MediaAsset asset = await env.asset(id);
    final bool first = await store.markUploading(asset);
    final bool second = await store.markUploading(asset);
    final MediaAsset row = await env.asset(id);
    expect(first, isTrue);
    expect(second, isFalse);
    expect(row.status, MediaStatus.uploading);
    expect(row.attemptCount, 1);
  });

  test('markUploaded stores the server id and clears retry state', () async {
    final String record = await env.newRecord();
    final String id = await env.attach(record);
    await store.markUploaded(await env.asset(id), 'srv-1');
    final MediaAsset row = await env.asset(id);
    expect(row.status, MediaStatus.uploaded);
    expect(row.serverMediaId, 'srv-1');
    expect(row.lastError, isNull);
  });

  test('recoverUploading resets only uploading assets', () async {
    final String record = await env.newRecord();
    final String uploading = await env.attach(record);
    final String failed = await env.attach(record);
    await store.markUploading(await env.asset(uploading));
    await store.markFailed(await env.asset(failed), 'poison');
    expect(await store.recoverUploading(), 1);
    expect((await env.asset(uploading)).status, MediaStatus.pending);
    expect((await env.asset(failed)).status, MediaStatus.failed);
  });
}
