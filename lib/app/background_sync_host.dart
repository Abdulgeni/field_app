import 'dart:async';

import 'package:field_app/app/background_providers.dart';
import 'package:field_app/app/providers.dart';
import 'package:field_app/sync/triggers/sync_lifecycle_observer.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Registers the recurring background sync and refreshes the UI
/// after the app returns from the background.
class BackgroundSyncHost extends ConsumerStatefulWidget {
  const BackgroundSyncHost({required this.child, super.key});
  final Widget child;

  @override
  ConsumerState<BackgroundSyncHost> createState() => _BackgroundSyncHostState();
}

class _BackgroundSyncHostState extends ConsumerState<BackgroundSyncHost> {
  SyncLifecycleObserver? _observer;

  @override
  void initState() {
    super.initState();
    if (ref.read(syncControllerProvider) == null) return;
    unawaited(ref.read(backgroundSchedulerProvider).ensureScheduled());
    final void Function() refresh = ref.read(notifyExternalChangesProvider);
    _observer = SyncLifecycleObserver(onResume: refresh)..attach();
  }

  @override
  void dispose() {
    _observer?.detach();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
