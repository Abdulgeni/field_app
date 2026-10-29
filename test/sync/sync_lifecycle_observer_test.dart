import 'package:field_app/sync/triggers/sync_lifecycle_observer.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('only resumed triggers callback', () {
    int calls = 0;
    final SyncLifecycleObserver obs = SyncLifecycleObserver(
      onResume: () => calls++,
    );
    for (final AppLifecycleState s in AppLifecycleState.values) {
      obs.didChangeAppLifecycleState(s);
    }
    expect(calls, 1);
  });
}
