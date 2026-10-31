import 'dart:async';
import 'dart:io';

import 'package:field_app/data/maps/tile_fetcher.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late HttpServer server;
  late List<HttpRequest> seen;
  late Uri uri;

  Future<void> serve(FutureOr<void> Function(HttpRequest r) handler) async {
    server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
    uri = Uri.parse('http://127.0.0.1:${server.port}/5/3/2.png');
    seen = <HttpRequest>[];
    server.listen((HttpRequest r) async {
      seen.add(r);
      await handler(r);
    });
  }

  Future<void> status(HttpRequest r, int code) async {
    r.response.statusCode = code;
    await r.response.close();
  }

  HttpTileFetcher fetcher() => HttpTileFetcher(
        userAgent: 'FieldApp/test',
        timeout: const Duration(milliseconds: 600),
      );

  tearDown(() => server.close(force: true));

  test('200 returns the bytes and sends the User-Agent', () async {
    await serve((HttpRequest r) async {
      r.response.add(<int>[1, 2, 3, 4]);
      await r.response.close();
    });
    final HttpTileFetcher f = fetcher();
    addTearDown(f.close);
    final TileFetchResult result = await f.fetch(uri);
    expect(result, isA<TileBytes>());
    expect((result as TileBytes).bytes, <int>[1, 2, 3, 4]);
    expect(seen.single.headers.value(HttpHeaders.userAgentHeader),
        'FieldApp/test');
  });

  test('204 and 404 mean the tile does not exist', () async {
    await serve((HttpRequest r) => status(r, 404));
    final HttpTileFetcher f = fetcher();
    addTearDown(f.close);
    expect(await f.fetch(uri), isA<TileMissing>());
    await server.close(force: true);
    await serve((HttpRequest r) => status(r, 204));
    expect(await f.fetch(uri), isA<TileMissing>());
  });

  test('408, 429 and 5xx are retryable failures', () async {
    final HttpTileFetcher f = fetcher();
    addTearDown(f.close);
    for (final int code in <int>[408, 429, 500, 503]) {
      await serve((HttpRequest r) => status(r, code));
      final TileFetchResult result = await f.fetch(uri);
      expect(result, isA<TileFailure>(), reason: 'HTTP $code');
      expect((result as TileFailure).retryable, isTrue, reason: 'HTTP $code');
      expect(result.reason, 'HTTP $code');
      await server.close(force: true);
    }
    await serve((HttpRequest r) => status(r, 200));
  });

  test('403 and redirects are permanent failures not followed', () async {
    final HttpTileFetcher f = fetcher();
    addTearDown(f.close);
    await serve((HttpRequest r) => status(r, 403));
    final TileFetchResult blocked = await f.fetch(uri);
    await server.close(force: true);
    await serve((HttpRequest r) async {
      r.response.statusCode = HttpStatus.found;
      r.response.headers.set(HttpHeaders.locationHeader, '/elsewhere');
      await r.response.close();
    });
    final TileFetchResult redirected = await f.fetch(uri);
    expect((blocked as TileFailure).retryable, isFalse);
    expect((redirected as TileFailure).retryable, isFalse);
    expect(seen, hasLength(1));
  });

  test('a refused connection is a retryable failure', () async {
    await serve((HttpRequest r) => status(r, 200));
    await server.close(force: true);
    final HttpTileFetcher f = fetcher();
    addTearDown(f.close);
    final TileFetchResult result = await f.fetch(uri);
    expect(result, isA<TileFailure>());
    expect((result as TileFailure).retryable, isTrue);
  });
}
