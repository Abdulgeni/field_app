import 'package:field_app/domain/record_sync_status.dart';
import 'package:flutter/material.dart';

/// Per-record sync status: pending dot, syncing ring, synced check,
/// or a failed chip that retries.
class SyncStatusIndicator extends StatelessWidget {
  const SyncStatusIndicator({
    required this.state,
    required this.onRetry,
    super.key,
  });

  static const Key boxKey = Key('sync-status-box');

  final RecordSyncState state;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final Widget content = switch (state.status) {
      SyncStatus.pending => Semantics(
        label: 'Waiting to sync',
        excludeSemantics: true,
        child: Tooltip(
          message: 'Waiting to sync',
          excludeFromSemantics: true,
          child: Container(
            width: 10,
            height: 10,
            decoration: BoxDecoration(
              color: scheme.outline,
              shape: BoxShape.circle,
            ),
          ),
        ),
      ),
      SyncStatus.syncing => const SizedBox(
        width: 20,
        height: 20,
        child: CircularProgressIndicator(
          strokeWidth: 2.5,
          semanticsLabel: 'Syncing',
        ),
      ),
      SyncStatus.synced => Icon(
        Icons.check_circle_outline,
        size: 22,
        color: scheme.primary,
        semanticLabel: 'Synced',
      ),
      SyncStatus.failed => _FailedChip(state: state, onRetry: onRetry),
    };
    return ConstrainedBox(
      key: boxKey,
      constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
      child: Center(
        child: AnimatedSwitcher(
          duration: const Duration(milliseconds: 280),
          transitionBuilder: (Widget child, Animation<double> animation) {
            return FadeTransition(
              opacity: animation,
              child: ScaleTransition(
                scale: CurvedAnimation(
                  parent: animation,
                  curve: Curves.easeOutBack,
                ),
                child: child,
              ),
            );
          },
          child: KeyedSubtree(
            key: ValueKey<SyncStatus>(state.status),
            child: content,
          ),
        ),
      ),
    );
  }
}

class _FailedChip extends StatelessWidget {
  const _FailedChip({required this.state, required this.onRetry});
  final RecordSyncState state;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final String? reason = state.reason;
    final String label = reason == null
        ? 'Sync failed. Retry'
        : 'Sync failed: $reason. Retry';
    return Semantics(
      button: true,
      label: label,
      excludeSemantics: true,
      onTap: onRetry,
      child: ActionChip(
        avatar: Icon(Icons.refresh, size: 18, color: scheme.onErrorContainer),
        label: const Text('Retry'),
        labelStyle: TextStyle(color: scheme.onErrorContainer),
        backgroundColor: scheme.errorContainer,
        tooltip: reason,
        onPressed: onRetry,
      ),
    );
  }
}

class SyncStatusCaption extends StatelessWidget {
  const SyncStatusCaption({required this.state, super.key});
  final RecordSyncState state;

  @override
  Widget build(BuildContext context) {
    final String? reason = state.reason;
    final String? text = switch (state.status) {
      SyncStatus.failed =>
        reason == null ? "Couldn't sync" : "Couldn't sync: $reason",
      SyncStatus.pending when reason != null => 'Will retry: $reason',
      _ => null,
    };
    if (text == null) return const SizedBox.shrink();
    final ThemeData theme = Theme.of(context);
    final Color color = state.status == SyncStatus.failed
        ? theme.colorScheme.error
        : theme.colorScheme.onSurfaceVariant;
    return Text(
      text,
      maxLines: 2,
      overflow: TextOverflow.ellipsis,
      style: theme.textTheme.bodySmall?.copyWith(color: color),
    );
  }
}
