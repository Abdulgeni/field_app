import 'package:field_app/data/db/enums.dart';
import 'package:field_app/domain/merge.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/fake_pull_api.dart';

LocalRecordSnapshot local({
  Map<String, Object?> data = const <String, Object?>{},
  Map<String, int> stamps = const <String, int>{},
  int? version = 1,
  DateTime? updatedAt,
  bool deleted = false,
  Map<String, PendingFieldEdit> pending = const <String, PendingFieldEdit>{},
}) {
  return LocalRecordSnapshot(
    data: data,
    fieldTimestamps: stamps,
    serverVersion: version,
    serverUpdatedAt: updatedAt,
    deleted: deleted,
    pending: pending,
  );
}

PendingFieldEdit mine(Object? value) =>
    PendingFieldEdit(value: value, deviceId: 'dev-1', userId: 'user-1');

void main() {
  test('a change at or below the known version is ignored entirely', () {
    final plan = mergeRemoteRecordChange(
      local: local(data: {'a': 1}, version: 3),
      change: remoteRecord(id: 'r', version: 3, ts: 9, fields: {'a': 2}),
    );
    expect(plan.ignored, isTrue);
    expect(plan.data, {'a': 1});
    expect(plan.serverVersion, 3);
  });

  test('a newer remote value for an untouched field is applied', () {
    final plan = mergeRemoteRecordChange(
      local: local(data: {'a': 1}, stamps: {'a': serverMs(1)}),
      change: remoteRecord(id: 'r', version: 2, ts: 5, fields: {'b': 2}),
    );
    expect(plan.data, {'a': 1, 'b': 2});
    expect(plan.fieldTimestamps['b'], serverMs(5));
    expect(plan.fieldTimestamps['a'], serverMs(1));
    expect(plan.dataChanged, isTrue);
  });

  test('equal server timestamp is treated as an echo and skipped', () {
    final plan = mergeRemoteRecordChange(
      local: local(data: {'a': 'mine'}, stamps: {'a': serverMs(5)}),
      change: remoteRecord(id: 'r', version: 2, ts: 5, fields: {'a': 'x'}),
    );
    expect(plan.data['a'], 'mine');
    expect(plan.dataChanged, isFalse);
  });

  test('older remote value loses by server timestamp and is preserved', () {
    final plan = mergeRemoteRecordChange(
      local: local(data: {'a': 'new'}, stamps: {'a': serverMs(10)}),
      change: remoteRecord(id: 'r', version: 3, ts: 5, fields: {'a': 'old'}),
    );
    expect(plan.data['a'], 'new');
    expect(plan.history, hasLength(1));
    final h = plan.history.single;
    expect(h.losingValue, 'old');
    expect(h.winningValue, 'new');
    expect(h.outcome, ConflictOutcome.lostByServerTimestamp);
    expect(h.losingDeviceId, 'dev-remote');
  });

  test('collision on a field with a pending edit sends it to review', () {
    final plan = mergeRemoteRecordChange(
      local: local(
        data: {'a': 'mine'},
        pending: {'a': mine('mine')},
      ),
      change: remoteRecord(id: 'r', version: 2, ts: 5, fields: {'a': 'theirs'}),
    );
    expect(plan.reviews, hasLength(1));
    final r = plan.reviews.single;
    expect(r.fieldName, 'a');
    expect(r.localValue, 'mine');
    expect(r.remoteValue, 'theirs');
    expect(r.localDeviceId, 'dev-1');
    expect(r.remoteDeviceId, 'dev-remote');
    expect(plan.data['a'], 'theirs');
    expect(plan.stripFields, {'a'});
  });

  test('remote delete tombstones, drops pending ops, keeps their text', () {
    final plan = mergeRemoteRecordChange(
      local: local(
        data: {'a': 'my words'},
        pending: {'a': mine('my words')},
      ),
      change: remoteRecord(id: 'r', version: 2, ts: 5, op: OutboxOpType.delete),
    );
    expect(plan.tombstoneAt, serverTime(5));
    expect(plan.dropPendingOps, isTrue);
    expect(plan.history, hasLength(1));
    expect(plan.history.single.outcome, ConflictOutcome.lostToDelete);
  });

  test('remote edit of a locally deleted record never resurrects it', () {
    final plan = mergeRemoteRecordChange(
      local: local(data: {'a': 'base'}, deleted: true),
      change: remoteRecord(id: 'r', version: 2, ts: 5, fields: {'a': 'edit'}),
    );
    expect(plan.data['a'], 'base');
    expect(plan.tombstoneAt, isNull);
    expect(plan.history, hasLength(1));
    expect(plan.history.single.outcome, ConflictOutcome.lostToDelete);
  });
}
