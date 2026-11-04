import 'dart:async';

import 'package:field_app/app/providers.dart';
import 'package:field_app/app/map_providers.dart';
import 'package:field_app/app/routes.dart';
import 'package:field_app/data/db/app_database.dart';
import 'package:field_app/domain/form_definition.dart';
import 'package:field_app/features/common/skeleton.dart';
import 'package:flutter/material.dart';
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
          if (ref.watch(tileSourceProvider) != null)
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
    await context.push<void>('/forms/new');
  }
}
