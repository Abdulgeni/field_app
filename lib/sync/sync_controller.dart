import 'package:field_app/sync/sync_coordinator.dart';

abstract interface class SyncController {
  Future<void> start();
  Future<void> requestSync(SyncReason reason);
  Future<void> dispose();
}

final class CoordinatorSyncController implements SyncController {
  CoordinatorSyncController(this._coordinator);
  final SyncCoordinator _coordinator;

  @override
  Future<void> start() => _coordinator.start();
  @override
  Future<void> requestSync(SyncReason reason) =>
      _coordinator.requestSync(reason);
  @override
  Future<void> dispose() => _coordinator.dispose();
}
