import 'dart:async';

import 'package:field_app/app/providers.dart';
import 'package:field_app/app/routes.dart';
import 'package:field_app/data/db/app_database.dart';
import 'package:field_app/domain/form_definition.dart';
import 'package:field_app/features/common/skeleton.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

/// The home screen: the list of forms, and a way to create one.
class FormsPage extends ConsumerWidget {
  const FormsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AsyncValue<List<FieldForm>> forms = ref.watch(formsProvider);
    final int reviewCount = ref
        .watch(openReviewItemsProvider)
        .maybeWhen(
          data: (List<ManualReviewItem> items) => items.length,
          orElse: () => 0,
        );
    return Scaffold(
      appBar: AppBar(
        title: const Text('Forms'),
        actions: <Widget>[
          IconButton(
            tooltip: 'Map',
            onPressed: () => unawaited(context.push<void>(AppRoutes.map)),
            icon: const Icon(Icons.map_outlined),
          ),
          IconButton(
            tooltip: 'Needs review',
            onPressed: () => unawaited(context.push<void>(AppRoutes.review)),
            icon: Badge(
              label: Text('$reviewCount'),
              isLabelVisible: reviewCount > 0,
              child: const Icon(Icons.rule),
            ),
          ),
          IconButton(
            tooltip: 'Conflict history',
            onPressed: () => unawaited(context.push<void>(AppRoutes.history)),
            icon: const Icon(Icons.history),
          ),
        ],
      ),
      body: forms.when(
        loading: () => const SkeletonList(),
        error: (Object error, StackTrace stack) => const EmptyState(
          icon: Icons.error_outline,
          title: "Couldn't load forms",
          message: 'Close the app and open it again.',
        ),
        data: (List<FieldForm> items) {
          if (items.isEmpty) {
            return EmptyState(
              icon: Icons.assignment_outlined,
              title: 'No forms yet',
              message:
                  'Create a form to start collecting records. '
                  'Everything works offline.',
              action: FilledButton.icon(
                onPressed: () => unawaited(_newForm(context, ref)),
                icon: const Icon(Icons.add),
                label: const Text('New form'),
              ),
            );
          }
          return ListView.separated(
            itemCount: items.length,
            separatorBuilder: (BuildContext context, int index) =>
                const Divider(height: 1),
            itemBuilder: (BuildContext context, int index) {
              final FieldForm form = items[index];
              final int fieldCount = parseFormFields(form.definitionJson)
                  .length;
              return ListTile(
                minVerticalPadding: 12,
                title: Text(form.name),
                subtitle: Text(
                  fieldCount == 1 ? '1 field' : '$fieldCount fields',
                ),
                trailing: const Icon(Icons.chevron_right),
                onTap: () =>
                    unawaited(context.push<void>(AppRoutes.form(form.id))),
              );
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => unawaited(_newForm(context, ref)),
        icon: const Icon(Icons.add),
        label: const Text('New form'),
      ),
    );
  }

  Future<void> _newForm(BuildContext context, WidgetRef ref) async {
    final repository = ref.read(formRepositoryProvider);
    final _NewFormInput? input = await showDialog<_NewFormInput>(
      context: context,
      builder: (BuildContext context) => const _NewFormDialog(),
    );
    if (input == null) return;
    await repository.createForm(
      name: input.name,
      definitionJson: buildFormDefinition(splitLabels(input.labels)),
    );
    unawaited(HapticFeedback.lightImpact());
  }
}

class _NewFormInput {
  const _NewFormInput(this.name, this.labels);
  final String name;
  final String labels;
}

class _NewFormDialog extends StatefulWidget {
  const _NewFormDialog();
  @override
  State<_NewFormDialog> createState() => _NewFormDialogState();
}

class _NewFormDialogState extends State<_NewFormDialog> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _name = TextEditingController();
  final TextEditingController _labels = TextEditingController();

  @override
  void dispose() {
    _name.dispose();
    _labels.dispose();
    super.dispose();
  }

  void _submit() {
    if (_formKey.currentState?.validate() ?? false) {
      Navigator.of(context).pop(_NewFormInput(_name.text, _labels.text));
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('New form'),
      content: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              TextFormField(
                controller: _name,
                autofocus: true,
                textInputAction: TextInputAction.next,
                decoration: const InputDecoration(labelText: 'Form name'),
                validator: (String? value) =>
                    (value ?? '').trim().isEmpty ? 'Enter a name' : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _labels,
                minLines: 1,
                maxLines: 3,
                decoration: const InputDecoration(
                  labelText: 'Fields',
                  helperText: 'Separate with commas, e.g. Name, Phone, Notes',
                ),
                validator: (String? value) => splitLabels(value ?? '').isEmpty
                    ? 'Add at least one field'
                    : null,
              ),
            ],
          ),
        ),
      ),
      actions: <Widget>[
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        FilledButton(onPressed: _submit, child: const Text('Create')),
      ],
    );
  }
}
