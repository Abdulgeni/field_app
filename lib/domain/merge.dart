import 'dart:math' as math;

import 'package:field_app/data/db/enums.dart';
import 'package:field_app/data/remote/pull_api.dart';
import 'package:field_app/domain/json_fields.dart';

/// Stand-in for a device or user id the database does not know.
const String unknownParty = 'unknown';

/// Reads a record's per-field server timestamps (field to epoch ms).
Map<String, int> decodeFieldStamps(String json) {
  final Map<String, Object?> raw;
  try {
    raw = decodeJsonObject(json);
  } on FormatException {
    return <String, int>{};
  }
  final Map<String, int> stamps = <String, int>{};
  raw.forEach((String key, Object? value) {
    if (value is num) stamps[key] = value.toInt();
  });
  return stamps;
}

/// A local edit the server has not acknowledged yet.
final class PendingFieldEdit {
  const PendingFieldEdit({
    required this.value,
    required this.deviceId,
    required this.userId,
  });
  final Object? value;
  final String deviceId;
  final String userId;
}

/// What the merge needs to know about the local copy of a record.
final class LocalRecordSnapshot {
  const LocalRecordSnapshot({
    required this.data,
    required this.fieldTimestamps,
    required this.serverVersion,
    required this.serverUpdatedAt,
    required this.deleted,
    required this.pending,
  });
  final Map<String, Object?> data;
  final Map<String, int> fieldTimestamps;
  final int? serverVersion;
  final DateTime? serverUpdatedAt;
  final bool deleted;
  final Map<String, PendingFieldEdit> pending;
}

/// A value to preserve in the conflict history.
final class HistoryDraft {
  const HistoryDraft({
    required this.fieldName,
    required this.losingValue,
    required this.winningValue,
    required this.losingServerTs,
    required this.winningServerTs,
    required this.losingDeviceId,
    required this.losingUserId,
    required this.winningDeviceId,
    required this.winningUserId,
    required this.outcome,
  });
  final String fieldName;
  final Object? losingValue;
  final Object? winningValue;
  final DateTime losingServerTs;
  final DateTime winningServerTs;
  final String losingDeviceId;
  final String losingUserId;
  final String winningDeviceId;
  final String winningUserId;
  final ConflictOutcome outcome;
}

/// A same-field collision waiting for a person to decide.
final class ReviewDraft {
  const ReviewDraft({
    required this.fieldName,
    required this.localValue,
    required this.remoteValue,
    required this.localServerTs,
    required this.remoteServerTs,
    required this.localDeviceId,
    required this.localUserId,
    required this.remoteDeviceId,
    required this.remoteUserId,
  });
  final String fieldName;
  final Object? localValue;
  final Object? remoteValue;
  final DateTime? localServerTs;
  final DateTime remoteServerTs;
  final String localDeviceId;
  final String localUserId;
  final String remoteDeviceId;
  final String remoteUserId;
}

/// Everything to write after merging one remote change into a record.
final class RecordMergePlan {
  RecordMergePlan({
    required this.data,
    required this.fieldTimestamps,
    required this.serverVersion,
    required this.serverUpdatedAt,
    required this.tombstoneAt,
    required this.history,
    required this.reviews,
    required this.stripFields,
    required this.dropPendingOps,
    required this.dataChanged,
    this.ignored = false,
  });
  final Map<String, Object?> data;
  final Map<String, int> fieldTimestamps;
  final int serverVersion;
  final DateTime serverUpdatedAt;
  final DateTime? tombstoneAt;
  final List<HistoryDraft> history;
  final List<ReviewDraft> reviews;
  final Set<String> stripFields;
  final bool dropPendingOps;
  final bool dataChanged;
  final bool ignored;
}

