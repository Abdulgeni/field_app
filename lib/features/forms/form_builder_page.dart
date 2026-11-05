import 'dart:async';

import 'package:field_app/app/providers.dart';
import 'package:field_app/data/repositories/form_repository.dart';
import 'package:field_app/domain/form_definition.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

/// The form builder: create a form with typed fields.
///
/// Each row has a label input, a field-type dropdown, and (for choice
/// fields) an options editor. Fields can be reordered and deleted.
/// The form is created when you tap Save.
class FormBuilderPage extends ConsumerStatefulWidget {
  const FormBuilderPage({super.key});

  @override
  ConsumerState<FormBuilderPage> createState() => _FormBuilderPageState();
}

class _FormBuilderPageState extends ConsumerState<FormBuilderPage> {
  final TextEditingController _nameController = TextEditingController();
  final List<_FieldDraft> _fields = <_FieldDraft>[];
  bool _busy = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _addField(); // start with one empty field
  }

  @override
  void dispose() {
    _nameController.dispose();
    for (final _FieldDraft f in _fields) {
      f.dispose();
    }
    super.dispose();
  }

  void _addField() {
    setState(() => _fields.add(_FieldDraft()));
  }

  void _removeField(int index) {
    setState(() {
      _fields[index].dispose();
      _fields.removeAt(index);
    });
  }

  void _moveUp(int index) {
    if (index == 0) return;
    setState(() {
      final _FieldDraft f = _fields.removeAt(index);
      _fields.insert(index - 1, f);
    });
  }

  void _moveDown(int index) {
    if (index >= _fields.length - 1) return;
    setState(() {
      final _FieldDraft f = _fields.removeAt(index);
      _fields.insert(index + 1, f);
    });
  }

  Future<void> _save() async {
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final String name = _nameController.text.trim();
      if (name.isEmpty) {
        setState(() => _error = 'Form name is required');
        return;
      }
      final List<FormFieldSpec> specs = <FormFieldSpec>[];
      for (int i = 0; i < _fields.length; i++) {
        final _FieldDraft draft = _fields[i];
        final String label = draft.labelController.text.trim();
        if (label.isEmpty) continue;
        final List<String> options = draft.type == FormFieldType.choice
            ? draft.optionsController.text
                  .split(',')
                  .map((String s) => s.trim())
                  .where((String s) => s.isNotEmpty)
                  .toList()
            : const <String>[];
        if (draft.type == FormFieldType.choice && options.isEmpty) {
          setState(
            () => _error = 'Choice field "$label" needs at least one option',
          );
          return;
        }
        specs.add(
          FormFieldSpec(
            key: 'field_${specs.length + 1}',
            label: label,
            type: draft.type,
            options: options,
          ),
        );
      }
      if (specs.isEmpty) {
        setState(() => _error = 'Add at least one field with a label');
        return;
      }
      final FormRepository repository = ref.read(formRepositoryProvider);
      await repository.createForm(
        name: name,
        definitionJson: encodeFormFields(specs),
      );
      if (!mounted) return;
      context.pop();
    } on Object catch (e) {
      setState(() => _error = 'Could not create form: ${e.runtimeType}');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(
        title: const Text('New form'),
        actions: <Widget>[
          TextButton(
            onPressed: _busy ? null : () => unawaited(_save()),
            child: _busy
                ? const SizedBox(
                    height: 20,
                    width: 20,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Text('Save'),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: <Widget>[
          TextField(
            controller: _nameController,
            decoration: const InputDecoration(
              labelText: 'Form name',
              border: OutlineInputBorder(),
            ),
          ),
          if (_error != null) ...<Widget>[
            const SizedBox(height: 12),
            Text(
              _error!,
              style: TextStyle(color: theme.colorScheme.error),
            ), // safe: guarded by isNew check above
          ],
          const SizedBox(height: 24),
          Row(
            children: <Widget>[
              Text('Fields', style: theme.textTheme.titleMedium),
              const Spacer(),
              Text('${_fields.length}', style: theme.textTheme.bodySmall),
            ],
          ),
          const SizedBox(height: 8),
          for (int i = 0; i < _fields.length; i++)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: _FieldRow(
                key: ValueKey<int>(i),
                index: i,
                draft: _fields[i],
                canMoveUp: i > 0,
                canMoveDown: i < _fields.length - 1,
                onRemove: () => _removeField(i),
                onMoveUp: () => _moveUp(i),
                onMoveDown: () => _moveDown(i),
                onChanged: () => setState(() {}),
              ),
            ),
          const SizedBox(height: 8),
          OutlinedButton.icon(
            onPressed: _addField,
            icon: const Icon(Icons.add),
            label: const Text('Add field'),
          ),
        ],
      ),
    );
  }
}

