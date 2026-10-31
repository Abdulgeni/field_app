import 'dart:convert';

import 'package:field_app/domain/json_fields.dart';

const int maxFormFields = 50;
const String untitledRecord = 'Untitled record';

/// One text field of a form: a stable key and a human label.
final class FormFieldSpec {
  const FormFieldSpec({required this.key, required this.label});
  final String key;
  final String label;
}

List<FormFieldSpec> parseFormFields(String definitionJson) {
  final Map<String, Object?> definition;
  try {
    definition = decodeJsonObject(definitionJson);
  } on FormatException {
    return const <FormFieldSpec>[];
  }
  final Object? raw = definition['fields'];
  if (raw is! List<Object?>) return const <FormFieldSpec>[];
  final List<FormFieldSpec> specs = <FormFieldSpec>[];
  final Set<String> seen = <String>{};
  for (final Object? entry in raw) {
    if (entry is! Map<Object?, Object?>) continue;
    final Object? key = entry['key'];
    final Object? label = entry['label'];
    if (key is! String || key.isEmpty || !seen.add(key)) continue;
    final bool hasLabel = label is String && label.trim().isNotEmpty;
    specs.add(FormFieldSpec(key: key, label: hasLabel ? label.trim() : key));
  }
  return specs;
}

List<String> splitLabels(String raw) {
  return raw
      .split(RegExp(r'[,\n]'))
      .map((String p) => p.trim())
      .where((String p) => p.isNotEmpty)
      .take(maxFormFields)
      .toList();
}

String buildFormDefinition(List<String> labels) {
  return jsonEncode(<String, Object?>{
    'fields': <Object?>[
      for (int i = 0; i < labels.length; i++)
        <String, Object?>{'key': 'field_${i + 1}', 'label': labels[i]},
    ],
  });
}

Map<String, Object?> decodeRecordData(String dataJson) {
  try {
    return decodeJsonObject(dataJson);
  } on FormatException {
    return <String, Object?>{};
  }
}

Map<String, String> textsFromData(
  List<FormFieldSpec> specs,
  Map<String, Object?> data,
) {
  return <String, String>{
    for (final FormFieldSpec spec in specs)
      spec.key: data[spec.key]?.toString() ?? '',
  };
}

Map<String, Object?> fieldsForCreate(
  List<FormFieldSpec> specs,
  Map<String, String> texts,
) {
  final Map<String, Object?> fields = <String, Object?>{};
  for (final FormFieldSpec spec in specs) {
    final String text = (texts[spec.key] ?? '').trim();
    if (text.isNotEmpty) fields[spec.key] = text;
  }
  return fields;
}

Map<String, Object?> fieldsForUpdate(
  List<FormFieldSpec> specs,
  Map<String, String> texts,
  Map<String, Object?> existing,
) {
  final Map<String, Object?> changes = <String, Object?>{};
  for (final FormFieldSpec spec in specs) {
    final String text = (texts[spec.key] ?? '').trim();
    final Object? before = existing[spec.key];
    if (text.isEmpty) {
      if (before != null) changes[spec.key] = null;
    } else if (text != before?.toString()) {
      changes[spec.key] = text;
    }
  }
  return changes;
}

String recordTitle(List<FormFieldSpec> specs, Map<String, Object?> data) {
  for (final FormFieldSpec spec in specs) {
    final String text = data[spec.key]?.toString().trim() ?? '';
    if (text.isNotEmpty) return text;
  }
  return untitledRecord;
}
