import 'package:field_app/app/providers.dart';
import 'package:field_app/data/db/app_database.dart';
import 'package:field_app/data/db/enums.dart';
import 'package:field_app/domain/form_definition.dart';
import 'package:field_app/features/review/review_text.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Shows a field's human label (taken from its form), falling back to
/// the raw key when the record or form cannot be found.
class FieldNameText extends ConsumerWidget {
  const FieldNameText({
    required this.entityType,
    required this.entityId,
    required this.fieldKey,
    this.style,
    super.key,
  });

  final EntityType entityType;
  final String entityId;
  final String fieldKey;
  final TextStyle? style;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (entityType != EntityType.fieldRecord) {
      return Text(fieldKey, style: style);
    }
    final FieldRecord? record = ref
        .watch(recordProvider(entityId))
        .maybeWhen(data: (FieldRecord? r) => r, orElse: () => null);
    final FieldForm? form = record == null
        ? null
        : ref
              .watch(formProvider(record.formId))
              .maybeWhen(data: (FieldForm? f) => f, orElse: () => null);
    final List<FormFieldSpec> specs = form == null
        ? const <FormFieldSpec>[]
        : parseFormFields(form.definitionJson);
    return Text(labelForKey(specs, fieldKey), style: style);
  }
}
