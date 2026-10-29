import 'package:field_app/core/ids/id_generator.dart';
import 'package:field_app/data/db/app_database.dart';

const String localUserId = 'local-user';
const String _deviceIdKey = 'device_id';

Future<String> loadOrCreateDeviceId(AppDatabase db, IdGenerator ids) async {
  final AppMetaData? row = await (db.select(
    db.appMeta,
  )..where((t) => t.entryKey.equals(_deviceIdKey))).getSingleOrNull();
  if (row != null && row.entryValue.isNotEmpty) return row.entryValue;
  final String id = ids.newId();
  await db
      .into(db.appMeta)
      .insertOnConflictUpdate(
        AppMetaCompanion.insert(entryKey: _deviceIdKey, entryValue: id),
      );
  return id;
}
