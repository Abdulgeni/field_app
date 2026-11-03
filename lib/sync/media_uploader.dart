// ignore_for_file: prefer_initializing_formals
import 'dart:math';

import 'package:field_app/core/clock/clock.dart';
import 'package:field_app/core/logging/app_logger.dart';
import 'package:field_app/data/db/app_database.dart';
import 'package:field_app/data/media/media_file_store.dart';
import 'package:field_app/data/remote/media_api.dart';
import 'package:field_app/sync/backoff.dart';
import 'package:field_app/sync/media_store.dart';

/// Why a media upload loop ended.
enum MediaStop { queueEmpty, waiting, limitReached, persistFailure }

final class MediaSummary {
  const MediaSummary({
    required this.uploaded,
    required this.failed,
    required this.retriesScheduled,
    required this.stop,
    this.nextAttemptAt,
  });
  final int uploaded;
  final int failed;
  final int retriesScheduled;
  final MediaStop stop;
  final DateTime? nextAttemptAt;
}

class _MediaPass {
  const _MediaPass(
    this.uploaded,
    this.failed,
    this.retries,
    this.stop,
    this.nextAttemptAt,
  );
  final int uploaded;
  final int failed;
  final int retries;
  final MediaStop stop;
  final DateTime? nextAttemptAt;
}

/// Uploads photos, independently of form sync.
///
/// Single-flight; one failing photo never blocks others; uploaded only
/// after confirmation is persisted, then the local file is deleted.
final class MediaUploader {
  MediaUploader({
    required MediaStore store,
    required MediaApi api,
    required MediaFileStore files,
    required Clock clock,
    required Random random,
    BackoffPolicy policy = const BackoffPolicy(),
    int? maxPerDrain,
  }) : _store = store,
       _api = api,
       _files = files,
       _clock = clock,
       _random = random,
       _policy = policy,
       _maxPerDrain = maxPerDrain;

  final MediaStore _store;
  final MediaApi _api;
  final MediaFileStore _files;
  final Clock _clock;
  final Random _random;
  final BackoffPolicy _policy;
  final int? _maxPerDrain;
  final AppLogger _log = AppLogger('sync.media');

  Future<MediaSummary>? _running;
  bool _rerun = false;
  bool _recovered = false;
  int _loopsStarted = 0;

  int get loopsStarted => _loopsStarted;

  Future<MediaSummary> drain() {
    final Future<MediaSummary>? running = _running;
    if (running != null) {
      _rerun = true;
      return running;
    }
    _loopsStarted++;
    final Future<MediaSummary> loop = _runLoop();
    _running = loop;
    return loop;
  }

  Future<int> recoverAfterCrash() async {
    if (_running != null) {
      throw StateError('cannot recover while an upload loop is running');
    }
    final int count = await _store.recoverUploading();
    _recovered = true;
    return count;
  }

  Future<MediaSummary> _runLoop() async {
    int uploaded = 0;
    int failed = 0;
    int retries = 0;
    MediaStop stop = MediaStop.queueEmpty;
    DateTime? next;
    try {
      if (!_recovered) {
        await _store.recoverUploading();
        _recovered = true;
      }
      do {
        _rerun = false;
        final _MediaPass pass = await _pass();
        uploaded += pass.uploaded;
        failed += pass.failed;
        retries += pass.retries;
        stop = pass.stop;
        next = pass.nextAttemptAt;
      } while (_rerun);
      return MediaSummary(
        uploaded: uploaded,
        failed: failed,
        retriesScheduled: retries,
        stop: stop,
        nextAttemptAt: next,
      );
    } finally {
      _running = null;
    }
  }

