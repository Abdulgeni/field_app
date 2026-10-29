import 'dart:async';
import 'dart:io';

import 'package:field_app/sync/triggers/reachability_probe.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late HttpServer server;
  late List<String> requests;
  late Uri pingUri;

  Future<void> serve(FutureOr<void> Function(HttpRequest r) handler) async {
    server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
    pingUri = Uri.parse('http://127.0.0.1:${server.port}/v1/ping');
    requests = <String>[];
    server.listen((HttpRequest r) async {
      requests.add('${r.method} ${r.uri.path}');
      await handler(r);
    });
  }

  tearDown(() => server.close(force: true));

  HttpPingProbe probe({Duration timeout = const Duration(seconds: 2)}) =>
      HttpPingProbe(pingUri: pingUri, timeout: timeout);

  Future<void> respondWith(HttpRequest r, int status) async {
    r.response.statusCode = status;
    await r.response.close();
  }

  test('2xx means reachable', () async {
    await serve((HttpRequest r) => respondWith(r, 204));
    expect(await probe().ping(), isTrue);
    expect(requests, <String>['GET /v1/ping']);
  });

  test('server and client errors unreachable', () async {
    await serve((HttpRequest r) => respondWith(r, 503));
    expect(await probe().ping(), isFalse);
    await server.close(force: true);
    await serve((HttpRequest r) => respondWith(r, 404));
    expect(await probe().ping(), isFalse);
  });

  test('connection refused unreachable', () async {
    await serve((HttpRequest r) => respondWith(r, 204));
    await server.close(force: true);
    expect(await probe().ping(), isFalse);
  });

  test('never-answering server times out', () async {
    final List<HttpRequest> held = <HttpRequest>[];
    await serve(held.add);
    final bool ok = await probe(timeout: const Duration(milliseconds: 300))
        .ping();
    expect(ok, isFalse);
  });
}
