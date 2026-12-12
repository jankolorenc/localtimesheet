import 'package:drift/drift.dart' hide isNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:local_timesheet/data/database.dart';

void main() {
  late AppDatabase db;
  late int task;

  setUp(() async {
    db = AppDatabase(NativeDatabase.memory());
    final c = await db.into(db.customers).insert(CustomersCompanion.insert(name: 'Z'));
    final p = await db.into(db.projects).insert(ProjectsCompanion.insert(customerId: c, name: 'P'));
    task = await db.into(db.tasks).insert(TasksCompanion.insert(projectId: p, name: 'U'));
  });
  tearDown(() => db.close());

  test('smazani zakaznika kaskadove smaze projekty, ukoly a useky', () async {
    await db.into(db.timeEntries).insert(TimeEntriesCompanion.insert(taskId: task, start: DateTime(2026)));
    await db.delete(db.customers).go();
    expect(await db.select(db.projects).get(), isEmpty);
    expect(await db.select(db.tasks).get(), isEmpty);
    expect(await db.select(db.timeEntries).get(), isEmpty);
  });

  test('splitAtMidnight', () {
    expect(splitAtMidnight(DateTime(2026, 1, 1, 8), DateTime(2026, 1, 1, 9)), [
      (DateTime(2026, 1, 1, 8), DateTime(2026, 1, 1, 9)),
    ]);
    expect(splitAtMidnight(DateTime(2026, 1, 1, 22), DateTime(2026, 1, 3, 1)), [
      (DateTime(2026, 1, 1, 22), DateTime(2026, 1, 2)),
      (DateTime(2026, 1, 2), DateTime(2026, 1, 3)),
      (DateTime(2026, 1, 3), DateTime(2026, 1, 3, 1)),
    ]);
  });

  test('saveEntry rozdeli usek pres pulnoc a orizne sekundy', () async {
    await db.saveEntry(taskId: task, start: DateTime(2026, 1, 1, 23, 0, 30), end: DateTime(2026, 1, 2, 1));
    final rows = await (db.select(db.timeEntries)..orderBy([(e) => OrderingTerm.asc(e.start)])).get();
    expect(rows.map((e) => (e.start, e.end)), [
      (DateTime(2026, 1, 1, 23), DateTime(2026, 1, 2)),
      (DateTime(2026, 1, 2), DateTime(2026, 1, 2, 1)),
    ]);
  });

  test('toggleRecording spusti, prepne a zastavi', () async {
    final p = (await db.select(db.projects).get()).single.id;
    final other = await db.into(db.tasks).insert(TasksCompanion.insert(projectId: p, name: 'V'));

    await db.toggleRecording(task);
    expect((await db.runningEntry())!.taskId, task);
    await db.toggleRecording(other);
    expect((await db.runningEntry())!.taskId, other);
    await db.toggleRecording(other);
    expect(await db.runningEntry(), isNull);
    expect(await db.select(db.timeEntries).get(), isEmpty); // oba useky kratsi nez 2 minuty
  });

  test('stopRecording smaze usek kratsi nez 2 minuty, delsi ponecha', () async {
    final now = toMinute(DateTime.now());
    await db.into(db.timeEntries).insert(TimeEntriesCompanion.insert(taskId: task, start: now));
    await db.stopRecording();
    expect(await db.select(db.timeEntries).get(), isEmpty);

    final start = now.subtract(const Duration(minutes: 3));
    await db.into(db.timeEntries).insert(TimeEntriesCompanion.insert(taskId: task, start: start));
    await db.stopRecording();
    expect((await db.select(db.timeEntries).get()).single.start, start);
  });

  test('report zapocita jen cast useku uvnitr intervalu', () async {
    await db.saveEntry(taskId: task, start: DateTime(2026, 1, 1, 8), end: DateTime(2026, 1, 1, 12));
    final rows = await db.watchReport(DateTime(2026, 1, 1, 10), DateTime(2026, 1, 1, 11)).first;
    expect(rows.single.duration, const Duration(hours: 1));
  });

  test('hasOverlap', () async {
    await db.saveEntry(taskId: task, start: DateTime(2026, 1, 1, 8), end: DateTime(2026, 1, 1, 10));
    expect(await db.hasOverlap(DateTime(2026, 1, 1, 9), DateTime(2026, 1, 1, 11)), isTrue);
    expect(await db.hasOverlap(DateTime(2026, 1, 1, 10), DateTime(2026, 1, 1, 11)), isFalse);
  });

  test('nastaveni se ulozi, prepise i vynuluje', () async {
    expect(await db.getSetting('x'), isNull);
    await db.setSetting('x', 1);
    await db.setSetting('x', 2);
    expect(await db.getSetting('x'), 2);
    await db.setSetting('x', null);
    expect(await db.getSetting('x'), isNull);
  });

  test('seznam v nastaveni nahradi predchozi hodnoty i stary jednoduchy klic', () async {
    await db.setSetting('filter.customer', 5);
    await db.setSettingList('filter.customer', [1, 2]);
    expect((await db.getSettingList('filter.customer'))..sort(), [1, 2]);
    expect(await db.getSetting('filter.customer'), isNull);
    await db.setSettingList('filter.customer', []);
    expect(await db.getSettingList('filter.customer'), isEmpty);
  });

  test('report pocita bezici usek do ted a tick znovu spusti sledovane dotazy', () async {
    final start = toMinute(DateTime.now()).subtract(const Duration(hours: 1));
    await db.into(db.timeEntries).insert(TimeEntriesCompanion.insert(taskId: task, start: start));
    final rows = await db
        .watchReport(start.subtract(const Duration(days: 1)), start.add(const Duration(days: 1)))
        .first;
    expect(rows.single.duration.inMinutes, inInclusiveRange(60, 61));

    var emissions = 0;
    final sub = db.watchEntries().listen((_) => emissions++);
    await pumpEventQueue();
    await db.tickRunningEntry();
    await pumpEventQueue();
    expect(emissions, 2);
    await sub.cancel();
  });

  test('tick bez beziciho useku nic nespousti', () async {
    var emissions = 0;
    final sub = db.watchEntries().listen((_) => emissions++);
    await pumpEventQueue();
    await db.tickRunningEntry();
    await pumpEventQueue();
    expect(emissions, 1);
    await sub.cancel();
  });

  test('deleteOldEntries smaze jen useky starsi 5 let', () async {
    Future<void> add(DateTime start, DateTime? end) =>
        db.into(db.timeEntries).insert(TimeEntriesCompanion.insert(taskId: task, start: start, end: Value(end)));
    await add(DateTime(2021, 1, 1, 8), DateTime(2021, 1, 1, 9));
    await add(DateTime(2021, 6, 1, 8), DateTime(2021, 6, 1, 9));
    await add(DateTime(2020, 1, 1, 8), null);
    await db.deleteOldEntries(DateTime(2026, 3, 1));
    final rows = await db.select(db.timeEntries).get();
    expect(rows.map((e) => e.start), [DateTime(2021, 6, 1, 8), DateTime(2020, 1, 1, 8)]);

    await db.setSetting('retentionYears', 0);
    await db.deleteOldEntries(DateTime(2099));
    expect(await db.select(db.timeEntries).get(), hasLength(2));
    await db.setSetting('retentionYears', 1);
    await db.deleteOldEntries(DateTime(2026, 3, 1));
    expect(await db.select(db.timeEntries).get(), hasLength(1));
  });
}
