import 'dart:async';

import 'package:field_app/app/providers.dart';
import 'package:field_app/core/logging/app_logger.dart';
import 'package:field_app/sync/sync_controller.dart';
import 'package:field_app/sync/sync_coordinator.dart';
import 'package:field_app/sync/triggers/sync_lifecycle_observer.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Runs the sync engine for as long as the app UI is alive.
class SyncHost extends ConsumerStatefulWidget {
  const SyncHost({required this.child, super.key});
  final Widget child;

  @override
  ConsumerState<SyncHost> createState() => _SyncHostState();
}

class _SyncHostState extends ConsumerState<SyncHost> {
  SyncLifecycleObserver? _observer;

  @override
  void initState() {
    super.initState();
    final SyncController? controller = ref.read(syncControllerProvider);
    if (controller == null) return;
    _observer = SyncLifecycleObserver(
      onResume: () => unawaited(controller.requestSync(SyncReason.resume)),
    )..attach();
    unawaited(_start(controller));
  }

  Future<void> _start(SyncController controller) async {
    try {
      await controller.start();
    } on Object catch (error) {
      AppLogger('sync').severe('sync start failed: ${error.runtimeType}');
    }
  }

  @override
  void dispose() {
    _observer?.detach();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
