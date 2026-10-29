import 'package:field_app/data/db/enums.dart';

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
  String toString() => 'PushRequest(opId: $opId)';
}

sealed class PushOutcome {
  const PushOutcome();
}

final class PushAck extends PushOutcome {
  const PushAck({required this.serverVersion, required this.serverTs});
  final int serverVersion;
  final DateTime serverTs;
}

final class PushRejected extends PushOutcome {
  const PushRejected({required this.statusCode, this.reason = ''});
  final int statusCode;
  final String reason;
}

final class PushRetryLater extends PushOutcome {
  const PushRetryLater({this.reason = '', this.statusCode, this.retryAfter});
  final String reason;
  final int? statusCode;
  final Duration? retryAfter;
}

abstract interface class SyncApi {
  Future<PushOutcome> push(PushRequest request);
}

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
