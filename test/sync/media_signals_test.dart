import 'dart:async';

import 'package:field_app/sync/triggers/media_signals.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/media_fakes.dart';

void main() {
  test('attaching a photo emits a media insert signal', () async {
    final MediaTestEnv env = MediaTestEnv.create();
    addTearDown(env.dispose);
    final String record = await env.newRecord();
    int signals = 0;
    final StreamSubscription<void> sub = mediaInsertSignals(env.db)
        .listen((_) => signals++);
    await pumpEventQueue();
    await env.attach(record);
    await pumpEventQueue();
    await sub.cancel();
    expect(signals, greaterThanOrEqualTo(1));
  });

  test('mergeSignals forwards events from every source', () async {
    final StreamController<void> a = StreamController<void>.broadcast();
    final StreamController<void> b = StreamController<void>.broadcast();
    addTearDown(a.close);
    addTearDown(b.close);
    int count = 0;
    final StreamSubscription<void> sub = mergeSignals(<Stream<void>>[
      a.stream,
      b.stream,
    ]).listen((_) => count++);
    await pumpEventQueue();
    a.add(null);
    b.add(null);
    a.add(null);
    await pumpEventQueue();
    await sub.cancel();
    expect(count, 3);
  });
}
