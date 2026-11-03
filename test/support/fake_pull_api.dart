import 'package:field_app/data/db/enums.dart';
import 'package:field_app/data/remote/pull_api.dart';

final class FakePullApi implements PullApi {
  final List<PullPage> pages = <PullPage>[];
  final List<String?> cursorsSeen = <String?>[];
  Object? failure;

  @override
  Future<PullPage> pull({String? cursor, int limit = 100}) async {
    cursorsSeen.add(cursor);
    final Object? error = failure;
    if (error != null) {
      failure = null;
      throw error;
    }
    if (pages.isEmpty) {
      return PullPage(
        changes: const <RemoteChange>[],
        nextCursor: cursor,
        hasMore: false,
      );
    }
    return pages.removeAt(0);
  }
}

DateTime serverTime(int seconds) =>
    DateTime.utc(2026, 10, 28, 12).add(Duration(seconds: seconds));

int serverMs(int seconds) => serverTime(seconds).millisecondsSinceEpoch;

RemoteChange remoteRecord({
  required String id,
  required int version,
  required int ts,
  OutboxOpType op = OutboxOpType.update,
  String? formId,
  Map<String, Object?> fields = const <String, Object?>{},
  String device = 'dev-remote',
  String user = 'user-remote',
}) {
  return RemoteChange(
    entityType: EntityType.fieldRecord,
    entityId: id,
    opType: op,
    serverVersion: version,
    serverTs: serverTime(ts),
    deviceId: device,
    userId: user,
    formId: formId,
    fields: fields,
  );
}

RemoteChange remoteForm({
  required String id,
  required int version,
  required int ts,
  OutboxOpType op = OutboxOpType.update,
  Map<String, Object?> fields = const <String, Object?>{},
  String device = 'dev-remote',
  String user = 'user-remote',
}) {
  return RemoteChange(
    entityType: EntityType.fieldForm,
    entityId: id,
    opType: op,
    serverVersion: version,
    serverTs: serverTime(ts),
    deviceId: device,
    userId: user,
    fields: fields,
  );
}

PullPage pullPage(
  List<RemoteChange> changes, {
  String? next,
  bool more = false,
}) {
  return PullPage(changes: changes, nextCursor: next, hasMore: more);
}
