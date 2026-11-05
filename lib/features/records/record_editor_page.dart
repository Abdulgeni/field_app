import 'dart:async';
import 'dart:io';

import 'package:field_app/app/providers.dart';
import 'package:field_app/app/routes.dart';
import 'package:field_app/data/db/app_database.dart';
import 'package:field_app/data/repositories/media_repository.dart';
import 'package:field_app/data/repositories/record_repository.dart';
import 'package:field_app/data/repositories/repository_exceptions.dart';
import 'package:field_app/domain/form_definition.dart';
import 'package:field_app/features/common/skeleton.dart';
import 'package:field_app/features/media/media_attachments_section.dart';
import 'package:field_app/features/media/photo_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';

/// Creates or edits one record, with typed widgets per field.
class RecordEditorPage extends ConsumerWidget {
  const RecordEditorPage({required this.formId, this.recordId, super.key});
  final String formId;
  final String? recordId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AsyncValue<FieldForm?> formAsync = ref.watch(formProvider(formId));
    final AsyncValue<FieldRecord?>? recordAsync = recordId == null
        ? null
        : ref.watch(
            recordProvider(recordId!),
          ); // safe: guarded by isNew check above
    return formAsync.when(
      loading: () =>
          const _Shell(title: 'Record', body: SkeletonList(count: 3)),
      error: (Object e, StackTrace s) => const _Shell(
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
            body: EmptyState(
              icon: Icons.search_off,
              title: 'Form not found',
              message: 'It may have been deleted.',
            ),
          );
        }
        final List<FormFieldSpec> specs = parseFormFields(form.definitionJson);
        if (recordId == null) {
          return _EditorForm(formId: formId, specs: specs);
        }
        return recordAsync!.when(
          // safe: guarded by isNew check above
          loading: () =>
              const _Shell(title: 'Record', body: SkeletonList(count: 2)),
          error: (Object e, StackTrace s) => const _Shell(
            title: 'Record',
            body: EmptyState(
              icon: Icons.error_outline,
              title: "Couldn't load the record",
              message: 'Go back and try again.',
            ),
          ),
          data: (FieldRecord? record) {
            if (record == null) {
              return const _Shell(
                title: 'Record',
                body: EmptyState(
                  icon: Icons.search_off,
                  title: 'Record not found',
                  message: 'It may have been deleted.',
                ),
              );
            }
            return _EditorForm(formId: formId, specs: specs, record: record);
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
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text(title)),
    body: body,
  );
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
  final Map<String, TextEditingController> _controllers =
      <String, TextEditingController>{};
  final Map<String, Object?> _values = <String, Object?>{};
  final List<XFile> _stagedPhotos = <XFile>[];
  late final Map<String, Object?> _existing;

  @override
  void initState() {
    super.initState();
    final FieldRecord? record = widget.record;
    _existing = record == null
        ? <String, Object?>{}
        : decodeRecordData(record.dataJson);
    for (final FormFieldSpec spec in widget.specs) {
      final Object? value = _existing[spec.key];
      _values[spec.key] = value;
      if (spec.type == FormFieldType.text ||
          spec.type == FormFieldType.number ||
          spec.type == FormFieldType.choice) {
        _controllers[spec.key] = TextEditingController(
          text: value?.toString() ?? '',
        );
      }
    }
  }

  @override
  void dispose() {
    for (final TextEditingController c in _controllers.values) {
      c.dispose();
    }
    super.dispose();
  }

