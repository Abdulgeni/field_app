import 'dart:convert';

import 'package:field_app/domain/json_fields.dart';

const int maxFormFields = 50;
const String untitledRecord = 'Untitled record';

/// The type of value a field holds.
enum FormFieldType {
  text,
  number,
  date,
  boolean,
  choice,
  location,
  photo,
}

/// One field in a form definition: a stable key, a human label, a type,
/// and (for choice fields) a list of options.
///
/// Before Loop 23, fields were text only. The [type] defaults to text so
/// existing form definitions parse and render unchanged.
final class FormFieldSpec {
  const FormFieldSpec({
    required this.key,
    required this.label,
    this.type = FormFieldType.text,
    this.options = const <String>[],
  });

  final String key;
  final String label;
  final FormFieldType type;
  final List<String> options;

  Map<String, Object?> toJson() => <String, Object?>{
        'key': key,
        'label': label,
        if (type != FormFieldType.text) 'type': type.name,
        if (options.isNotEmpty) 'options': options,
      };

  static FormFieldSpec fromJson(Map<String, Object?> json) {
    final Object? typeObj = json['type'];
    final FormFieldType type = typeObj is String
        ? FormFieldType.values.firstWhere(
            (FormFieldType t) => t.name == typeObj,
            orElse: () => FormFieldType.text,
          )
        : FormFieldType.text;
    final Object? optionsObj = json['options'];
    return FormFieldSpec(
      key: json['key'] as String? ?? '',
      label: json['label'] as String? ?? '',
      type: type,
      options: optionsObj is List
          ? optionsObj.whereType<String>().toList(growable: false)
          : const <String>[],
    );
  }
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
    final Map<String, Object?> entryMap = entry.map(
      (Object? k, Object? v) => MapEntry(k.toString(), v),
    );
    final FormFieldSpec parsed = FormFieldSpec.fromJson(entryMap);
    specs.add(FormFieldSpec(
      key: parsed.key,
      label: hasLabel ? label.trim() : key,
      type: parsed.type,
      options: parsed.options,
    ));
  }
  return specs;
}

/// Splits a comma- or newline-separated list of labels.
///
/// Used by the simple "New form" dialog on FormsPage (pre-Loop-23 flow).
List<String> splitLabels(String raw) {
  return raw
      .split(RegExp(r'[,\n]'))
      .map((String p) => p.trim())
      .where((String p) => p.isNotEmpty)
      .take(maxFormFields)
      .toList();
}

/// Builds a text-only form definition from labels.
///
/// Used by the simple "New form" dialog. Loop 23's form builder produces
/// richer definitions via [encodeFormFields].
String buildFormDefinition(List<String> labels) {
  return jsonEncode(<String, Object?>{
    'fields': <Object?>[
      for (int i = 0; i < labels.length; i++)
        <String, Object?>{'key': 'field_${i + 1}', 'label': labels[i]},
    ],
  });
}

/// Serialises a field list (with types) back to a definition JSON string.
String encodeFormFields(List<FormFieldSpec> fields) {
  return jsonEncode(<String, Object?>{
    'fields': fields.map((FormFieldSpec f) => f.toJson()).toList(),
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
    if (text.isEmpty) continue;
    fields[spec.key] = _typedValue(spec.type, text);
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
    } else {
      final Object? typed = _typedValue(spec.type, text);
      final bool unchanged = before != null &&
          jsonEncode(before) == jsonEncode(typed);
      if (!unchanged) changes[spec.key] = typed;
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

Object? _typedValue(FormFieldType type, String raw) {
  switch (type) {
    case FormFieldType.text:
    case FormFieldType.choice:
    case FormFieldType.date:
    case FormFieldType.location:
    case FormFieldType.photo:
      return raw;
    case FormFieldType.number:
      return num.tryParse(raw) ?? raw;
    case FormFieldType.boolean:
      return raw == 'true';
  }
}
