import 'dart:async';

import 'package:drift/drift.dart';
import 'package:field_app/data/db/app_database.dart';

/// Emits once for each committed insert into the media table.
Stream<void> mediaInsertSignals(AppDatabase db) {
  return db
      .tableUpdates(
        TableUpdateQuery.onTable(
          db.mediaAssets,
          limitUpdateKind: UpdateKind.insert,
        ),
      )
      .map<void>((_) {});
}

/// Combines several signal streams into one broadcast stream.
Stream<void> mergeSignals(List<Stream<void>> sources) {
  final List<StreamSubscription<void>> subscriptions =
      <StreamSubscription<void>>[];
  late final StreamController<void> controller;
  controller = StreamController<void>.broadcast(
    onListen: () {
      for (final Stream<void> source in sources) {
        subscriptions.add(
          source.listen(
            (_) => controller.add(null),
            onError: controller.addError,
          ),
        );
      }
    },
    onCancel: () async {
      for (final StreamSubscription<void> subscription in subscriptions) {
        await subscription.cancel();
      }
      subscriptions.clear();
    },
  );
  return controller.stream;
}
