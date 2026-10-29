/// Strips sensitive values from log text and structured log fields.
///
/// Two independent layers, both applied on every call:
///   1. Patterns — JSON values, unquoted key=value, emails, phone-like
///      numbers masked unless the key is allow-listed. UUIDs and ISO-8601
///      timestamps are preserved (identifiers and server times, not PII).
///   2. Registry — literal values registered via [registerSensitive].
///
/// Over-redaction is the accepted failure mode. Under-redaction is not.
final class Redactor {
  Redactor({
    this.allowedKeys = defaultAllowedKeys,
    Iterable<String> registeredValues = const <String>[],
  }) {
    registeredValues.forEach(registerSensitive);
  }

  static const Set<String> defaultAllowedKeys = <String>{
    'id',
    'opid',
    'entityid',
    'entitytype',
    'optype',
    'seq',
    'status',
    'attemptcount',
    'nextattemptat',
    'statuscode',
    'serverversion',
    'baseserverversion',
    'count',
    'durationms',
    'deviceid',
    'userid',
    'appversion',
    'recordid',
    'mediaid',
  };

  static const String mask = '<redacted>';
  static const String numberMask = '<number>';
  static const String emailMask = '<email>';

  final Set<String> allowedKeys;
  final Set<String> _registered = <String>{};

  static final RegExp _jsonArray = RegExp(r'"([^"\\]+)"\s*:\s*\[[^\]]*\]');
  static final RegExp _jsonScalar = RegExp(
    r'"([^"\\]+)"\s*:\s*("(?:[^"\\]|\\.)*"|-?\d+(?:\.\d+)?(?:[eE][+-]?\d+)?|true|false)',
  );
  static final RegExp _keyValue = RegExp(
    r'\b([A-Za-z_][A-Za-z0-9_]*)=([^\s,;&)}\]]+)',
  );
  static final RegExp _email = RegExp(
    r'[A-Za-z0-9._%+\-]+@[A-Za-z0-9.\-]+\.[A-Za-z]{2,}',
  );
  static final RegExp _keepOrNumber = RegExp(
    r'([0-9a-fA-F]{8}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{12}'
    r'|\d{4}-\d{2}-\d{2}(?:[T ]\d{2}:\d{2}:\d{2}(?:\.\d+)?Z?)?)'
    r'|(\+?\d[\d\s().\-]{7,}\d)',
  );

  bool _isAllowed(String key) => allowedKeys.contains(key.toLowerCase());

  void registerSensitive(String value) {
    final trimmed = value.trim();
    if (trimmed.isEmpty) return;
    _registered.add(trimmed);
  }

  void forget(String value) => _registered.remove(value);
  void clear() => _registered.clear();

  String redact(String input) {
    var out = input;
    final ordered = _registered.toList()
      ..sort((String a, String b) => b.length.compareTo(a.length));
    for (final String value in ordered) {
      if (out.contains(value)) {
        out = out.replaceAll(value, '«redacted:${value.length}»');
      }
    }
    out = out.replaceAllMapped(_jsonArray, (Match m) {
      final String key = m.group(1) ?? '';
      return _isAllowed(key) ? (m.group(0) ?? '') : '"$key":"$mask"';
    });
    out = out.replaceAllMapped(_jsonScalar, (Match m) {
      final String key = m.group(1) ?? '';
      return _isAllowed(key) ? (m.group(0) ?? '') : '"$key":"$mask"';
    });
    out = out.replaceAllMapped(_keyValue, (Match m) {
      final String key = m.group(1) ?? '';
      return _isAllowed(key) ? (m.group(0) ?? '') : '$key=$mask';
    });
    out = out.replaceAll(_email, emailMask);
    out = out.replaceAllMapped(_keepOrNumber, (Match m) {
      return m.group(1) != null ? (m.group(1) ?? '') : numberMask;
    });
    return out;
  }

  Map<String, Object?> redactFields(Map<String, Object?> fields) {
    final Map<String, Object?> safe = <String, Object?>{};
    fields.forEach((String key, Object? value) {
      if (!_isAllowed(key)) {
        safe[key] = mask;
      } else if (value is String) {
        safe[key] = redact(value);
      } else if (value == null || value is num || value is bool) {
        safe[key] = value;
      } else {
        safe[key] = mask;
      }
    });
    return safe;
  }
}
