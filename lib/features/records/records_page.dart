import 'dart:async';
import 'dart:math' as math;

import 'package:field_app/app/providers.dart';
import 'package:field_app/app/routes.dart';
import 'package:field_app/core/ui/motion.dart';
import 'package:field_app/data/db/app_database.dart';
import 'package:field_app/data/repositories/record_list_repository.dart';
import 'package:field_app/domain/form_definition.dart';
import 'package:field_app/features/common/skeleton.dart';
import 'package:field_app/features/sync_status/sync_status_indicator.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

/// The records of one form, each with its own sync status.
class RecordsPage extends ConsumerWidget {
  /// Creates the page for [formId].
  const RecordsPage({required this.formId, super.key});

  /// The form whose records are listed.
  final String formId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AsyncValue<FieldForm?> formAsync = ref.watch(formProvider(formId));
    final AsyncValue<List<RecordListItem>> itemsAsync = ref.watch(
      recordItemsProvider(formId),
    );
    final FieldForm? form = formAsync.maybeWhen(
      data: (FieldForm? f) => f,
      orElse: () => null,
    );
    final bool formMissing = formAsync.maybeWhen(
      data: (FieldForm? f) => f == null,
      orElse: () => false,
    );
    final List<FormFieldSpec> specs = form == null
        ? const <FormFieldSpec>[]
        : parseFormFields(form.definitionJson);
    return Scaffold(
      appBar: AppBar(title: Text(form?.name ?? 'Records')),
      body: formMissing
          ? const EmptyState(
              icon: Icons.search_off,
              title: 'Form not found',
              message: 'It may have been deleted.',
            )
          : itemsAsync.when(
              loading: () => const SkeletonList(),
              error: (Object error, StackTrace stack) => const EmptyState(
                icon: Icons.error_outline,
                title: "Couldn't load records",
                message: 'Go back and try again.',
              ),
              data: (List<RecordListItem> items) {
                if (items.isEmpty) {
                  return const EmptyState(
                    icon: Icons.edit_note,
                    title: 'No records yet',
                    message:
                        'Tap New record to collect your first one. '
                        'It saves instantly, even offline.',
                  );
                }
                return ListView.separated(
                  itemCount: items.length,
                  separatorBuilder: (BuildContext context, int index) =>
                      const Divider(height: 1),
                  itemBuilder: (BuildContext context, int index) {
                    final RecordListItem item = items[index];
                    return SpringIn(
                      key: ValueKey<String>(item.record.id),
                      delay: Duration(milliseconds: 24 * math.min(index, 8)),
                      child: _RecordTile(
                        item: item,
                        title: recordTitle(
                          specs,
                          decodeRecordData(item.record.dataJson),
                        ),
                        onOpen: () => unawaited(
                          context.push<void>(
                            AppRoutes.record(formId, item.record.id),
                          ),
                        ),
                        onRetry: () => unawaited(
                          ref.read(retryRecordSyncProvider)(item.record.id),
                        ),
                        onDelete: () =>
                            unawaited(_delete(context, ref, item.record.id)),
                      ),
                    );
                  },
                );
              },
            ),
      floatingActionButton: formMissing
          ? null
          : FloatingActionButton.extended(
              onPressed: () =>
                  unawaited(context.push<void>(AppRoutes.newRecord(formId))),
              icon: const Icon(Icons.add),
              label: const Text('New record'),
            ),
    );
  }

  Future<void> _delete(
    BuildContext context,
    WidgetRef ref,
    String recordId,
  ) async {
    final repository = ref.read(recordRepositoryProvider);
    await repository.deleteRecord(recordId);
    if (!context.mounted) return;
    ScaffoldMessenger.of(context)
        .showSnackBar(const SnackBar(content: Text('Record deleted')));
  }
}

class _RecordTile extends StatelessWidget {
  const _RecordTile({
    required this.item,
    required this.title,
    required this.onOpen,
    required this.onRetry,
    required this.onDelete,
  });

  final RecordListItem item;
  final String title;
  final VoidCallback onOpen;
  final VoidCallback onRetry;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final String date = MaterialLocalizations.of(context)
        .formatShortDate(item.record.updatedAt.toLocal());
    return ListTile(
      minVerticalPadding: 12,
      title: Text(title, maxLines: 1, overflow: TextOverflow.ellipsis),
      subtitle: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(date),
          SyncStatusCaption(state: item.sync),
        ],
      ),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          SyncStatusIndicator(state: item.sync, onRetry: onRetry),
          PopupMenuButton<String>(
            tooltip: 'More actions',
            onSelected: (String value) {
              if (value == 'delete') onDelete();
            },
            itemBuilder: (BuildContext context) =>
                const <PopupMenuEntry<String>>[
                  PopupMenuItem<String>(value: 'delete', child: Text('Delete')),
                ],
          ),
        ],
      ),
      onTap: onOpen,
    );
  }
}
