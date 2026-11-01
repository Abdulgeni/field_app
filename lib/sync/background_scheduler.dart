import 'dart:async';

/// Stub scheduler used while the workmanager plugin is disabled.
///
/// Background sync is unavailable until a workmanager release that is
/// compatible with the current Flutter SDK exists. All methods are no-ops
/// so the rest of the app compiles and runs. Documented in STATE.md.
final class BackgroundScheduler {
  /// Creates the stub.
  const BackgroundScheduler();

  /// No-op initialization.
  Future<void> initialize() async {}

  /// No-op periodic registration.
  Future<void> registerPeriodic({
    required Duration frequency,
    bool network = true,
  }) async {}

  /// No-op one-off registration.
  Future<void> registerOneOff({
    required Duration delay,
    bool network = true,
  }) async {}

  /// No-op cancel.
  Future<void> cancelAll() async {}
}
