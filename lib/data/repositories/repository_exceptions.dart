import 'package:field_app/data/db/enums.dart';

final class EntityNotFoundException implements Exception {
  const EntityNotFoundException(this.entityType, this.entityId);
  final EntityType entityType;
  final String entityId;
  @override
  String toString() => 'EntityNotFoundException: ${entityType.name} $entityId';
}

final class EntityDeletedException implements Exception {
  const EntityDeletedException(this.entityType, this.entityId);
  final EntityType entityType;
  final String entityId;
  @override
  String toString() => 'EntityDeletedException: ${entityType.name} $entityId';
}