  Future<_MediaPass> _pass() async {
    int uploaded = 0;
    int failed = 0;
    int retries = 0;
    int handled = 0;
    while (true) {
      final int? limit = _maxPerDrain;
      if (limit != null && handled >= limit) {
        return _MediaPass(
          uploaded,
          failed,
          retries,
          MediaStop.limitReached,
          null,
        );
      }
      final MediaPick pick = await _store.pickNext(_clock.now());
      final MediaAsset? asset = pick.asset;
      if (asset == null) {
        final DateTime? wake = pick.nextWake;
        return _MediaPass(
          uploaded,
          failed,
          retries,
          wake == null ? MediaStop.queueEmpty : MediaStop.waiting,
          wake,
        );
      }
      handled++;
      if (!await _store.markUploading(asset)) continue;
      final int attempt = asset.attemptCount + 1;
      final Map<String, Object?> fields = <String, Object?>{
        'mediaId': asset.id,
        'attemptCount': attempt,
      };
      if (!await _files.exists(asset.localPath)) {
        await _store.markFailed(asset, 'The photo file is missing');
        failed++;
        _log.warning('photo file missing', fields: fields);
        continue;
      }
      final MediaOutcome outcome = await _send(asset);
      switch (outcome) {
        case final MediaUploaded done:
          try {
            await _store.markUploaded(asset, done.serverMediaId);
          } on Object catch (error) {
            _log.severe(
              'upload confirmation could not be persisted: '
              '${error.runtimeType}',
              fields: fields,
            );
            final DateTime retryAt = _clock.now().add(
              computeBackoff(
                attemptCount: attempt,
                policy: _policy,
                random: _random,
              ),
            );
            await _tryScheduleRetry(asset, retryAt);
            return _MediaPass(
              uploaded,
              failed,
              retries + 1,
              MediaStop.persistFailure,
              retryAt,
            );
          }
          uploaded++;
          _log.info('photo uploaded', fields: fields);
          await _deleteLocalFile(asset);
        case final MediaRejected rejected:
          await _store.markFailed(asset, _rejectionReason(rejected));
          failed++;
          _log.warning(
            'photo rejected',
            fields: <String, Object?>{
              ...fields,
              'statusCode': rejected.statusCode,
            },
          );
        case final MediaRetryLater retry:
          final Duration delay = computeBackoff(
            attemptCount: attempt,
            policy: _policy,
            random: _random,
            retryAfter: retry.retryAfter,
          );
          await _store.scheduleRetry(
            asset,
            nextAttemptAt: _clock.now().add(delay),
            reason: _retryReason(retry),
          );
          retries++;
          _log.info(
            'photo will be retried',
            fields: <String, Object?>{
              ...fields,
              'statusCode': retry.statusCode,
              'durationMs': delay.inMilliseconds,
            },
          );
      }
    }
  }

  Future<MediaOutcome> _send(MediaAsset asset) async {
    try {
      return await _api.upload(
        MediaUploadRequest(
          mediaId: asset.id,
          recordId: asset.recordId,
          fieldName: asset.fieldName,
          mimeType: asset.mimeType,
          byteSize: asset.byteSize,
          localPath: asset.localPath,
        ),
      );
    } on Object catch (error) {
      return MediaRetryLater(reason: error.runtimeType.toString());
    }
  }

  Future<void> _tryScheduleRetry(MediaAsset asset, DateTime at) async {
    try {
      await _store.scheduleRetry(
        asset,
        nextAttemptAt: at,
        reason: 'could not record the server confirmation',
      );
    } on Object catch (error) {
      _log.severe('could not reschedule photo: ${error.runtimeType}');
    }
  }

  Future<void> _deleteLocalFile(MediaAsset asset) async {
    try {
      await _files.delete(asset.localPath);
    } on Object catch (error) {
      _log.warning(
        'could not remove uploaded photo file: ${error.runtimeType}',
        fields: <String, Object?>{'mediaId': asset.id},
      );
    }
  }

  String _rejectionReason(MediaRejected rejected) {
    final String text = rejected.reason.trim();
    return text.isEmpty
        ? 'HTTP ${rejected.statusCode}'
        : 'HTTP ${rejected.statusCode}: $text';
  }

  String _retryReason(MediaRetryLater retry) {
    final String text = retry.reason.trim();
    if (text.isNotEmpty) return text;
    final int? code = retry.statusCode;
    return code == null ? 'network error' : 'HTTP $code';
  }
}
