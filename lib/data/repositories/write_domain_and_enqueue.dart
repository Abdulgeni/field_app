// ignore_for_file: prefer_initializing_formals
import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:field_app/core/clock/clock.dart';
import 'package:field_app/core/ids/id_generator.dart';
import 'package:field_app/data/db/app_database.dart';
import 'package:field_app/data/db/enums.dart';

/// Who and what made a change, copied onto every outbox row.
final class Provenance {
  const Provenance({
    required this.deviceId,
    required this.userId,
    required this.appVersion,
  });
  final String deviceId;
  final String userId;
  final String appVersion;
}

typedef ProvenanceSource = Provenance Function();

/// Description of the outbox row that must accompany a domain write.
final class OutboxDraft {
  const OutboxDraft({
    required this.entityType,
    required this.entityId,
    required this.opType,
    required this.payload,
    this.baseServerVersion,
  });
  final EntityType entityType;
  final String entityId;
  final OutboxOpType opType;
  final Map<String, Object?> payload;
  final int? baseServerVersion;
}

/// What a domain write returns: its result plus the outbox row that
/// must be committed with it.
final class DomainChange<T> {
  const DomainChange({required this.result, required this.outbox});
  final T result;
  final OutboxDraft outbox;
}

/// Thrown from a write body to say nothing changed.
final class NothingToWrite implements Exception {
  const NothingToWrite();
  @override
  String toString() => 'NothingToWrite';
}

/// The single path from a local domain write to the outbox.
final class OutboxWriter {
  OutboxWriter({
    required AppDatabase db,
    required Clock clock,
    required IdGenerator ids,
    required ProvenanceSource provenance,
  }) : _db = db,
       _clock = clock,
       _ids = ids,
       _provenance = provenance;

  final AppDatabase _db;
  final Clock _clock;
  final IdGenerator _ids;
  final ProvenanceSource _provenance;

  Future<T> writeDomainAndEnqueue<T>(Future<DomainChange<T>> Function() body) {
    return _db.transaction(() async {
      final DomainChange<T> change = await body();
      final OutboxDraft draft = change.outbox;
      final Provenance who = _provenance();
      await _db
          .into(_db.outboxOps)
          .insert(
            OutboxOpsCompanion.insert(
              opId: _ids.newId(),
              entityType: draft.entityType,
              entityId: draft.entityId,
              opType: draft.opType,
              payload: jsonEncode(draft.payload),
              clientTs: _clock.now(),
              baseServerVersion: Value<int?>(draft.baseServerVersion),
              deviceId: who.deviceId,
              userId: who.userId,
              appVersion: who.appVersion,
            ),
          );
      return change.result;
    });
  }
}
