// ignore_for_file: prefer_initializing_formals
import 'package:field_app/core/logging/app_logger.dart';
import 'package:field_app/data/db/app_database.dart';
import 'package:field_app/data/remote/pull_api.dart';
import 'package:field_app/sync/remote_applier.dart';

enum PullStop { caughtUp, missingParent, failed, pageLimit }

final class PullSummary {
  const PullSummary({
    required this.applied,
    required this.ignored,
    required this.stop,
  });
  final int applied;
  final int ignored;
  final PullStop stop;
}

/// Fetches remote changes page by page and applies them.
///
/// The cursor is saved only AFTER every change of a page is applied, so a
/// crash replays at most one page. Never throws.
final class PullWorker {
  PullWorker({
    required AppDatabase db,
    required PullApi api,
    required RemoteApplier applier,
    this.pageSize = 100,
    this.maxPages = 100,
  }) : _db = db,
       _api = api,
       _applier = applier;

  static const String cursorKey = 'pull_cursor';

  final int pageSize;
  final int maxPages;
  final AppDatabase _db;
  final PullApi _api;
  final RemoteApplier _applier;
  final AppLogger _log = AppLogger('sync.pull');

  Future<PullSummary> pull() async {
    int applied = 0;
    int ignored = 0;
    try {
      String? cursor = await _readCursor();
      for (int pageNo = 0; pageNo < maxPages; pageNo++) {
        final PullPage page = await _api.pull(cursor: cursor, limit: pageSize);
        for (final RemoteChange change in page.changes) {
          final ApplyResult result = await _applier.apply(change);
          switch (result) {
            case ApplyResult.applied:
              applied++;
            case ApplyResult.ignored:
              ignored++;
            case ApplyResult.missingParent:
              _log.warning(
                'pull stopped: a record arrived before its form',
                fields: <String, Object?>{'count': applied},
              );
              return PullSummary(
                applied: applied,
                ignored: ignored,
                stop: PullStop.missingParent,
              );
          }
        }
        final String? next = page.nextCursor;
        if (next != null && next != cursor) {
          await _saveCursor(next);
          cursor = next;
        }
        if (!page.hasMore || page.changes.isEmpty) {
          _log.info(
            'pull finished',
            fields: <String, Object?>{'count': applied},
          );
          return PullSummary(
            applied: applied,
            ignored: ignored,
            stop: PullStop.caughtUp,
          );
        }
      }
      return PullSummary(
        applied: applied,
        ignored: ignored,
        stop: PullStop.pageLimit,
      );
    } on Object catch (error) {
      _log.warning('pull failed: ${error.runtimeType}');
      return PullSummary(
        applied: applied,
        ignored: ignored,
        stop: PullStop.failed,
      );
    }
  }

  Future<String?> _readCursor() async {
    final AppMetaData? row = await (_db.select(
      _db.appMeta,
    )..where((t) => t.entryKey.equals(cursorKey))).getSingleOrNull();
    final String? value = row?.entryValue;
    return value == null || value.isEmpty ? null : value;
  }

  Future<void> _saveCursor(String cursor) async {
    await _db
        .into(_db.appMeta)
        .insertOnConflictUpdate(
          AppMetaCompanion.insert(entryKey: cursorKey, entryValue: cursor),
        );
  }
}
