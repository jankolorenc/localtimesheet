import 'dart:io';

import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:local_timesheet/data/backup.dart';
import 'package:local_timesheet/data/csv.dart';
import 'package:local_timesheet/data/database.dart';

void main() {
  // test zalohy zamerne pouziva dve databaze v pameti
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  late Directory dir;
  setUp(() => dir = Directory.systemTemp.createTempSync('backup_test'));
  tearDown(() => dir.deleteSync(recursive: true));

  test('zaloha a obnova prenese vsechna data a nahradi puvodni', () async {
    final source = AppDatabase(NativeDatabase.memory());
    addTearDown(source.close);
    await source.importCsv('Z,P,U,2026-01-01T08:00,2026-01-01T09:00,poznamka\n');
    await source.into(source.customers).insert(CustomersCompanion.insert(name: 'Bez useku'));
    await source.toggleRecording((await source.select(source.tasks).get()).single.id);
    await source.setSettingList('filter.customer', [1]);
    final path = '${dir.path}/zaloha.sqlite';
    await source.backupTo(path);
    await source.backupTo(path); // prepsani existujici zalohy

    final target = AppDatabase(NativeDatabase.memory());
    addTearDown(target.close);
    await target.importCsv('Jiny,P,U,2026-02-01T08:00,2026-02-01T09:00,\n');
    await target.restoreFrom(path);

    expect((await target.select(target.customers).get()).map((c) => c.name), ['Z', 'Bez useku']);
    expect(await target.select(target.timeEntries).get(), hasLength(2));
    expect(await target.runningEntry(), isNotNull);
    expect(await target.getSettingList('filter.customer'), [1]);
  });

  test('neplatny soubor se odmitne a data zustanou', () async {
    final db = AppDatabase(NativeDatabase.memory());
    addTearDown(db.close);
    await db.importCsv('Z,P,U,2026-01-01T08:00,2026-01-01T09:00,\n');
    final path = '${dir.path}/neni-databaze.sqlite';
    File(path).writeAsStringSync('zakaznik,projekt\n');

    await expectLater(
      db.restoreFrom(path),
      throwsA(isA<BackupException>().having((e) => e.error, 'error', BackupError.notBackup)),
    );
    expect(await db.select(db.timeEntries).get(), hasLength(1));
  });

  test('cizi SQLite databaze se odmitne', () async {
    final db = AppDatabase(NativeDatabase.memory());
    addTearDown(db.close);
    // cizi databazi vytvori pripojeni k novemu souboru
    await db.customStatement('ATTACH DATABASE ? AS cizi', ['${dir.path}/cizi.sqlite']);
    await db.customStatement('CREATE TABLE cizi.neco (id INTEGER)');
    await db.customStatement('DETACH DATABASE cizi');

    await expectLater(
      db.restoreFrom('${dir.path}/cizi.sqlite'),
      throwsA(isA<BackupException>().having((e) => e.error, 'error', BackupError.notBackup)),
    );
  });
}
