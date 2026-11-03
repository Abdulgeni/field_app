import 'package:field_app/sync/background_scheduler.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/background_fakes.dart';

void main() {
  late FakeBackgroundClient client;
  late BackgroundScheduler scheduler;

  setUp(() {
    client = FakeBackgroundClient();
    scheduler = BackgroundScheduler(client: client, dispatcher: fakeDispatcher);
  });

  test(
    'ensureScheduled initialises once and registers the periodic task',
    () async {
      final bool ok = await scheduler.ensureScheduled();
      expect(ok, isTrue);
      expect(client.initializations, hasLength(1));
      expect(client.initializations.single, same(fakeDispatcher));
      final periodic = client.periodic.single;
      expect(periodic.unique, periodicUniqueName);
      expect(periodic.task, periodicTaskName);
      expect(periodic.frequency, const Duration(minutes: 30));
      expect(periodic.network, isTrue);
      expect(periodic.battery, isTrue);
    },
  );

  test('calling it again does not initialise again', () async {
    await scheduler.ensureScheduled();
    await scheduler.ensureScheduled();
    expect(client.initializations, hasLength(1));
    expect(client.periodic, hasLength(2));
    expect(client.periodic.map((p) => p.unique).toSet(), hasLength(1));
  });

  test(
    'a follow-up uses its own unique name and the requested delay',
    () async {
      final bool ok = await scheduler.scheduleFollowUp(
        const Duration(minutes: 15),
      );
      expect(ok, isTrue);
      final oneOff = client.oneOffs.single;
      expect(oneOff.unique, followUpUniqueName);
      expect(oneOff.task, followUpTaskName);
      expect(oneOff.delay, const Duration(minutes: 15));
      expect(followUpUniqueName, isNot(periodicUniqueName));
    },
  );

  test('a follow-up is never requested sooner than the minimum', () async {
    await scheduler.scheduleFollowUp(const Duration(seconds: 5));
    await scheduler.scheduleFollowUp(Duration.zero);
    expect(client.oneOffs.map((o) => o.delay).toSet(), <Duration>{
      const Duration(minutes: 1),
    });
  });

  test('platform errors are swallowed and reported as false', () async {
    client.failure = StateError('not configured');
    expect(await scheduler.ensureScheduled(), isFalse);
    expect(
      await scheduler.scheduleFollowUp(const Duration(minutes: 5)),
      isFalse,
    );
    expect(await scheduler.cancelAll(), isFalse);
  });

  test('a failed initialisation is retried on the next call', () async {
    client.failure = StateError('not ready');
    expect(await scheduler.ensureScheduled(), isFalse);
    client.failure = null;
    expect(await scheduler.ensureScheduled(), isTrue);
    expect(client.initializations, hasLength(1));
    expect(client.periodic, hasLength(1));
  });

  test('cancelAll is delegated', () async {
    expect(await scheduler.cancelAll(), isTrue);
    expect(client.cancelAllCalls, 1);
  });
}
