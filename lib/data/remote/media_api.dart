import 'package:field_app/data/remote/sync_api.dart';

/// One media upload, in the shape handed to the server client.
///
/// [mediaId] is the idempotency key: the server stores a given [mediaId]
/// once and answers a repeat with the original result.
final class MediaUploadRequest {
  const MediaUploadRequest({
    required this.mediaId,
    required this.recordId,
    required this.fieldName,
    required this.mimeType,
    required this.byteSize,
    required this.localPath,
  });

  final String mediaId;
  final String recordId;
  final String fieldName;
  final String mimeType;
  final int byteSize;
  final String localPath;

  @override
  String toString() => 'MediaUploadRequest(mediaId: $mediaId)';
}

/// Result of one upload. Expected failures are values.
sealed class MediaOutcome {
  const MediaOutcome();
}

/// The server stored the file (or recognised a repeat of it).
final class MediaUploaded extends MediaOutcome {
  const MediaUploaded({required this.serverMediaId});
  final String serverMediaId;
}

/// The server permanently refused the file (a 4xx other than 408/429).
final class MediaRejected extends MediaOutcome {
  const MediaRejected({required this.statusCode, this.reason = ''});
  final int statusCode;
  final String reason;
}

/// The upload may succeed later.
final class MediaRetryLater extends MediaOutcome {
  const MediaRetryLater({this.reason = '', this.statusCode, this.retryAfter});
  final String reason;
  final int? statusCode;
  final Duration? retryAfter;
}

/// The media half of the server API (POST /v1/media, resumable).
abstract interface class MediaApi {
  Future<MediaOutcome> upload(MediaUploadRequest request);
}

MediaOutcome classifyMediaFailure(
  int statusCode, {
  String reason = '',
  Duration? retryAfter,
}) {
  final PushOutcome outcome = classifyFailure(
    statusCode,
    reason: reason,
    retryAfter: retryAfter,
  );
  return switch (outcome) {
    final PushRejected r => MediaRejected(
      statusCode: r.statusCode,
      reason: r.reason,
    ),
    final PushRetryLater r => MediaRetryLater(
      reason: r.reason,
      statusCode: r.statusCode,
      retryAfter: r.retryAfter,
    ),
    PushAck() => throw StateError('a failure cannot be an acknowledgement'),
  };
}
