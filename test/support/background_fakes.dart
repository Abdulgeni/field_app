import 'package:field_app/data/power/power_status.dart';
import 'package:field_app/domain/sync_policy.dart';
import 'package:field_app/sync/background_scheduler.dart';

final class FakeBackgroundClient implements BackgroundTaskClient {
  final List<void Function()> initializations = <void Function()>[];
  final List<
    ({
      String unique,
      String task,
      Duration frequency,
      bool network,
      bool battery,
    })
  >
  periodic =
      <
        ({
          String unique,
          String task,
          Duration frequency,
          bool network,
          bool battery,
        })
      >[];
  final List<({String unique, String task, Duration delay})> oneOffs =
      <({String unique, String task, Duration delay})>[];
  int cancelAllCalls = 0;
  Object? failure;

  void _maybeFail() {
    final Object? error = failure;
    if (error != null) throw error;
  }

  @override
  Future<void> initialize(void Function() dispatcher) async {
    _maybeFail();
    initializations.add(dispatcher);
  }

  @override
  Future<void> registerPeriodic({
    required String uniqueName,
    required String taskName,
    required Duration frequency,
    required bool requiresNetwork,
    required bool requiresBatteryNotLow,
  }) async {
    _maybeFail();
    periodic.add((
      unique: uniqueName,
      task: taskName,
      frequency: frequency,
      network: requiresNetwork,
      battery: requiresBatteryNotLow,
    ));
  }

  @override
  Future<void> registerOneOff({
    required String uniqueName,
    required String taskName,
    required Duration initialDelay,
    required bool requiresNetwork,
    required bool requiresBatteryNotLow,
  }) async {
    _maybeFail();
    oneOffs.add((unique: uniqueName, task: taskName, delay: initialDelay));
  }

  @override
  Future<void> cancelAll() async {
    _maybeFail();
    cancelAllCalls++;
  }
}

final class FakePowerSource implements PowerStatusSource {
  FakePowerSource(this.snapshot);
  PowerSnapshot snapshot;
  Object? failure;

  @override
  Future<PowerSnapshot> read() async {
    final Object? error = failure;
    if (error != null) throw error;
    return snapshot;
  }
}

void fakeDispatcher() {}
