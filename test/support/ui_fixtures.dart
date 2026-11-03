import 'package:field_app/data/db/app_database.dart';
import 'package:field_app/data/db/enums.dart';
import 'package:field_app/data/maps/offline_region_store.dart';
import 'package:field_app/data/repositories/record_list_repository.dart';
import 'package:field_app/domain/geo.dart';
import 'package:field_app/domain/record_sync_status.dart';
import 'package:field_app/domain/tile_source.dart';

/// A fixed instant for fixtures.
final DateTime fixtureTime = DateTime.utc(2026, 10, 30, 8);

/// A form with two text fields.
FieldForm fixtureForm({String id = 'f1', String name = 'Household survey'}) {
  return FieldForm(
    id: id,
    name: name,
    definitionJson:
        '{"fields":[{"key":"field_1","label":"Name"},'
        '{"key":"field_2","label":"Notes"}]}',
    definitionVersion: 1,
    createdAt: fixtureTime,
    updatedAt: fixtureTime,
    serverVersion: null,
    serverUpdatedAt: null,
    deletedAt: null,
  );
}

/// A record of form `f1`.
FieldRecord fixtureRecord(String id, {String name = 'Ann'}) {
  return FieldRecord(
    id: id,
    formId: 'f1',
    dataJson: '{"field_1":"$name"}',
    fieldServerTimestampsJson: '{}',
    createdAt: fixtureTime,
    updatedAt: fixtureTime,
    serverVersion: null,
    serverUpdatedAt: null,
    deletedAt: null,
  );
}

/// A list item with the given sync [status].
RecordListItem fixtureItem(
  String id,
  String name,
  SyncStatus status, {
  String? reason,
}) {
  return RecordListItem(
    record: fixtureRecord(id, name: name),
    sync: RecordSyncState(status: status, reason: reason),
  );
}

/// An open review item for record `rec-1`.
ManualReviewItem fixtureReview() {
  return ManualReviewItem(
    id: 'r1',
    entityType: EntityType.fieldRecord,
    entityId: 'rec-1',
    fieldName: 'field_1',
    localValue: '"mine"',
    remoteValue: '"theirs"',
    localServerTs: null,
    remoteServerTs: fixtureTime,
    localDeviceId: 'dev-1',
    localUserId: 'user-1',
    remoteDeviceId: 'dev-remote-123456',
    remoteUserId: 'user-remote-123456',
    createdAt: fixtureTime,
    status: ReviewStatus.open,
    resolution: null,
    resolvedValue: null,
    resolvedAt: null,
  );
}

/// A conflict-history row for record `rec-1`.
ConflictHistory fixtureHistory() {
  return ConflictHistory(
    id: 'h1',
    entityType: EntityType.fieldRecord,
    entityId: 'rec-1',
    fieldName: 'field_1',
    losingValue: '"old text"',
    winningValue: '"new text"',
    losingServerTs: fixtureTime,
    winningServerTs: fixtureTime,
    losingDeviceId: 'dev-remote-123456',
    losingUserId: 'user-remote-123456',
    winningDeviceId: 'dev-1',
    winningUserId: 'user-1',
    outcome: ConflictOutcome.lostByServerTimestamp,
    recordedAt: fixtureTime,
  );
}

/// An offline map region.
OfflineRegion fixtureRegion(String id, String name, {required bool complete}) {
  return OfflineRegion(
    id: id,
    name: name,
    bounds: GeoBounds.around(GeoPoint(9.0, 38.75), 1),
    minZoom: 10,
    maxZoom: 15,
    tileCount: 42,
    complete: complete,
    bytes: 2 * 1024 * 1024,
    path: '/maps/$id.mbtiles',
    format: TileFormat.png,
    attribution: '© Example',
    createdAt: null,
  );
}
