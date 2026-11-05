// ignore_for_file: prefer_initializing_formals
import 'dart:async';
import 'dart:math';

import 'package:field_app/app/device_identity.dart';
import 'package:field_app/app_version.dart';
import 'package:field_app/core/clock/clock.dart';
import 'package:field_app/core/ids/id_generator.dart';
import 'package:field_app/core/logging/app_logger.dart';
import 'package:field_app/core/logging/redactor.dart';
import 'package:field_app/core/scheduler/scheduler.dart';
import 'package:field_app/data/db/app_database.dart';
import 'package:field_app/data/db/enums.dart';
import 'package:field_app/data/media/image_compressor.dart';
import 'package:field_app/data/media/media_file_store.dart';
import 'package:field_app/data/remote/media_api.dart';
import 'package:field_app/data/remote/http_sync_api.dart';
import 'package:field_app/data/remote/pull_api.dart';
import 'package:field_app/data/remote/sync_api.dart';
import 'package:field_app/data/repositories/form_repository.dart';
import 'package:field_app/data/repositories/media_repository.dart';
import 'package:field_app/data/repositories/record_list_repository.dart';
import 'package:field_app/data/repositories/record_repository.dart';
import 'package:field_app/data/repositories/review_repository.dart';
import 'package:field_app/data/repositories/write_domain_and_enqueue.dart';
import 'package:field_app/sync/media_store.dart';
import 'package:field_app/sync/media_uploader.dart';
import 'package:field_app/sync/outbox_drainer.dart';
import 'package:field_app/sync/outbox_retry.dart';
import 'package:field_app/sync/outbox_store.dart';
import 'package:field_app/sync/pull_worker.dart';
import 'package:field_app/sync/remote_applier.dart';
import 'package:field_app/sync/sync_controller.dart';
import 'package:field_app/sync/sync_coordinator.dart';
import 'package:field_app/sync/triggers/connectivity_source.dart';
import 'package:field_app/sync/triggers/media_signals.dart';
import 'package:field_app/sync/triggers/outbox_signals.dart';
import 'package:field_app/sync/triggers/reachability_probe.dart';
import 'package:field_app/features/media/photo_picker.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final Provider<Clock> clockProvider = Provider<Clock>(
  (Ref ref) => const SystemClock(),
);

final Provider<Redactor> redactorProvider = Provider<Redactor>(
  (Ref ref) => Redactor(),
);

final Provider<AppDatabase> databaseProvider = Provider<AppDatabase>(
  (Ref ref) => throw UnimplementedError(
    'databaseProvider must be overridden at bootstrap',
  ),
);

final Provider<String> deviceIdProvider = Provider<String>(
  (Ref ref) => throw UnimplementedError(
    'deviceIdProvider must be overridden at bootstrap',
  ),
);

final Provider<IdGenerator> idGeneratorProvider = Provider<IdGenerator>(
  (Ref ref) => UuidV7Generator(),
);

final Provider<ProvenanceSource> provenanceSourceProvider =
    Provider<ProvenanceSource>((Ref ref) {
      return () => Provenance(
        deviceId: ref.read(deviceIdProvider),
        userId: localUserId,
        appVersion: kAppVersion,
      );
    });

final Provider<OutboxWriter> outboxWriterProvider = Provider<OutboxWriter>((
  Ref ref,
) {
  return OutboxWriter(
    db: ref.watch(databaseProvider),
    clock: ref.watch(clockProvider),
    ids: ref.watch(idGeneratorProvider),
    provenance: ref.watch(provenanceSourceProvider),
  );
});

final Provider<FormRepository> formRepositoryProvider =
    Provider<FormRepository>((Ref ref) {
      return FormRepository(
        db: ref.watch(databaseProvider),
        writer: ref.watch(outboxWriterProvider),
        clock: ref.watch(clockProvider),
        ids: ref.watch(idGeneratorProvider),
      );
    });

