import 'package:field_app/domain/sync_policy.dart';
import 'package:field_app/sync/background_scheduler.dart';
import 'package:field_app/sync/background_sync.dart';
import 'package:field_app/sync/background_tasks.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/background_fakes.dart';

void main() {
  late FakeBackgroundClient client;
  late BackgroundScheduler scheduler;
  late int opened;
  late int closed;

  const SyncDecision full = SyncDecision(
    SyncDecisionKind.fullDrain,
    DecisionReason.charging,
  );

  setUp(() {
    client = FakeBackgroundClient();
    scheduler = BackgroundScheduler(client: client, dispatcher: fakeDispatcher);
    opened = 0;
    closed = 0;
  });

  Future<bool> execute(
    Future<BackgroundSyncResult> Function() run, {
    String task = periodicTaskName,
    Object? openFailure,
    Object? closeFailure,
  }) {
    return executeBackgroundTask(
      task: task,
      scheduler: scheduler,
      openSession: () async {
        opened++;
        if (openFailure != null) throw openFailure;
        return BackgroundSession(
          run: run,
          close: () async {
            closed++;
            if (closeFailure != null) throw closeFailure;
          },
        );
      },
    );
  }

  Future<BackgroundSyncResult> result(
    BackgroundOutcome outcome, {
    Duration? followUp,
  }) async {
    return BackgroundSyncResult(
      outcome: outcome,
      decision: full,
      followUp: followUp,
    );
  }

  test('an unknown task name finishes without opening anything', () async {
    final bool ok = await execute(
      () => result(BackgroundOutcome.done),
      task: 'other',
    );
    expect(ok, isTrue);
    expect(opened, 0);
  });

  test('both of the app\'s task names are handled', () async {
    expect(await execute(() => result(BackgroundOutcome.done)), isTrue);
    expect(
      await execute(
        () => result(BackgroundOutcome.done),
        task: followUpTaskName,
      ),
      isTrue,
    );
    expect(opened, 2);
  });

  test('no session finishes without retry', () async {
    final bool ok = await executeBackgroundTask(
      task: periodicTaskName,
      scheduler: scheduler,
      openSession: () async => null,
    );
    expect(ok, isTrue);
  });

  test(
    'a finished run returns true, schedules nothing, closes the session',
    () async {
      final bool ok = await execute(() => result(BackgroundOutcome.done));
      expect(ok, isTrue);
      expect(client.oneOffs, isEmpty);
      expect(closed, 1);
    },
  );

  test('a deferred run returns true without a follow-up', () async {
    final bool ok = await execute(() => result(BackgroundOutcome.deferred));
    expect(ok, isTrue);
    expect(client.oneOffs, isEmpty);
  });

  test('more work schedules the follow-up and returns true', () async {
    final bool ok = await execute(
      () => result(
        BackgroundOutcome.moreWork,
        followUp: const Duration(minutes: 15),
      ),
    );
    expect(ok, isTrue);
    expect(client.oneOffs.single.delay, const Duration(minutes: 15));
  });

  test('a run that needs retry returns false and schedules nothing', () async {
    final bool ok = await execute(() => result(BackgroundOutcome.retry));
    expect(ok, isFalse);
    expect(client.oneOffs, isEmpty);
  });

  test(
    'an exception in the run returns false and still closes the session',
    () async {
      final bool ok = await execute(() => throw StateError('boom'));
      expect(ok, isFalse);
      expect(closed, 1);
    },
  );

  test('an exception while opening returns false and never throws', () async {
    final bool ok = await execute(
      () => result(BackgroundOutcome.done),
      openFailure: StateError('no db'),
    );
    expect(ok, isFalse);
    expect(closed, 0);
  });

  test('a failure while closing does not change the result', () async {
    final bool ok = await execute(
      () => result(BackgroundOutcome.done),
      closeFailure: StateError('close failed'),
    );
    expect(ok, isTrue);
    expect(closed, 1);
  });
}
