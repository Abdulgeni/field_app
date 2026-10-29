import 'dart:io';

abstract interface class ReachabilityProbe {
  Future<bool> ping();
}

final class HttpPingProbe implements ReachabilityProbe {
  HttpPingProbe({
    required this.pingUri,
    this.timeout = const Duration(seconds: 5),
    HttpClient Function()? clientFactory,
  }) : _clientFactory = clientFactory ?? (() => HttpClient());

  final Uri pingUri;
  final Duration timeout;
  final HttpClient Function() _clientFactory;

  @override
  Future<bool> ping() async {
    final HttpClient client = _clientFactory()..connectionTimeout = timeout;
    try {
      final HttpClientRequest request = await client
          .getUrl(pingUri)
          .timeout(timeout);
      request.followRedirects = false;
      final HttpClientResponse response = await request.close().timeout(
        timeout,
      );
      await response.drain<void>().timeout(timeout);
      return response.statusCode >= 200 && response.statusCode < 300;
    } on Object {
      return false;
    } finally {
      client.close(force: true);
    }
  }
}