final Provider<RecordRepository> recordRepositoryProvider =
    Provider<RecordRepository>((Ref ref) {
      return RecordRepository(
        db: ref.watch(databaseProvider),
        writer: ref.watch(outboxWriterProvider),
        clock: ref.watch(clockProvider),
        ids: ref.watch(idGeneratorProvider),
      );
    });

final Provider<RecordListRepository> recordListRepositoryProvider =
    Provider<RecordListRepository>((Ref ref) {
      return RecordListRepository(db: ref.watch(databaseProvider));
    });

final Provider<ReviewRepository> reviewRepositoryProvider =
    Provider<ReviewRepository>((Ref ref) {
      return ReviewRepository(
        db: ref.watch(databaseProvider),
        writer: ref.watch(outboxWriterProvider),
        clock: ref.watch(clockProvider),
        ids: ref.watch(idGeneratorProvider),
      );
    });

final Provider<ImageCompressor> imageCompressorProvider =
    Provider<ImageCompressor>((Ref ref) => const FlutterImageCompressor());

final Provider<MediaFileStore> mediaFileStoreProvider =
    Provider<MediaFileStore>(
      (Ref ref) => MediaFileStore(root: defaultMediaDirectory),
    );

/// Reads SYNC_URL from --dart-define. Returns null when unset (debug demo mode).
final Provider<HttpSyncApi?> syncApiFromEnvProvider = Provider<HttpSyncApi?>((
  Ref ref,
) {
  const String url = String.fromEnvironment('SYNC_URL');
  if (url.isEmpty) return null;
  return HttpSyncApi(baseUrl: url);
});

final Provider<MediaRepository> mediaRepositoryProvider =
    Provider<MediaRepository>((Ref ref) {
      return MediaRepository(
        db: ref.watch(databaseProvider),
        compressor: ref.watch(imageCompressorProvider),
        files: ref.watch(mediaFileStoreProvider),
        clock: ref.watch(clockProvider),
        ids: ref.watch(idGeneratorProvider),
      );
    });

final mediaAssetsProvider = StreamProvider.family<List<MediaAsset>, String>((
  Ref ref,
  String recordId,
) {
  return ref.watch(mediaRepositoryProvider).watchForRecord(recordId);
});

final Provider<PhotoPicker> photoPickerProvider = Provider<PhotoPicker>(
  (Ref ref) => const ImagePickerPhotoPicker(),
);

final StreamProvider<List<FieldForm>> formsProvider =
    StreamProvider<List<FieldForm>>((Ref ref) {
      return ref.watch(formRepositoryProvider).watchForms();
    });

final formProvider = StreamProvider.family<FieldForm?, String>((
  Ref ref,
  String formId,
) {
  return ref.watch(formRepositoryProvider).watchForm(formId);
});

final recordProvider = StreamProvider.family<FieldRecord?, String>((
  Ref ref,
  String recordId,
) {
  return ref.watch(recordRepositoryProvider).watchRecord(recordId);
});

final recordItemsProvider = StreamProvider.family<List<RecordListItem>, String>(
  (Ref ref, String formId) {
    return ref.watch(recordListRepositoryProvider).watchItems(formId);
  },
);

final StreamProvider<List<ManualReviewItem>> openReviewItemsProvider =
    StreamProvider<List<ManualReviewItem>>((Ref ref) {
      return ref.watch(reviewRepositoryProvider).watchOpen();
    });

final StreamProvider<List<ConflictHistory>> conflictHistoryProvider =
    StreamProvider<List<ConflictHistory>>((Ref ref) {
      return ref.watch(reviewRepositoryProvider).watchHistory();
    });

final Provider<ReviewResolver> resolveReviewProvider = Provider<ReviewResolver>(
  (Ref ref) {
    return ref.watch(reviewRepositoryProvider).resolve;
  },
);

final Provider<SyncApi?> syncApiProvider = Provider<SyncApi?>(
  (Ref ref) => null,
);

final Provider<PullApi?> pullApiProvider = Provider<PullApi?>((Ref ref) {
  final SyncApi? api = ref.watch(syncApiProvider);
  if (api is PullApi) {
    return api as PullApi;
  }
  return null;
});

