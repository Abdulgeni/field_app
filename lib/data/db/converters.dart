import 'package:drift/drift.dart';

/// Stores DateTime as UTC epoch milliseconds. Preserves millisecond
/// precision (Drift's default stores whole seconds).
class UtcMillisConverter extends TypeConverter<DateTime, int> {
  const UtcMillisConverter();

  @override
  DateTime fromSql(int fromDb) =>
      DateTime.fromMillisecondsSinceEpoch(fromDb, isUtc: true);

  @override
  int toSql(DateTime value) => value.toUtc().millisecondsSinceEpoch;
}