/// Merges one remote change into the local copy of a record. Pure: no
/// database, no clock.
RecordMergePlan mergeRemoteRecordChange({
  required LocalRecordSnapshot local,
  required RemoteChange change,
}) {
  final int knownVersion = local.serverVersion ?? 0;
  if (change.serverVersion <= knownVersion) {
    return RecordMergePlan(
      data: local.data,
      fieldTimestamps: local.fieldTimestamps,
      serverVersion: knownVersion,
      serverUpdatedAt: local.serverUpdatedAt ?? change.serverTs,
      tombstoneAt: null,
      history: const <HistoryDraft>[],
      reviews: const <ReviewDraft>[],
      stripFields: const <String>{},
      dropPendingOps: false,
      dataChanged: false,
      ignored: true,
    );
  }
  final DateTime remoteTs = change.serverTs;
  final int remoteMs = remoteTs.millisecondsSinceEpoch;
  final int version = math.max(knownVersion, change.serverVersion);
  final DateTime? known = local.serverUpdatedAt;
  final DateTime updatedAt = known != null && known.isAfter(remoteTs)
      ? known
      : remoteTs;
  final Map<String, Object?> data = Map<String, Object?>.of(local.data);
  final Map<String, int> stamps = Map<String, int>.of(local.fieldTimestamps);
  final List<HistoryDraft> history = <HistoryDraft>[];
  final List<ReviewDraft> reviews = <ReviewDraft>[];
  final Set<String> strip = <String>{};
  DateTime? tombstoneAt;
  bool dropPending = false;

  if (local.deleted) {
    if (change.opType != OutboxOpType.delete) {
      for (final MapEntry<String, Object?> entry in change.fields.entries) {
        history.add(
          HistoryDraft(
            fieldName: entry.key,
            losingValue: entry.value,
            winningValue: null,
            losingServerTs: remoteTs,
            winningServerTs: remoteTs,
            losingDeviceId: change.deviceId,
            losingUserId: change.userId,
            winningDeviceId: unknownParty,
            winningUserId: unknownParty,
            outcome: ConflictOutcome.lostToDelete,
          ),
        );
      }
    }
  } else if (change.opType == OutboxOpType.delete) {
    tombstoneAt = remoteTs;
    dropPending = true;
    for (final MapEntry<String, PendingFieldEdit> entry
        in local.pending.entries) {
      history.add(
        HistoryDraft(
          fieldName: entry.key,
          losingValue: entry.value.value,
          winningValue: null,
          losingServerTs: remoteTs,
          winningServerTs: remoteTs,
          losingDeviceId: entry.value.deviceId,
          losingUserId: entry.value.userId,
          winningDeviceId: change.deviceId,
          winningUserId: change.userId,
          outcome: ConflictOutcome.lostToDelete,
        ),
      );
    }
  } else {
    for (final MapEntry<String, Object?> entry in change.fields.entries) {
      final String field = entry.key;
      final Object? value = entry.value;
      final int? existingMs = stamps[field];
      if (existingMs != null && remoteMs == existingMs) continue;
      if (existingMs != null && remoteMs < existingMs) {
        final Object? current = data[field];
        if (!jsonValuesEqual(current, value)) {
          history.add(
            HistoryDraft(
              fieldName: field,
              losingValue: value,
              winningValue: current,
              losingServerTs: remoteTs,
              winningServerTs: DateTime.fromMillisecondsSinceEpoch(
                existingMs,
                isUtc: true,
              ),
              losingDeviceId: change.deviceId,
              losingUserId: change.userId,
              winningDeviceId: unknownParty,
              winningUserId: unknownParty,
              outcome: ConflictOutcome.lostByServerTimestamp,
            ),
          );
        }
        continue;
      }
      final PendingFieldEdit? pending = local.pending[field];
      if (pending != null) {
        strip.add(field);
        if (!jsonValuesEqual(pending.value, value)) {
          reviews.add(
            ReviewDraft(
              fieldName: field,
              localValue: pending.value,
              remoteValue: value,
              localServerTs: null,
              remoteServerTs: remoteTs,
              localDeviceId: pending.deviceId,
              localUserId: pending.userId,
              remoteDeviceId: change.deviceId,
              remoteUserId: change.userId,
            ),
          );
        }
      }
      if (value == null) {
        data.remove(field);
      } else {
        data[field] = value;
      }
      stamps[field] = remoteMs;
    }
  }
  return RecordMergePlan(
    data: data,
    fieldTimestamps: stamps,
    serverVersion: version,
    serverUpdatedAt: updatedAt,
    tombstoneAt: tombstoneAt,
    history: history,
    reviews: reviews,
    stripFields: strip,
    dropPendingOps: dropPending,
    dataChanged: tombstoneAt != null || !jsonValuesEqual(local.data, data),
  );
}
