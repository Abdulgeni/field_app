import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:field_app/data/db/enums.dart';
import 'package:field_app/data/remote/pull_api.dart';
import 'package:field_app/data/remote/sync_api.dart';

/// HTTP-backed [SyncApi] + [PullApi] that talks to the real server.
class HttpSyncApi implements SyncApi, PullApi {
  HttpSyncApi({required String baseUrl, Duration? timeout})
    : _baseUrl = baseUrl.endsWith('/')
          ? baseUrl.substring(0, baseUrl.length - 1)
          : baseUrl,
      _timeout = timeout ?? const Duration(seconds: 15);

  final String _baseUrl;
  final Duration _timeout;
  final HttpClient _client = HttpClient();

  @override
  Future<PushOutcome> push(PushRequest request) async {
    try {
      final HttpClientRequest req = await _client
          .postUrl(Uri.parse('$_baseUrl/v1/ops'))
          .timeout(_timeout);
      req.headers.contentType = ContentType.json;
      req.write(
        jsonEncode(<String, Object?>{
          'ops': <Object?>[
            <String, Object?>{
              'opId': request.opId,
              'entityType': request.entityType.name,
              'entityId': request.entityId,
              'opType': request.opType.name,
              'payload': request.payload,
              'baseServerVersion': request.baseServerVersion,
              'clientTs': request.clientTs.millisecondsSinceEpoch,
              'deviceId': request.deviceId,
              'userId': request.userId,
              'appVersion': request.appVersion,
            },
          ],
        }),
      );

      final HttpClientResponse response = await req.close().timeout(_timeout);
      if (response.statusCode != 200) {
        final int code = response.statusCode;
        if (code >= 400 && code < 500 && code != 408 && code != 429) {
          return PushRejected(reason: 'HTTP $code', statusCode: code);
        }
        return PushRetryLater(reason: 'HTTP $code', statusCode: code);
      }

      final Map<String, Object?> body = jsonDecode(
        await response.transform(utf8.decoder).join(),
      ) as Map<String, Object?>;
      final List<Object?> results =
          body['results'] as List<Object?>? ?? <Object?>[];
      if (results.isEmpty) {
        return const PushRetryLater(reason: 'empty result');
      }

      final Map<String, Object?> r = results.first as Map<String, Object?>;
      return PushAck(
        serverVersion: r['serverVersion'] as int? ?? 1,
        serverTs: DateTime.fromMillisecondsSinceEpoch(
          r['serverUpdatedAt'] as int? ?? 0,
        ),
      );
    } on Object catch (e) {
      return PushRetryLater(reason: 'network: ${e.runtimeType}');
    }
  }

  @override
  Future<PullPage> pull({String? cursor, int limit = 100}) async {
    try {
      final String cursorParam = cursor ?? '';
      final HttpClientRequest req = await _client
          .getUrl(
            Uri.parse('$_baseUrl/v1/changes?cursor=$cursorParam&limit=$limit'),
          )
          .timeout(_timeout);
      final HttpClientResponse response = await req.close().timeout(_timeout);
      if (response.statusCode != 200) {
        throw HttpException('pull failed: ${response.statusCode}');
      }
      final Map<String, Object?> body = jsonDecode(
        await response.transform(utf8.decoder).join(),
      ) as Map<String, Object?>;
      final List<Object?> changes =
          body['changes'] as List<Object?>? ?? <Object?>[];

      final List<RemoteChange> parsed = <RemoteChange>[];
      for (final Object? c in changes) {
        final Map<String, Object?> m = c as Map<String, Object?>;
        parsed.add(
          RemoteChange(
            entityType: EntityType.values.firstWhere(
              (EntityType e) => e.name == m['entityType'],
              orElse: () => EntityType.fieldRecord,
            ),
            entityId: m['entityId'] as String,
            opType: (m['deleted'] as bool? ?? false)
                ? OutboxOpType.delete
                : OutboxOpType.update,
            serverVersion: m['serverVersion'] as int? ?? 1,
            serverTs: DateTime.fromMillisecondsSinceEpoch(
              m['serverUpdatedAt'] as int? ?? 0,
            ),
            deviceId: 'remote',
            userId: 'remote',
            fields:
                (m['fields'] as Map<Object?, Object?>?)?.map(
                  (Object? k, Object? v) => MapEntry(k.toString(), v),
                ) ??
                <String, Object?>{},
          ),
        );
      }

      return PullPage(
        changes: parsed,
        nextCursor: body['nextCursor']?.toString(),
        hasMore: changes.length >= limit,
      );
    } on Object catch (e) {
      throw HttpException('pull failed: ${e.runtimeType}');
    }
  }
}
