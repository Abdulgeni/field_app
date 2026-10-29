import 'package:uuid/uuid.dart';

abstract interface class IdGenerator {
  String newId();
}

final class UuidV7Generator implements IdGenerator {
  UuidV7Generator({Uuid? uuid}) : _uuid = uuid ?? const Uuid();
  final Uuid _uuid;
  @override
  String newId() => _uuid.v7();
}
