import 'package:uuid/uuid.dart';

/// Source of new entity and operation ids.
///
/// Exists so tests can supply predictable ids and force collisions
/// instead of depending on random values.
abstract interface class IdGenerator {
  /// Returns a new unique id.
  String newId();
}

/// Production [IdGenerator] producing UUID v7 strings.
final class UuidV7Generator implements IdGenerator {
  /// Creates the generator. [uuid] is injectable for tests.
  UuidV7Generator({Uuid? uuid}) : _uuid = uuid ?? const Uuid();
  final Uuid _uuid;
  @override
  String newId() => _uuid.v7();
}
