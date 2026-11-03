import 'dart:async';

import 'package:field_app/app/providers.dart';
import 'package:field_app/app/speech_providers.dart';
import 'package:field_app/data/db/app_database.dart';
import 'package:field_app/data/repositories/record_repository.dart';
import 'package:field_app/data/repositories/repository_exceptions.dart';
import 'package:field_app/domain/dictation.dart';
import 'package:field_app/domain/form_definition.dart';
import 'package:field_app/features/common/skeleton.dart';
import 'package:field_app/features/dictation/dictation_sheet.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

/// Creates or edits one record, with text fields taken from its form.
class RecordEditorPage extends ConsumerWidget {
  const RecordEditorPage({required this.formId, this.recordId, super.key});
  final String formId;
  final String? recordId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final String? id = recordId;
    final AsyncValue<FieldForm?> formAsync = ref.watch(formProvider(formId));
    final AsyncValue<FieldRecord?>? recordAsync = id == null
        ? null
        : ref.watch(recordProvider(id));
    return formAsync.when(
      loading: () =>
          const _Shell(title: 'Record', body: SkeletonList(count: 3)),
      error: (Object error, StackTrace stack) => const _Shell(
        title: 'Record',
        body: EmptyState(
          icon: Icons.error_outline,
          title: "Couldn't load the form",
          message: 'Go back and try again.',
        ),
      ),
      data: (FieldForm? form) {
        if (form == null) {
          return const _Shell(
            title: 'Record',
            body: _NotFound('Form not found'),
          );
        }
        final List<FormFieldSpec> specs = parseFormFields(form.definitionJson);
        if (recordAsync == null) {
          return _EditorForm(
            key: const ValueKey<String>('new'),
            formId: formId,
            specs: specs,
          );
        }
        return recordAsync.when(
          loading: () =>
              const _Shell(title: 'Record', body: SkeletonList(count: 3)),
          error: (Object error, StackTrace stack) => const _Shell(
            title: 'Record',
            body: _NotFound("Couldn't load the record"),
          ),
          data: (FieldRecord? record) {
            if (record == null) {
              return const _Shell(
                title: 'Record',
                body: _NotFound('Record not found'),
              );
            }
            return _EditorForm(
              key: ValueKey<String>(record.id),
              formId: formId,
              specs: specs,
              record: record,
            );
          },
        );
      },
    );
  }
}

class _Shell extends StatelessWidget {
  const _Shell({required this.title, required this.body});
  final String title;
  final Widget body;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: body,
    );
  }
}

class _NotFound extends StatelessWidget {
  const _NotFound(this.message);
  final String message;

  @override
  Widget build(BuildContext context) {
    return EmptyState(
      icon: Icons.search_off,
      title: message,
      message: 'It may have been deleted.',
    );
  }
}

class _EditorForm extends ConsumerStatefulWidget {
  const _EditorForm({
    required this.formId,
    required this.specs,
    this.record,
    super.key,
  });

  final String formId;
  final List<FormFieldSpec> specs;
  final FieldRecord? record;

  @override
  ConsumerState<_EditorForm> createState() => _EditorFormState();
}

class _EditorFormState extends ConsumerState<_EditorForm> {
  late final Map<String, Object?> _existing;
  late final Map<String, TextEditingController> _controllers;

  @override
  void initState() {
    super.initState();
    final FieldRecord? record = widget.record;
    _existing = record == null
        ? <String, Object?>{}
        : decodeRecordData(record.dataJson);
    final Map<String, String> texts = textsFromData(widget.specs, _existing);
    _controllers = <String, TextEditingController>{
      for (final FormFieldSpec spec in widget.specs)
        spec.key: TextEditingController(text: texts[spec.key] ?? ''),
    };
  }

  @override
  void dispose() {
    for (final TextEditingController controller in _controllers.values) {
      controller.dispose();
    }
    super.dispose();
  }

  void _message(String text) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
  }

  Future<void> _dictate(FormFieldSpec spec) async {
    final TextEditingController? controller = _controllers[spec.key];
    if (controller == null) return;
    final DictationResult? result = await showDictationSheet(
      context: context,
      gateway: ref.read(speechGatewayProvider),
      fieldLabel: spec.label,
      existingText: controller.text,
    );
    if (result == null || !mounted) return;
    final String merged = mergeDraft(
      existing: controller.text,
      draft: result.text,
      mode: result.mode,
    );
    controller.value = TextEditingValue(
      text: merged,
      selection: TextSelection.collapsed(offset: merged.length),
    );
  }

  Future<void> _save() async {
    final Map<String, String> texts = <String, String>{
      for (final MapEntry<String, TextEditingController> entry
          in _controllers.entries)
        entry.key: entry.value.text,
    };
    final FieldRecord? record = widget.record;
    final RecordRepository repository = ref.read(recordRepositoryProvider);
    try {
      if (record == null) {
        final Map<String, Object?> fields = fieldsForCreate(
          widget.specs,
          texts,
        );
        if (fields.isEmpty) {
          _message('Enter at least one value');
          return;
        }
        await repository.createRecord(formId: widget.formId, fields: fields);
      } else {
        await repository.updateRecord(
          record.id,
          fieldsForUpdate(widget.specs, texts, _existing),
        );
      }
    } on EntityDeletedException {
      _message('This record was deleted');
      return;
    } on EntityNotFoundException {
      _message('This record no longer exists');
      return;
    }
    unawaited(HapticFeedback.lightImpact());
    if (!mounted) return;
    context.pop();
  }

  @override
  Widget build(BuildContext context) {
    final bool isNew = widget.record == null;
    final bool dictation = ref.watch(dictationEnabledProvider);
    return Scaffold(
      appBar: AppBar(
        title: Text(isNew ? 'New record' : 'Edit record'),
        actions: <Widget>[
          TextButton(
            onPressed: () => unawaited(_save()),
            child: const Text('Save'),
          ),
        ],
      ),
      body: widget.specs.isEmpty
          ? const EmptyState(
              icon: Icons.edit_off,
              title: 'This form has no fields',
              message: 'Create a new form with at least one field.',
            )
          : ListView(
              padding: const EdgeInsets.all(16),
              children: <Widget>[
                for (final FormFieldSpec spec in widget.specs)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 16),
                    child: TextField(
                      controller: _controllers[spec.key],
                      minLines: 1,
                      maxLines: 5,
                      textInputAction: TextInputAction.next,
                      decoration: InputDecoration(
                        labelText: spec.label,
                        border: const OutlineInputBorder(),
                        suffixIcon: dictation
                            ? IconButton(
                                tooltip: 'Dictate ${spec.label}',
                                icon: const Icon(Icons.mic_none),
                                onPressed: () => unawaited(_dictate(spec)),
                              )
                            : null,
                      ),
                    ),
                  ),
              ],
            ),
    );
  }
}
