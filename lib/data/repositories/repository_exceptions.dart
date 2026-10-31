import 'package:field_app/data/db/enums.dart';

/// Thrown when a repository is asked to change a missing entity.
final class EntityNotFoundException implements Exception {
  const EntityNotFoundException(this.entityType, this.entityId);
  final EntityType entityType;
  final String entityId;
  @override
  String toString() => 'EntityNotFoundException: ${entityType.name} $entityId';
}

/// Thrown when a repository is asked to edit a soft-deleted entity.
final class EntityDeletedException implements Exception {
  const EntityDeletedException(this.entityType, this.entityId);
  final EntityType entityType;
  final String entityId;
  @override
  String toString() => 'EntityDeletedException: ${entityType.name} $entityId';
}