class _FieldDraft {
  final TextEditingController labelController = TextEditingController();
  final TextEditingController optionsController = TextEditingController();
  FormFieldType type = FormFieldType.text;

  void dispose() {
    labelController.dispose();
    optionsController.dispose();
  }
}

class _FieldRow extends StatelessWidget {
  const _FieldRow({
    required this.index,
    required this.draft,
    required this.canMoveUp,
    required this.canMoveDown,
    required this.onRemove,
    required this.onMoveUp,
    required this.onMoveDown,
    required this.onChanged,
    super.key,
  });

  final int index;
  final _FieldDraft draft;
  final bool canMoveUp;
  final bool canMoveDown;
  final VoidCallback onRemove;
  final VoidCallback onMoveUp;
  final VoidCallback onMoveDown;
  final VoidCallback onChanged;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        border: Border.all(color: theme.colorScheme.outlineVariant),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              Text('Field ${index + 1}', style: theme.textTheme.labelLarge),
              const Spacer(),
              IconButton(
                tooltip: 'Move up',
                icon: const Icon(Icons.arrow_upward),
                iconSize: 20,
                onPressed: canMoveUp ? onMoveUp : null,
              ),
              IconButton(
                tooltip: 'Move down',
                icon: const Icon(Icons.arrow_downward),
                iconSize: 20,
                onPressed: canMoveDown ? onMoveDown : null,
              ),
              IconButton(
                tooltip: 'Remove',
                icon: const Icon(Icons.delete_outline),
                iconSize: 20,
                onPressed: onRemove,
              ),
            ],
          ),
          const SizedBox(height: 8),
          TextField(
            controller: draft.labelController,
            decoration: const InputDecoration(
              labelText: 'Label',
              border: OutlineInputBorder(),
              isDense: true,
            ),
          ),
          const SizedBox(height: 8),
          DropdownButtonFormField<FormFieldType>(
            initialValue: draft.type,
            decoration: const InputDecoration(
              labelText: 'Type',
              border: OutlineInputBorder(),
              isDense: true,
            ),
            items: <DropdownMenuItem<FormFieldType>>[
              for (final FormFieldType t in FormFieldType.values)
                DropdownMenuItem<FormFieldType>(
                  value: t,
                  child: Text(_typeLabel(t)),
                ),
            ],
            onChanged: (FormFieldType? v) {
              if (v == null) return;
              // Since draft is a mutable object, we need to notify
              // through the callback — but we can't mutate from Stateless.
              // The parent holds the drafts and rebuilds on onChanged.
              // We mutate via a captured reference.
              draft.type = v;
              onChanged();
            },
          ),
          if (draft.type == FormFieldType.choice) ...<Widget>[
            const SizedBox(height: 8),
            TextField(
              controller: draft.optionsController,
              decoration: const InputDecoration(
                labelText: 'Options (comma-separated)',
                border: OutlineInputBorder(),
                isDense: true,
                hintText: 'e.g. Yes, No, Maybe',
              ),
            ),
          ],
        ],
      ),
    );
  }

  String _typeLabel(FormFieldType t) {
    switch (t) {
      case FormFieldType.text:
        return 'Text';
      case FormFieldType.number:
        return 'Number';
      case FormFieldType.date:
        return 'Date';
      case FormFieldType.boolean:
        return 'Yes / No';
      case FormFieldType.choice:
        return 'Choice (dropdown)';
      case FormFieldType.location:
        return 'GPS location';
      case FormFieldType.photo:
        return 'Photo';
    }
  }
}
