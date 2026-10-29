import 'dart:convert';

Map<String, Object?> decodeJsonObject(String source) {
  final Object? decoded;
  try {
    decoded = jsonDecode(source);
  } on FormatException {
    throw const FormatException('value is not valid JSON');
  }
  if (decoded is! Map<String, dynamic>) {
    throw const FormatException('value is not a JSON object');
  }
  return Map<String, Object?>.from(decoded);
}

bool jsonValuesEqual(Object? a, Object? b) {
  if (a is Map<Object?, Object?> && b is Map<Object?, Object?>) {
    if (a.length != b.length) return false;
    for (final MapEntry<Object?, Object?> entry in a.entries) {
      if (!b.containsKey(entry.key)) return false;
      if (!jsonValuesEqual(entry.value, b[entry.key])) return false;
    }
    return true;
  }
  if (a is List<Object?> && b is List<Object?>) {
    if (a.length != b.length) return false;
    for (int i = 0; i < a.length; i++) {
      if (!jsonValuesEqual(a[i], b[i])) return false;
    }
    return true;
  }
  return a == b;
}

Map<String, Object?> changedFields(
  Map<String, Object?> current,
  Map<String, Object?> updated,
) {
  final Map<String, Object?> changed = <String, Object?>{};
  updated.forEach((String key, Object? value) {
    if (!current.containsKey(key) || !jsonValuesEqual(current[key], value)) {
      changed[key] = value;
    }
  });
  return changed;
}
