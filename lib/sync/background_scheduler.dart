// ignore_for_file: prefer_initializing_formals
import 'package:field_app/core/logging/app_logger.dart';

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

/// Stub client used while workmanager is disabled on this Flutter SDK.
///
/// Background sync is a documented known deviation in STATE.md: no
/// workmanager release is compatible with Flutter 3.47.x (0.5.x fails
/// to compile on Flutter's modern PluginBinding API; 0.9.x has a
/// federated-package class-name mismatch in its generated registrant).
/// All methods are no-ops so the rest of the app compiles and runs.
final class WorkmanagerClient implements BackgroundTaskClient {
  const WorkmanagerClient();

  @override
  Future<void> initialize(void Function() dispatcher) async {}

  @override
  Future<void> registerPeriodic({
    required String uniqueName,
    required String taskName,
    required Duration frequency,
    required bool requiresNetwork,
    required bool requiresBatteryNotLow,
  }) async {}

  @override
  Future<void> registerOneOff({
    required String uniqueName,
    required String taskName,
    required Duration initialDelay,
    required bool requiresNetwork,
    required bool requiresBatteryNotLow,
  }) async {}

  @override
  Future<void> cancelAll() async {}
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
