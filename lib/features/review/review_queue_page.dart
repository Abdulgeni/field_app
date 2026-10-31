import 'dart:async';

import 'package:field_app/app/providers.dart';
import 'package:field_app/data/db/app_database.dart';
import 'package:field_app/data/db/enums.dart';
import 'package:field_app/data/repositories/repository_exceptions.dart';
import 'package:field_app/data/repositories/review_repository.dart';
import 'package:field_app/domain/form_definition.dart';
import 'package:field_app/features/common/skeleton.dart';
import 'package:field_app/features/review/field_name_text.dart';
import 'package:field_app/features/review/review_text.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// The queue of same-field collisions waiting for a person to decide.
class ReviewQueuePage extends ConsumerWidget {
  const ReviewQueuePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AsyncValue<List<ManualReviewItem>> items = ref.watch(
      openReviewItemsProvider,
    );
    return Scaffold(
      appBar: AppBar(title: const Text('Needs review')),
      body: items.when(
        loading: () => const SkeletonList(count: 3),
        error: (Object error, StackTrace stack) => const EmptyState(
          icon: Icons.error_outline,
          title: "Couldn't load the review queue",
          message: 'Go back and try again.',
        ),
        data: (List<ManualReviewItem> list) {
          if (list.isEmpty) {
            return const EmptyState(
              icon: Icons.task_alt,
              title: 'Nothing to review',
              message:
                  'When two people change the same field, both '
                  'versions appear here so you can decide.',
            );
          }
          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: list.length,
            itemBuilder: (BuildContext context, int index) =>
                _ReviewCard(item: list[index]),
          );
        },
      ),
    );
  }
}

class _ReviewCard extends ConsumerWidget {
  const _ReviewCard({required this.item});

  final ManualReviewItem item;

  Future<void> _resolve(
    BuildContext context,
    WidgetRef ref,
    ReviewResolution resolution, {
    Object? customValue,
  }) async {
    final ReviewResolver resolve = ref.read(resolveReviewProvider);
    String message = '';
    try {
      final bool done = await resolve(
        item.id,
        resolution,
        customValue: customValue,
      );
      message = done ? 'Saved' : 'Already resolved';
    } on EntityDeletedException {
      message = 'This record was deleted';
    } on EntityNotFoundException {
      message = 'This record no longer exists';
    }
    if (!context.mounted) return;
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _edit(BuildContext context, WidgetRef ref) async {
    final String? value = await showDialog<String>(
      context: context,
      builder: (BuildContext context) =>
          _EditValueDialog(initial: displayValue(item.localValue)),
    );
    if (value == null || !context.mounted) return;
    await _resolve(context, ref, ReviewResolution.custom, customValue: value);
  }

  String _when(BuildContext context, DateTime? time) {
    if (time == null) return 'Not synced yet';
    final DateTime local = time.toLocal();
    final MaterialLocalizations loc = MaterialLocalizations.of(context);
    return '${loc.formatShortDate(local)} '
        '${loc.formatTimeOfDay(TimeOfDay.fromDateTime(local))}';
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ThemeData theme = Theme.of(context);
    final FieldRecord? record = ref
        .watch(recordProvider(item.entityId))
        .maybeWhen(data: (FieldRecord? r) => r, orElse: () => null);
    final FieldForm? form = record == null
        ? null
        : ref
              .watch(formProvider(record.formId))
              .maybeWhen(data: (FieldForm? f) => f, orElse: () => null);
    final List<FormFieldSpec> specs = form == null
        ? const <FormFieldSpec>[]
        : parseFormFields(form.definitionJson);
    final String title = record == null
        ? 'Record'
        : recordTitle(specs, decodeRecordData(record.dataJson));
    final String thisDevice = ref.watch(deviceIdProvider);
    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Text(title, style: theme.textTheme.titleMedium),
            const SizedBox(height: 4),
            FieldNameText(
              entityType: item.entityType,
              entityId: item.entityId,
              fieldKey: item.fieldName,
              style: theme.textTheme.bodySmall,
            ),
            const SizedBox(height: 16),
            _Side(
              heading: 'Your version',
              value: displayValue(item.localValue),
              provenance: describeParty(
                deviceId: item.localDeviceId,
                userId: item.localUserId,
                thisDeviceId: thisDevice,
              ),
              time: _when(context, item.localServerTs),
            ),
            const SizedBox(height: 12),
            _Side(
              heading: 'Other version',
              value: displayValue(item.remoteValue),
              provenance: describeParty(
                deviceId: item.remoteDeviceId,
                userId: item.remoteUserId,
                thisDeviceId: thisDevice,
              ),
              time: _when(context, item.remoteServerTs),
            ),
            const SizedBox(height: 16),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: <Widget>[
                FilledButton(
                  onPressed: () => unawaited(
                    _resolve(context, ref, ReviewResolution.keptLocal),
                  ),
                  child: const Text('Keep mine'),
                ),
                FilledButton.tonal(
                  onPressed: () => unawaited(
                    _resolve(context, ref, ReviewResolution.keptRemote),
                  ),
                  child: const Text('Keep theirs'),
                ),
                TextButton(
                  onPressed: () => unawaited(_edit(context, ref)),
                  child: const Text('Edit…'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _Side extends StatelessWidget {
  const _Side({
    required this.heading,
    required this.value,
    required this.provenance,
    required this.time,
  });

  final String heading;
  final String value;
  final String provenance;
  final String time;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text(
          heading,
          style: theme.textTheme.labelLarge?.copyWith(
            color: theme.colorScheme.primary,
          ),
        ),
        const SizedBox(height: 2),
        Text(value, style: theme.textTheme.bodyLarge),
        const SizedBox(height: 2),
        Text(
          '$provenance · $time',
          style: theme.textTheme.bodySmall?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
      ],
    );
  }
}

class _EditValueDialog extends StatefulWidget {
  const _EditValueDialog({required this.initial});

  final String initial;

  @override
  State<_EditValueDialog> createState() => _EditValueDialogState();
}

class _EditValueDialogState extends State<_EditValueDialog> {
  late final TextEditingController _controller = TextEditingController(
    text: widget.initial,
  );

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _save() {
    final String text = _controller.text.trim();
    if (text.isEmpty) return;
    Navigator.of(context).pop(text);
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Enter the correct value'),
      content: TextField(
        controller: _controller,
        autofocus: true,
        minLines: 1,
        maxLines: 5,
        decoration: const InputDecoration(border: OutlineInputBorder()),
      ),
      actions: <Widget>[
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        FilledButton(onPressed: _save, child: const Text('Save')),
      ],
    );
  }
}
