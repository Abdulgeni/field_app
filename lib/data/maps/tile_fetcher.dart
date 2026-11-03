import 'dart:io';
import 'dart:typed_data';

/// Result of fetching one tile. Expected failures are values.
sealed class TileFetchResult {
  const TileFetchResult();
}

/// The tile image.
final class TileBytes extends TileFetchResult {
  const TileBytes(this.bytes);
  final Uint8List bytes;
}

/// Server has no tile there (204/404): normal at coverage edge.
final class TileMissing extends TileFetchResult {
  const TileMissing();
}

/// The fetch failed.
final class TileFailure extends TileFetchResult {
  const TileFailure({required this.retryable, this.reason = ''});
  final bool retryable;
  final String reason;
}

/// Downloads single tiles. An interface so tests need no network.
abstract interface class TileFetcher {
  Future<TileFetchResult> fetch(Uri uri);
}

/// Production [TileFetcher] using `dart:io`'s [HttpClient].
///
/// Identifies the app with a User-Agent (tile providers require it),
/// limits connections per host, follows no redirects, applies timeouts.
/// URLs are never logged.
final class HttpTileFetcher implements TileFetcher {
  HttpTileFetcher({
    required this.userAgent,
    this.timeout = const Duration(seconds: 15),
    this.maxConnections = 2,
    HttpClient Function()? clientFactory,
  }) : _client = (clientFactory ?? (() => HttpClient()))()
         ..maxConnectionsPerHost = maxConnections
         ..connectionTimeout = timeout;

  final String userAgent;
  final Duration timeout;
  final int maxConnections;
  final HttpClient _client;

  @override
  Future<TileFetchResult> fetch(Uri uri) async {
    try {
      final HttpClientRequest request = await _client
          .getUrl(uri)
          .timeout(timeout);
      request.followRedirects = false;
      request.headers.set(HttpHeaders.userAgentHeader, userAgent);
      final HttpClientResponse response = await request.close().timeout(
        timeout,
      );
      final int status = response.statusCode;
      if (status == 200) {
        final BytesBuilder builder = BytesBuilder(copy: false);
        await for (final List<int> chunk in response.timeout(timeout)) {
          builder.add(chunk);
        }
        return TileBytes(builder.takeBytes());
      }
      await response.drain<void>().timeout(timeout);
      if (status == 204 || status == 404) return const TileMissing();
      final bool retryable = status == 408 || status == 429 || status >= 500;
      return TileFailure(retryable: retryable, reason: 'HTTP $status');
    } on Object catch (error) {
      return TileFailure(retryable: true, reason: error.runtimeType.toString());
    }
  }

  void close() => _client.close(force: true);
}