final Provider<MediaApi?> mediaApiProvider = Provider<MediaApi?>((Ref ref) {
  final SyncApi? api = ref.watch(syncApiProvider);
  if (api is MediaApi) {
    return api as MediaApi;
  }
  return null;
});

final Provider<ReachabilityProbe?> reachabilityProbeProvider =
    Provider<ReachabilityProbe?>((Ref ref) => null);

final Provider<ConnectivitySource> connectivitySourceProvider =
    Provider<ConnectivitySource>((Ref ref) => ConnectivityPlusSource());

final Provider<SyncController?> syncControllerProvider =
    Provider<SyncController?>((Ref ref) {
      final SyncApi? api = ref.watch(syncApiProvider);
      final ReachabilityProbe? probe = ref.watch(reachabilityProbeProvider);
      if (api == null || probe == null) {
        AppLogger('sync').info('sync disabled: no backend configured');
        return null;
      }
      final AppDatabase db = ref.watch(databaseProvider);
      final Clock clock = ref.watch(clockProvider);
      final IdGenerator ids = ref.watch(idGeneratorProvider);
      final Random random = Random();
      final OutboxDrainer drainer = OutboxDrainer(
        store: OutboxStore(db: db, ids: ids),
        api: api,
        clock: clock,
        random: random,
      );
      final PullApi? pullApi = ref.watch(pullApiProvider);
      Future<void> Function()? pull;
      if (pullApi != null) {
        final PullWorker worker = PullWorker(
          db: db,
          api: pullApi,
          applier: RemoteApplier(db: db, ids: ids),
        );
        pull = () async {
          await worker.pull();
        };
      }
      final MediaApi? mediaApi = ref.watch(mediaApiProvider);
      final MediaStore mediaStore = MediaStore(db: db, clock: clock);
      Future<DateTime?> Function()? uploadMedia;
      if (mediaApi != null) {
        final MediaUploader uploader = MediaUploader(
          store: mediaStore,
          api: mediaApi,
          files: ref.watch(mediaFileStoreProvider),
          clock: clock,
          random: random,
        );
        uploadMedia = () async => (await uploader.drain()).nextAttemptAt;
      }
      final SyncCoordinator coordinator = SyncCoordinator(
        drainer: drainer,
        connectivity: ref.watch(connectivitySourceProvider),
        probe: probe,
        scheduler: const SystemScheduler(),
        clock: clock,
        random: random,
        hasPendingWork: () async =>
            await outboxHasPendingWork(db) ||
            (mediaApi != null && await mediaStore.hasUploadableWork()),
        writeSignals: mergeSignals(<Stream<void>>[
          outboxInsertSignals(db),
          mediaInsertSignals(db),
        ]),
        pull: pull,
        uploadMedia: uploadMedia,
      );
      final SyncController controller = CoordinatorSyncController(coordinator);
      ref.onDispose(() => unawaited(controller.dispose()));
      return controller;
    });

final Provider<Future<void> Function(String recordId)> retryRecordSyncProvider =
    Provider<Future<void> Function(String recordId)>((Ref ref) {
      final OutboxRetry retry = OutboxRetry(db: ref.watch(databaseProvider));
      return (String recordId) async {
        await retry.retryEntity(EntityType.fieldRecord, recordId);
        await ref.read(syncControllerProvider)?.requestSync(SyncReason.manual);
      };
    });

final Provider<Future<bool> Function(String mediaId)> retryMediaProvider =
    Provider<Future<bool> Function(String mediaId)>((Ref ref) {
      final MediaRepository repository = ref.watch(mediaRepositoryProvider);
      return (String mediaId) async {
        final bool changed = await repository.retry(mediaId);
        if (changed) {
          await ref
              .read(syncControllerProvider)
              ?.requestSync(SyncReason.manual);
        }
        return changed;
      };
    });

final Provider<Future<bool> Function(String mediaId)> deleteMediaProvider =
    Provider<Future<bool> Function(String mediaId)>((Ref ref) {
      return ref.watch(mediaRepositoryProvider).deleteAsset;
    });
