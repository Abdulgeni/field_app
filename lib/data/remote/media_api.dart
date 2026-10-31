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

sealed class MediaOutcome {
  const MediaOutcome();
}

final class MediaUploaded extends MediaOutcome {
  const MediaUploaded({required this.serverMediaId});
  final String serverMediaId;
}

final class MediaRejected extends MediaOutcome {
  const MediaRejected({required this.statusCode, this.reason = ''});
  final int statusCode;
  final String reason;
}

final class MediaRetryLater extends MediaOutcome {
  const MediaRetryLater({this.reason = '', this.statusCode, this.retryAfter});
  final String reason;
  final int? statusCode;
  final Duration? retryAfter;
}

abstract interface class MediaApi {
  Future<MediaOutcome> upload(MediaUploadRequest request);
}

MediaOutcome classifyMediaFailure(
  int statusCode, {
  String reason = '',
  Duration? retryAfter,
}) {
  final PushOutcome outcome =
      classifyFailure(statusCode, reason: reason, retryAfter: retryAfter);
  return switch (outcome) {
    PushRejected r => MediaRejected(statusCode: r.statusCode, reason: r.reason),
    PushRetryLater r => MediaRetryLater(
        reason: r.reason,
        statusCode: r.statusCode,
        retryAfter: r.retryAfter,
      ),
    PushAck() => throw StateError('a failure cannot be an acknowledgement'),
  };
}
