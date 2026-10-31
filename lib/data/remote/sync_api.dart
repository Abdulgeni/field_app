import 'package:field_app/data/db/enums.dart';

/// One outbox operation, in the shape sent to the server.
final class PushRequest {
  const PushRequest({
    required this.opId,
    required this.entityType,
    required this.entityId,
    required this.opType,
    required this.payload,
    required this.baseServerVersion,
    required this.clientTs,
    required this.deviceId,
    required this.userId,
    required this.appVersion,
  });

  final String opId;
  final EntityType entityType;
  final String entityId;
  final OutboxOpType opType;
  final String payload;
  final int? baseServerVersion;
  final DateTime clientTs;
  final String deviceId;
  final String userId;
  final String appVersion;

  @override
  String toString() => 'PushRequest(opId: $opId, ${entityType.name} $entityId)';
}

/// A field the server did NOT apply because another device changed the
/// same field concurrently.
final class FieldConflict {
  const FieldConflict({
    required this.fieldName,
    required this.remoteValue,
    required this.remoteServerTs,
    required this.remoteDeviceId,
    required this.remoteUserId,
  });

  final String fieldName;
  final Object? remoteValue;
  final DateTime remoteServerTs;
  final String remoteDeviceId;
  final String remoteUserId;
}

/// Result of sending one op.
sealed class PushOutcome {
  const PushOutcome();
}

/// The server applied the op (or recognised a repeat of it).
final class PushAck extends PushOutcome {
  const PushAck({
    required this.serverVersion,
    required this.serverTs,
    this.conflicts = const <FieldConflict>[],
  });

  final int serverVersion;
  final DateTime serverTs;
  final List<FieldConflict> conflicts;
}

/// The server permanently refused the op (a 4xx other than 408/429).
final class PushRejected extends PushOutcome {
  const PushRejected({required this.statusCode, this.reason = ''});
  final int statusCode;
  final String reason;
}

/// The op could not be completed now but may succeed later.
final class PushRetryLater extends PushOutcome {
  const PushRetryLater({this.reason = '', this.statusCode, this.retryAfter});
  final String reason;
  final int? statusCode;
  final Duration? retryAfter;
}

/// The server API the drain worker talks to.
abstract interface class SyncApi {
  Future<PushOutcome> push(PushRequest request);
}

/// Classifies a non-success HTTP status into a [PushOutcome].
PushOutcome classifyFailure(
  int statusCode, {
  String reason = '',
  Duration? retryAfter,
}) {
  if (statusCode >= 200 && statusCode < 300) {
    throw ArgumentError.value(statusCode, 'statusCode', 'not a failure');
  }
  final bool permanent =
      statusCode >= 400 &&
      statusCode < 500 &&
      statusCode != 408 &&
      statusCode != 429;
  if (permanent) {
    return PushRejected(statusCode: statusCode, reason: reason);
  }
  return PushRetryLater(
    reason: reason,
    statusCode: statusCode,
    retryAfter: retryAfter,
  );
}
