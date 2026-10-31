// ignore_for_file: prefer_initializing_formals
import 'package:field_app/core/logging/app_logger.dart';
import 'package:workmanager/workmanager.dart';

const String periodicUniqueName = 'field_app.sync.periodic';
const String periodicTaskName = 'field_app.sync.periodic.task';
const String followUpUniqueName = 'field_app.sync.followup';
const String followUpTaskName = 'field_app.sync.followup.task';

abstract interface class BackgroundTaskClient {
  Future<void> initialize(void Function() dispatcher);
  Future<void> registerPeriodic({
    required String uniqueName,
    required String taskName,
    required Duration frequency,
    required bool requiresNetwork,
    required bool requiresBatteryNotLow,
  });
  Future<void> registerOneOff({
    required String uniqueName,
    required String taskName,
    required Duration initialDelay,
    required bool requiresNetwork,
    required bool requiresBatteryNotLow,
  });
  Future<void> cancelAll();
}

final class WorkmanagerClient implements BackgroundTaskClient {
  const WorkmanagerClient();

  Constraints _constraints(bool network, bool batteryNotLow) => Constraints(
        networkType: network ? NetworkType.connected : NetworkType.notRequired,
        requiresBatteryNotLow: batteryNotLow,
      );

  @override
  Future<void> initialize(void Function() dispatcher) =>
      Workmanager().initialize(dispatcher);

  @override
  Future<void> registerPeriodic({
    required String uniqueName,
    required String taskName,
    required Duration frequency,
    required bool requiresNetwork,
    required bool requiresBatteryNotLow,
  }) {
    return Workmanager().registerPeriodicTask(
      uniqueName,
      taskName,
      frequency: frequency,
      constraints: _constraints(requiresNetwork, requiresBatteryNotLow),
    );
  }

  @override
  Future<void> registerOneOff({
    required String uniqueName,
    required String taskName,
    required Duration initialDelay,
    required bool requiresNetwork,
    required bool requiresBatteryNotLow,
  }) {
    return Workmanager().registerOneOffTask(
      uniqueName,
      taskName,
      initialDelay: initialDelay,
      constraints: _constraints(requiresNetwork, requiresBatteryNotLow),
    );
  }

  @override
  Future<void> cancelAll() => Workmanager().cancelAll();
}

final class BackgroundScheduler {
  BackgroundScheduler({
    required BackgroundTaskClient client,
    required void Function() dispatcher,
    this.periodicInterval = const Duration(minutes: 30),
    this.minimumFollowUp = const Duration(minutes: 1),
  })  : _client = client,
        _dispatcher = dispatcher;

  final Duration periodicInterval;
  final Duration minimumFollowUp;
  final BackgroundTaskClient _client;
  final void Function() _dispatcher;
  final AppLogger _log = AppLogger('sync.background');
  bool _initialized = false;

  Future<bool> ensureScheduled() async {
    try {
      if (!_initialized) {
        await _client.initialize(_dispatcher);
        _initialized = true;
      }
      await _client.registerPeriodic(
        uniqueName: periodicUniqueName,
        taskName: periodicTaskName,
        frequency: periodicInterval,
        requiresNetwork: true,
        requiresBatteryNotLow: true,
      );
      return true;
    } on Object catch (error) {
      _log.warning('background scheduling failed: ${error.runtimeType}');
      return false;
    }
  }

  Future<bool> scheduleFollowUp(Duration delay) async {
    final Duration safe = delay < minimumFollowUp ? minimumFollowUp : delay;
    try {
      await _client.registerOneOff(
        uniqueName: followUpUniqueName,
        taskName: followUpTaskName,
        initialDelay: safe,
        requiresNetwork: true,
        requiresBatteryNotLow: true,
      );
      return true;
    } on Object catch (error) {
      _log.warning('follow-up scheduling failed: ${error.runtimeType}');
      return false;
    }
  }

  Future<bool> cancelAll() async {
    try {
      await _client.cancelAll();
      return true;
    } on Object catch (error) {
      _log.warning('cancelling background work failed: ${error.runtimeType}');
      return false;
    }
  }
}
