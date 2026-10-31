import 'package:field_app/app/providers.dart';
import 'package:field_app/data/db/app_database.dart';
import 'package:field_app/features/common/skeleton.dart';
import 'package:field_app/features/review/field_name_text.dart';
import 'package:field_app/features/review/review_text.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Every value that lost a conflict, kept forever.
class ConflictHistoryPage extends ConsumerWidget {
  const ConflictHistoryPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AsyncValue<List<ConflictHistory>> history = ref.watch(
      conflictHistoryProvider,
    );
    return Scaffold(
      appBar: AppBar(title: const Text('Conflict history')),
      body: history.when(
        loading: () => const SkeletonList(count: 4),
        error: (Object error, StackTrace stack) => const EmptyState(
          icon: Icons.error_outline,
          title: "Couldn't load the history",
          message: 'Go back and try again.',
        ),
        data: (List<ConflictHistory> rows) {
          if (rows.isEmpty) {
            return const EmptyState(
              icon: Icons.history,
              title: 'No conflicts so far',
              message:
                  'Replaced values are kept here, so nothing is ever '
                  'lost.',
            );
          }
          return ListView.separated(
            itemCount: rows.length,
            separatorBuilder: (BuildContext context, int index) =>
                const Divider(height: 1),
            itemBuilder: (BuildContext context, int index) =>
                _HistoryTile(row: rows[index]),
          );
        },
      ),
    );
  }
}

class _HistoryTile extends ConsumerWidget {
  const _HistoryTile({required this.row});

  final ConflictHistory row;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ThemeData theme = Theme.of(context);
    final String thisDevice = ref.watch(deviceIdProvider);
    final DateTime local = row.recordedAt.toLocal();
    final MaterialLocalizations loc = MaterialLocalizations.of(context);
    final String when =
        '${loc.formatShortDate(local)} '
        '${loc.formatTimeOfDay(TimeOfDay.fromDateTime(local))}';
    final String who = describeParty(
      deviceId: row.losingDeviceId,
      userId: row.losingUserId,
      thisDeviceId: thisDevice,
    );
    return ListTile(
      minVerticalPadding: 12,
      title: FieldNameText(
        entityType: row.entityType,
        entityId: row.entityId,
        fieldKey: row.fieldName,
        style: theme.textTheme.titleSmall,
      ),
      subtitle: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(
            'Replaced: ${displayValue(row.losingValue)}',
            maxLines: 3,
            overflow: TextOverflow.ellipsis,
          ),
          Text(
            'Kept: ${displayValue(row.winningValue)}',
            maxLines: 3,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 4),
          Text(
            '${outcomeText(row.outcome)} · $who · $when',
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}
