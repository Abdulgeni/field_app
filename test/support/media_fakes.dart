import 'dart:async';
import 'dart:collection';
import 'dart:io';
import 'dart:typed_data';

import 'package:drift/drift.dart' show Value;
import 'package:field_app/data/db/app_database.dart';
import 'package:field_app/data/media/image_compressor.dart';
import 'package:field_app/data/media/media_file_store.dart';
import 'package:field_app/data/remote/media_api.dart';
import 'package:field_app/data/repositories/media_repository.dart';
import 'package:field_app/domain/image_format.dart';

import 'fakes.dart';
import 'test_env.dart';

List<int> fakeWebpBytes([int payload = 32]) => <int>[
  0x52,
  0x49,
  0x46,
  0x46,
  0,
  0,
  0,
  0,
  0x57,
  0x45,
  0x42,
  0x50,
  ...List<int>.filled(payload, 7),
];

final class FakeImageCompressor implements ImageCompressor {
  List<int> bytes = fakeWebpBytes();
  String mime = mimeWebp;
  Object? failure;
  int calls = 0;

  @override
  Future<CompressedImage> compress(String sourcePath) async {
    calls++;
    final Object? error = failure;
    if (error != null) throw error;
    return CompressedImage(bytes: Uint8List.fromList(bytes), mimeType: mime);
  }
}

enum MediaFakeBehavior { ok, timeout, reject, retryLater }

final class MediaFakeStep {
  const MediaFakeStep._(this.behavior, {this.statusCode = 0, this.reason = ''});
  const MediaFakeStep.ok() : this._(MediaFakeBehavior.ok);
  const MediaFakeStep.timeout() : this._(MediaFakeBehavior.timeout);
  const MediaFakeStep.reject(int code, {String reason = ''})
    : this._(MediaFakeBehavior.reject, statusCode: code, reason: reason);
  const MediaFakeStep.retryLater(int code)
    : this._(MediaFakeBehavior.retryLater, statusCode: code);
  final MediaFakeBehavior behavior;
  final int statusCode;
  final String reason;
}

final class FakeMediaApi implements MediaApi {
  final Queue<MediaFakeStep> script = Queue<MediaFakeStep>();
  final List<String> uploadLog = <String>[];
  final Map<String, String> stored = <String, String>{};
  Completer<void>? gate;
  int maxConcurrent = 0;
  int _concurrent = 0;

  @override
  Future<MediaOutcome> upload(MediaUploadRequest request) async {
    uploadLog.add(request.mediaId);
    _concurrent++;
    if (_concurrent > maxConcurrent) maxConcurrent = _concurrent;
    try {
      final Completer<void>? pending = gate;
      if (pending != null) await pending.future;
      final MediaFakeStep step = script.isEmpty
          ? const MediaFakeStep.ok()
          : script.removeFirst();
      switch (step.behavior) {
        case MediaFakeBehavior.ok:
          final String serverId = stored.putIfAbsent(
            request.mediaId,
            () => 'srv-${request.mediaId}',
          );
          return MediaUploaded(serverMediaId: serverId);
        case MediaFakeBehavior.timeout:
          throw TimeoutException('scripted timeout');
        case MediaFakeBehavior.reject:
          return classifyMediaFailure(step.statusCode, reason: step.reason);
        case MediaFakeBehavior.retryLater:
          return classifyMediaFailure(step.statusCode);
      }
    } finally {
      _concurrent--;
    }
  }
}

final class MediaTestEnv {
  MediaTestEnv._({
    required this.base,
    required this.dir,
    required this.files,
    required this.compressor,
    required this.repo,
  });

  factory MediaTestEnv.create() {
    final TestEnv base = TestEnv.create();
    final Directory dir = Directory.systemTemp.createTempSync(
      'field_app_media_test_',
    );
    final MediaFileStore files = MediaFileStore(
      root: () async => Directory('${dir.path}/media'),
    );
    final FakeImageCompressor compressor = FakeImageCompressor();
    final MediaRepository repo = MediaRepository(
      db: base.db,
      compressor: compressor,
      files: files,
      clock: base.clock,
      ids: SequentialIdGenerator(prefix: 'm'),
    );
    return MediaTestEnv._(
      base: base,
      dir: dir,
      files: files,
      compressor: compressor,
      repo: repo,
    );
  }

  final TestEnv base;
  final Directory dir;
  final MediaFileStore files;
  final FakeImageCompressor compressor;
  final MediaRepository repo;

  AppDatabase get db => base.db;

  Future<String> newRecord({bool acked = true}) async {
    final String formId = await base.forms.createForm(
      name: 'Survey',
      definitionJson: '{}',
    );
    final String recordId = await base.records.createRecord(
      formId: formId,
      fields: <String, Object?>{'name': 'Ann'},
    );
    if (acked) await ack(recordId);
    return recordId;
  }

  Future<void> ack(String recordId) async {
    await (db.update(db.fieldRecords)..where((t) => t.id.equals(recordId)))
        .write(const FieldRecordsCompanion(serverVersion: Value<int?>(1)));
  }

  Future<String> attach(String recordId, {String fieldName = 'photo'}) {
    return repo.attachPhoto(
      recordId: recordId,
      fieldName: fieldName,
      sourcePath: '/source.jpg',
    );
  }

  Future<MediaAsset> asset(String id) =>
      (db.select(db.mediaAssets)..where((t) => t.id.equals(id))).getSingle();

  Future<void> dispose() async {
    await base.dispose();
    if (dir.existsSync()) dir.deleteSync(recursive: true);
  }
}
