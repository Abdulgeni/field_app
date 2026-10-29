import 'package:drift/drift.dart';
import 'package:field_app/core/clock/clock.dart';
import 'package:field_app/core/ids/id_generator.dart';
import 'package:field_app/data/db/app_database.dart';
import 'package:field_app/data/repositories/form_repository.dart';
import 'package:field_app/data/repositories/record_repository.dart';
import 'package:field_app/data/repositories/write_domain_and_enqueue.dart';

import 'fakes.dart';

final class TestEnv {
  TestEnv._({
    required this.db,
    required this.clock,
    required this.writer,
    required this.forms,
    required this.records,
  });

  factory TestEnv.create({IdGenerator? ids}) {
    final AppDatabase db = AppDatabase.inMemory();
    final ManualClock clock = ManualClock(DateTime.utc(2026, 10, 28, 8));
    final IdGenerator generator = ids ?? SequentialIdGenerator();
    final OutboxWriter writer = OutboxWriter(
      db: db,
      clock: clock,
      ids: generator,
      provenance: () => const Provenance(
        deviceId: 'dev-1',
        userId: 'user-1',
        appVersion: '1.0.0',
      ),
    );
    return TestEnv._(
      db: db,
      clock: clock,
      writer: writer,
      forms: FormRepository(
        db: db,
        writer: writer,
        clock: clock,
        ids: generator,
      ),
      records: RecordRepository(
        db: db,
        writer: writer,
        clock: clock,
        ids: generator,
      ),
    );
  }

  final AppDatabase db;
  final ManualClock clock;
  final OutboxWriter writer;
  final FormRepository forms;
  final RecordRepository records;

  Future<List<OutboxOp>> outbox() {
    return (db.select(db.outboxOps)
          ..orderBy([(t) => OrderingTerm.asc(t.seq)]))
        .get();
  }

  Future<void> dispose() => db.close();
}