  void _message(String text) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
  }

  Future<void> _pickDate(FormFieldSpec spec) async {
    final DateTime now = DateTime.now();
    final DateTime? current = _values[spec.key] is String
        ? DateTime.tryParse(_values[spec.key] as String)
        : null;
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: current ?? now,
      firstDate: DateTime(1900),
      lastDate: DateTime(2100),
    );
    if (picked == null) return;
    setState(() {
      _values[spec.key] = picked.toIso8601String().split('T').first;
    });
  }

  Future<void> _pickPhoto(
    FormFieldSpec spec, {
    required bool fromCamera,
  }) async {
    final PhotoPicker picker = ref.read(photoPickerProvider);
    final String? path = fromCamera
        ? await picker.pickFromCamera()
        : await picker.pickFromGallery();
    if (path == null || !mounted) return;
    // Edit mode: attach to the media queue immediately.
    final FieldRecord? record = widget.record;
    if (record != null) {
      try {
        final MediaRepository repo = ref.read(mediaRepositoryProvider);
        await repo.attachPhoto(
          recordId: record.id,
          fieldName: spec.key,
          sourcePath: path,
        );
      } on MediaTooLargeException catch (e) {
        _message('Photo too large: ${e.byteSize} > ${e.maxBytes} bytes');
      } on Object catch (e) {
        _message('Could not attach photo (${e.runtimeType})');
      }
      return;
    }
    // New mode: stage it.
    setState(() => _stagedPhotos.add(XFile(path)));
  }

  Future<void> _save() async {
    // Build the typed value map from controllers + _values.
    final Map<String, String> texts = <String, String>{};
    for (final FormFieldSpec spec in widget.specs) {
      switch (spec.type) {
        case FormFieldType.text:
        case FormFieldType.number:
        case FormFieldType.choice:
          texts[spec.key] = _controllers[spec.key]?.text ?? '';
        case FormFieldType.date:
        case FormFieldType.location:
        case FormFieldType.photo:
          final Object? v = _values[spec.key];
          if (v != null) texts[spec.key] = v.toString();
        case FormFieldType.boolean:
          texts[spec.key] = (_values[spec.key] == true).toString();
      }
    }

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
        final String newId = await repository.createRecord(
          formId: widget.formId,
          fields: fields,
        );
        if (_stagedPhotos.isNotEmpty && widget.specs.isNotEmpty) {
          final MediaRepository media = ref.read(mediaRepositoryProvider);
          final String fieldName = widget.specs.first.key;
          for (final XFile photo in _stagedPhotos) {
            try {
              await media.attachPhoto(
                recordId: newId,
                fieldName: fieldName,
                sourcePath: photo.path,
              );
            } on Object {
              // best effort
            }
          }
        }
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
                if (!isNew)
                  MediaAttachmentsSection(
                    recordId: widget.record!.id,
                  ), // safe: guarded by isNew check above
                if (isNew && _stagedPhotos.isNotEmpty)
                  _StagedPhotosPreview(
                    photos: _stagedPhotos,
                    onRemove: (int i) =>
                        setState(() => _stagedPhotos.removeAt(i)),
                  ),
                if (isNew)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 16),
                    child: Row(
                      children: <Widget>[
                        OutlinedButton.icon(
                          onPressed: () => unawaited(
                            _pickPhoto(widget.specs.first, fromCamera: true),
                          ),
                          icon: const Icon(Icons.photo_camera_outlined),
                          label: const Text('Camera'),
                        ),
                        const SizedBox(width: 8),
                        OutlinedButton.icon(
                          onPressed: () => unawaited(
                            _pickPhoto(widget.specs.first, fromCamera: false),
                          ),
                          icon: const Icon(Icons.photo_library_outlined),
                          label: const Text('Gallery'),
                        ),
                      ],
                    ),
                  ),
                for (final FormFieldSpec spec in widget.specs)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 16),
                    child: _buildField(spec),
                  ),
              ],
            ),
    );
  }

  Widget _buildField(FormFieldSpec spec) {
    switch (spec.type) {
      case FormFieldType.text:
        return TextField(
          controller: _controllers[spec.key],
          minLines: 1,
          maxLines: 5,
          decoration: InputDecoration(
            labelText: spec.label,
            border: const OutlineInputBorder(),
          ),
        );
      case FormFieldType.number:
        return TextField(
          controller: _controllers[spec.key],
          keyboardType: const TextInputType.numberWithOptions(
            decimal: true,
            signed: true,
          ),
          decoration: InputDecoration(
            labelText: spec.label,
            border: const OutlineInputBorder(),
            suffixText: 'number',
          ),
        );
      case FormFieldType.date:
        final String? current = _values[spec.key] as String?;
        return InkWell(
          onTap: () => unawaited(_pickDate(spec)),
          child: InputDecorator(
            decoration: InputDecoration(
              labelText: spec.label,
              border: const OutlineInputBorder(),
              suffixIcon: const Icon(Icons.calendar_today),
            ),
            child: Text(current ?? 'Pick a date'),
          ),
        );
      case FormFieldType.boolean:
        final bool value = _values[spec.key] == true;
        return SwitchListTile(
          title: Text(spec.label),
          value: value,
          onChanged: (bool v) => setState(() => _values[spec.key] = v),
        );
      case FormFieldType.choice:
        return DropdownButtonFormField<String>(
          initialValue: _controllers[spec.key]?.text.isEmpty ?? true
              ? null
              : _controllers[spec.key]!
                    .text, // safe: guarded by isNew check above
          decoration: InputDecoration(
            labelText: spec.label,
            border: const OutlineInputBorder(),
          ),
          items: <DropdownMenuItem<String>>[
            for (final String opt in spec.options)
              DropdownMenuItem<String>(value: opt, child: Text(opt)),
          ],
          onChanged: (String? v) {
            setState(() => _controllers[spec.key]?.text = v ?? '');
          },
        );
      case FormFieldType.location:
        return Row(
          children: <Widget>[
            Expanded(
              child: InputDecorator(
                decoration: InputDecoration(
                  labelText: spec.label,
                  border: const OutlineInputBorder(),
                ),
                child: Text(_values[spec.key]?.toString() ?? 'No location'),
              ),
            ),
            const SizedBox(width: 8),
            IconButton(
              tooltip: 'Use my location',
              icon: const Icon(Icons.my_location),
              onPressed: () {
                _message('Location capture is not implemented yet');
              },
            ),
          ],
        );
      case FormFieldType.photo:
        return Row(
          children: <Widget>[
            Expanded(
              child: InputDecorator(
                decoration: InputDecoration(
                  labelText: spec.label,
                  border: const OutlineInputBorder(),
                ),
                child: Text(_values[spec.key]?.toString() ?? 'No photo'),
              ),
            ),
            IconButton(
              tooltip: 'Take photo',
              icon: const Icon(Icons.photo_camera),
              onPressed: () => unawaited(_pickPhoto(spec, fromCamera: true)),
            ),
            IconButton(
              tooltip: 'From gallery',
              icon: const Icon(Icons.photo_library),
              onPressed: () => unawaited(_pickPhoto(spec, fromCamera: false)),
            ),
          ],
        );
    }
  }
}

