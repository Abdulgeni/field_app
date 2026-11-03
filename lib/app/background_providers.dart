import 'package:drift/drift.dart';
import 'package:field_app/app/providers.dart';
import 'package:field_app/sync/background_scheduler.dart';
import 'package:field_app/sync/background_tasks.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final Provider<BackgroundScheduler> backgroundSchedulerProvider =
    Provider<BackgroundScheduler>((Ref ref) {
      return BackgroundScheduler(
        client: const WorkmanagerClient(),
        dispatcher: backgroundCallbackDispatcher,
      );
    });

/// Tells every live query to re-read the database. The background sync
/// runs in ANOTHER isolate with its own connection; Drift streams only
/// learn about writes from their own connection, so this is needed after
/// the app returns to the foreground.
final Provider<void Function()> notifyExternalChangesProvider =
    Provider<void Function()>((Ref ref) {
      final db = ref.watch(databaseProvider);
      return () {
        db.notifyUpdates(<TableUpdate>{
          for (final table in db.allTables) TableUpdate(table.actualTableName),
        });
      };
    });
