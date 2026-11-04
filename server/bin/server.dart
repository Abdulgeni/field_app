import 'dart:convert';
import 'dart:io';

import 'package:shelf/shelf.dart';
import 'package:shelf/shelf_io.dart' as shelf_io;
import 'package:shelf_router/shelf_router.dart';
import 'package:sqlite3/sqlite3.dart';

const int _port = 8080;
const int _version = 1;

void main(List<String> args) async {
  final String dbPath = Platform.environment['SERVER_DB'] ?? '/tmp/field_app_server.db';
  final Database db = sqlite3.open(dbPath);

  db.execute('''
    CREATE TABLE IF NOT EXISTS entities (
      id TEXT NOT NULL,
      entity_type TEXT NOT NULL,
      server_version INTEGER NOT NULL,
      server_updated_at INTEGER NOT NULL,
      deleted INTEGER NOT NULL DEFAULT 0,
      fields_json TEXT NOT NULL,
      field_timestamps_json TEXT NOT NULL,
      PRIMARY KEY (id, entity_type)
    )
  ''');

  db.execute('''
    CREATE TABLE IF NOT EXISTS applied_ops (
      op_id TEXT PRIMARY KEY,
      applied_at INTEGER NOT NULL,
      result_json TEXT NOT NULL
    )
  ''');

  db.execute('''
    CREATE TABLE IF NOT EXISTS global_sequence (
      seq INTEGER PRIMARY KEY AUTOINCREMENT,
      entity_id TEXT NOT NULL,
      entity_type TEXT NOT NULL,
      server_updated_at INTEGER NOT NULL
    )
  ''');

  final Router router = Router();

  router.get('/v1/ping', (Request req) {
    return Response.ok(jsonEncode(<String, Object?>{'ok': true, 'version': _version}));
  });

  router.post('/v1/ops', (Request req) async {
    final Map<String, Object?> body = jsonDecode(await req.readAsString()) as Map<String, Object?>;
    final List<Object?> ops = body['ops'] as List<Object?>? ?? <Object?>[];
    final List<Map<String, Object?>> results = <Map<String, Object?>>[];

    for (final Object? opObj in ops) {
      final Map<String, Object?> op = opObj as Map<String, Object?>;
      final String opId = op['opId'] as String;
      final String entityId = op['entityId'] as String;
      final String entityType = op['entityType'] as String;
      final String opType = op['opType'] as String;
      final Map<String, Object?> payload = (op['payload'] as Map<String, Object?>?) ?? <String, Object?>{};

      // Idempotency: if we already applied this op, return the cached result.
      final ResultSet cached = db.select('SELECT result_json FROM applied_ops WHERE op_id = ?', <Object?>[opId]);
      if (cached.isNotEmpty) {
        results.add(jsonDecode(cached.first['result_json'] as String) as Map<String, Object?>);
        continue;
      }

      // Look up current version.
      final ResultSet existing = db.select(
        'SELECT server_version, server_updated_at, deleted, fields_json, field_timestamps_json FROM entities WHERE id = ? AND entity_type = ?',
        <Object?>[entityId, entityType],
      );

      final int now = DateTime.now().millisecondsSinceEpoch;
      int newVersion;
      Map<String, Object?> newFields;
      Map<String, Object?> newTimestamps;

      if (existing.isEmpty) {
        if (opType == 'delete') {
          // Delete of non-existent entity is a no-op success.
          newVersion = 1;
          newFields = <String, Object?>{};
          newTimestamps = <String, Object?>{};
        } else {
          newVersion = 1;
          newFields = Map<String, Object?>.from(payload);
          newTimestamps = <String, Object?>{for (final String k in newFields.keys) k: now};
        }
      } else {
        final int currentVersion = existing.first['server_version'] as int;
        newVersion = currentVersion + 1;
        newFields = jsonDecode(existing.first['fields_json'] as String) as Map<String, Object?>;
        newTimestamps = jsonDecode(existing.first['field_timestamps_json'] as String) as Map<String, Object?>;

        if (opType == 'delete') {
          // deletes win — keep fields for history but mark deleted
        } else if (opType == 'update') {
          for (final MapEntry<String, Object?> e in payload.entries) {
            newFields[e.key] = e.value;
            newTimestamps[e.key] = now;
          }
        }
      }

      final bool deleted = opType == 'delete' ? true : (existing.isNotEmpty ? existing.first['deleted'] == 1 : false);

      db.execute(
        'INSERT OR REPLACE INTO entities (id, entity_type, server_version, server_updated_at, deleted, fields_json, field_timestamps_json) VALUES (?, ?, ?, ?, ?, ?, ?)',
        <Object?>[
          entityId, entityType, newVersion, now, deleted ? 1 : 0,
          jsonEncode(newFields), jsonEncode(newTimestamps),
        ],
      );

      db.execute('INSERT INTO global_sequence (entity_id, entity_type, server_updated_at) VALUES (?, ?, ?)',
        <Object?>[entityId, entityType, now]);

      final Map<String, Object?> result = <String, Object?>{
        'opId': opId,
        'entityId': entityId,
        'serverVersion': newVersion,
        'serverUpdatedAt': now,
        'status': 'applied',
      };

      db.execute('INSERT INTO applied_ops (op_id, applied_at, result_json) VALUES (?, ?, ?)',
        <Object?>[opId, now, jsonEncode(result)]);

      results.add(result);
    }

    return Response.ok(jsonEncode(<String, Object?>{'results': results}));
  });

  router.get('/v1/changes', (Request req) {
    final String cursorParam = req.url.queryParameters['cursor'] ?? '0';
    final int since = int.tryParse(cursorParam) ?? 0;

    final ResultSet changes = db.select('''
      SELECT gs.seq, gs.entity_id, gs.entity_type, e.server_version, e.server_updated_at, e.deleted, e.fields_json, e.field_timestamps_json
      FROM global_sequence gs
      JOIN entities e ON e.id = gs.entity_id AND e.entity_type = gs.entity_type
      WHERE gs.seq > ?
      ORDER BY gs.seq ASC
      LIMIT 100
    ''', <Object?>[since]);

    final List<Map<String, Object?>> result = <Map<String, Object?>>[];
    int nextCursor = since;
    for (final Row row in changes) {
      result.add(<String, Object?>{
        'seq': row['seq'],
        'entityId': row['entity_id'],
        'entityType': row['entity_type'],
        'serverVersion': row['server_version'],
        'serverUpdatedAt': row['server_updated_at'],
        'deleted': row['deleted'] == 1,
        'fields': jsonDecode(row['fields_json'] as String),
        'fieldTimestamps': jsonDecode(row['field_timestamps_json'] as String),
      });
      nextCursor = row['seq'] as int;
    }

    return Response.ok(jsonEncode(<String, Object?>{
      'changes': result,
      'nextCursor': nextCursor,
    }));
  });

  router.post('/v1/media', (Request req) async {
    return Response.ok(jsonEncode(<String, Object?>{'mediaId': 'stub', 'status': 'uploaded'}));
  });

  final Handler handler = const Pipeline()
      .addMiddleware(logRequests())
      .addHandler(router.call);

  final HttpServer server = await shelf_io.serve(handler, InternetAddress.anyIPv4, _port);
  stderr.writeln('Server listening on http://${server.address.host}:${server.port}');
  stderr.writeln('DB: $dbPath');
}