class _StagedPhotosPreview extends StatelessWidget {
  const _StagedPhotosPreview({required this.photos, required this.onRemove});
  final List<XFile> photos;
  final void Function(int index) onRemove;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Padding(
          padding: const EdgeInsets.fromLTRB(0, 8, 0, 4),
          child: Text(
            '${photos.length} photo(s) to attach on save',
            style: theme.textTheme.titleSmall,
          ),
        ),
        SizedBox(
          height: 88,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: photos.length,
            separatorBuilder: (_, _) => const SizedBox(width: 8),
            itemBuilder: (BuildContext context, int i) {
              return Stack(
                clipBehavior: Clip.none,
                children: <Widget>[
                  Container(
                    width: 88,
                    height: 88,
                    decoration: BoxDecoration(
                      border: Border.all(color: theme.colorScheme.outline),
                      borderRadius: BorderRadius.circular(8),
                      image: DecorationImage(
                        image: FileImage(File(photos[i].path)),
                        fit: BoxFit.cover,
                      ),
                    ),
                  ),
                  Positioned(
                    top: -8,
                    right: -8,
                    child: IconButton(
                      tooltip: 'Remove',
                      iconSize: 20,
                      onPressed: () => onRemove(i),
                      icon: const Icon(Icons.cancel),
                    ),
                  ),
                ],
              );
            },
          ),
        ),
      ],
    );
  }
}
