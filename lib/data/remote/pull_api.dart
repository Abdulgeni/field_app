import 'package:field_app/data/db/enums.dart';

/// One change made by some device, as reported by the server.
///
/// [fields] holds the CHANGED fields only (all fields for a create). All
/// fields of one change share the change's single [serverTs], assigned by
/// the server. [fields] may contain user data, so this type deliberately
/// has no revealing `toString`.
final class RemoteChange {
  /// Creates a change.
  const RemoteChange({
    required this.entityType,
    required this.entityId,
    required this.opType,
    required this.serverVersion,
    required this.serverTs,
    required this.deviceId,
    required this.userId,
    this.formId,
    this.fields = const <String, Object?>{},
  });

  final EntityType entityType;
  final String entityId;
  final OutboxOpType opType;
  final int serverVersion;
  final DateTime serverTs;
  final String deviceId;
  final String userId;
  final String? formId;
  final Map<String, Object?> fields;

  @override
  String toString() =>
      'RemoteChange(${entityType.name} $entityId v$serverVersion)';
}

/// One page of changes.
final class PullPage {
  const PullPage({
    required this.changes,
    required this.nextCursor,
    required this.hasMore,
  });

  final List<RemoteChange> changes;
  final String? nextCursor;
  final bool hasMore;
}

/// The "changes since cursor" half of the server API.
///
/// Delivery is at-least-once and may include this device's own changes, so
/// applying a change must be idempotent.
abstract interface class PullApi {
  Future<PullPage> pull({String? cursor, int limit = 100});
}
