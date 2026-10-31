import 'dart:async';

import 'package:field_app/app/providers.dart';
import 'package:field_app/data/db/app_database.dart';
import 'package:field_app/data/db/enums.dart';
import 'package:field_app/domain/record_sync_status.dart';
import 'package:field_app/features/sync_status/sync_status_indicator.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// A short size text: bytes, KB or MB.
String formatBytes(int bytes) {
  if (bytes < 1024) return '$bytes B';
  if (bytes < 1024 * 1024) return '${(bytes / 1024).toStringAsFixed(0)} KB';
  return '${(bytes / (1024 * 1024)).toStringAsFixed(1)} MB';
}

/// Maps a photo's upload status onto the shared sync-status look.
RecordSyncState mediaSyncState(MediaAsset asset) {
  switch (asset.status) {
    case MediaStatus.pending:
      return RecordSyncState(
        status: SyncStatus.pending,
        reason: asset.attemptCount > 0 ? asset.lastError : null,
        attemptCount: asset.attemptCount,
      );
    case MediaStatus.uploading:
      return RecordSyncState(
        status: SyncStatus.syncing,
        attemptCount: asset.attemptCount,
      );
    case MediaStatus.uploaded:
      return const RecordSyncState(status: SyncStatus.synced);
    case MediaStatus.failed:
      return RecordSyncState(
        status: SyncStatus.failed,
        reason: asset.lastError ?? defaultFailureReason,
        attemptCount: asset.attemptCount,
      );
  }
}

/// The photos of one record, each with its own upload status.
///
/// Photos are independent of form sync: a photo can fail or wait while
/// the record is already synced. Shows nothing when the record has none.
class MediaAttachmentsSection extends ConsumerWidget {
  const MediaAttachmentsSection({required this.recordId, super.key});
  final String recordId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final List<MediaAsset> assets = ref
        .watch(mediaAssetsProvider(recordId))
        .maybeWhen(
          data: (List<MediaAsset> list) => list,
          orElse: () => const <MediaAsset>[],
        );
    if (assets.isEmpty) return const SizedBox.shrink();
    final ThemeData theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
          child: Semantics(
            header: true,
            child: Text('Photos', style: theme.textTheme.titleSmall),
          ),
        ),
        for (final MediaAsset asset in assets)
          _MediaTile(key: ValueKey<String>(asset.id), asset: asset),
      ],
    );
  }
}

class _MediaTile extends ConsumerWidget {
  const _MediaTile({required this.asset, super.key});
  final MediaAsset asset;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final RecordSyncState state = mediaSyncState(asset);
    return ListTile(
      leading: const Icon(Icons.photo_outlined),
      title: Text('Photo · ${formatBytes(asset.byteSize)}'),
      subtitle: SyncStatusCaption(state: state),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          SyncStatusIndicator(
            state: state,
            onRetry: () => unawaited(ref.read(retryMediaProvider)(asset.id)),
          ),
          IconButton(
            tooltip: 'Remove photo',
            icon: const Icon(Icons.delete_outline),
            onPressed: () => unawaited(ref.read(deleteMediaProvider)(asset.id)),
          ),
        ],
      ),
    );
  }
}
