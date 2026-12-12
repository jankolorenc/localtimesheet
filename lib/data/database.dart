import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';

part 'database.g.dart';

class Customers extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get name => text()();
}

class Projects extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get customerId => integer().references(Customers, #id, onDelete: KeyAction.cascade)();
  TextColumn get name => text()();
}

class Tasks extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get projectId => integer().references(Projects, #id, onDelete: KeyAction.cascade)();
  TextColumn get name => text()();
}

class TimeEntries extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get taskId => integer().references(Tasks, #id, onDelete: KeyAction.cascade)();
  DateTimeColumn get start => dateTime()();
  // null = prave se nahrava
  DateTimeColumn get end => dateTime().nullable()();
  TextColumn get note => text().nullable()();
}

/// Nastaveni aplikace jako klic -> cislo (napr. filtr).
class Settings extends Table {
  TextColumn get key => text()();
  IntColumn get value => integer().nullable()();

  @override
  Set<Column> get primaryKey => {key};
}

@DriftDatabase(tables: [Customers, Projects, Tasks, TimeEntries, Settings])
class AppDatabase extends _$AppDatabase {
  AppDatabase([QueryExecutor? executor])
    : super(
        executor ??
            driftDatabase(
              name: 'local_timesheet',
              // tlacitko Stop v notifikaci bezi v jinem izolatu; sdileni zajisti, ze UI o zmene vi
              native: const DriftNativeOptions(shareAcrossIsolates: true),
            ),
      );

  @override
  int get schemaVersion => 2;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onUpgrade: (m, from, to) async {
      if (from < 2) await m.createTable(settings);
    },
    // SQLite ma cizi klice defaultne vypnute, bez toho nefunguje kaskadove mazani
    beforeOpen: (_) => customStatement('PRAGMA foreign_keys = ON'),
  );
}

final db = AppDatabase();

typedef EntryInfo = ({TimeEntry entry, Task task, Project project, Customer customer});
typedef TreeRow = ({Customer customer, Project? project, Task? task});
typedef ReportRow = ({
  int customerId,
  int projectId,
  int taskId,
  String customer,
  String project,
  String task,
  Duration duration,
});

DateTime toMinute(DateTime d) => DateTime(d.year, d.month, d.day, d.hour, d.minute);

/// Rozdeli usek na casti, ktere nepresahuji pulnoc.
List<(DateTime, DateTime)> splitAtMidnight(DateTime start, DateTime end) {
  final out = <(DateTime, DateTime)>[];
  var s = start;
  while (true) {
    final midnight = DateTime(s.year, s.month, s.day + 1);
    if (!end.isAfter(midnight)) return out..add((s, end));
    out.add((s, midnight));
    s = midnight;
  }
}

extension Queries on AppDatabase {
  Stream<List<TreeRow>> watchTree() {
    final q = select(customers).join([
      leftOuterJoin(projects, projects.customerId.equalsExp(customers.id)),
      leftOuterJoin(tasks, tasks.projectId.equalsExp(projects.id)),
    ])..orderBy([OrderingTerm.asc(customers.name), OrderingTerm.asc(projects.name), OrderingTerm.asc(tasks.name)]);
    return q.watch().map(
      (rows) => [
        for (final r in rows)
          (customer: r.readTable(customers), project: r.readTableOrNull(projects), task: r.readTableOrNull(tasks)),
      ],
    );
  }

  /// Vsechny useky, nejnovejsi prvni.
  Stream<List<EntryInfo>> watchEntries() {
    final q = select(timeEntries).join([
      innerJoin(tasks, tasks.id.equalsExp(timeEntries.taskId)),
      innerJoin(projects, projects.id.equalsExp(tasks.projectId)),
      innerJoin(customers, customers.id.equalsExp(projects.customerId)),
    ])..orderBy([OrderingTerm.desc(timeEntries.start)]);
    return q.watch().map(
      (rows) => [
        for (final r in rows)
          (
            entry: r.readTable(timeEntries),
            task: r.readTable(tasks),
            project: r.readTable(projects),
            customer: r.readTable(customers),
          ),
      ],
    );
  }

  Future<int?> getSetting(String key) async =>
      (await (select(settings)..where((s) => s.key.equals(key))).getSingleOrNull())?.value;

  Future<void> setSetting(String key, int? value) =>
      into(settings).insertOnConflictUpdate(SettingsCompanion.insert(key: key, value: Value(value)));

  /// Seznam cisel ulozeny jako radky `name.<cislo>`.
  Future<List<int>> getSettingList(String name) async => [
    for (final s in await (select(settings)..where((s) => s.key.like('$name.%'))).get())
      if (s.value != null) s.value!,
  ];

  /// Nahradi seznam cisel; maze i starsi klic `name` bez tecky.
  Future<void> setSettingList(String name, Iterable<int> values) => transaction(() async {
    await (delete(settings)..where((s) => s.key.like('$name%'))).go();
    for (final v in values) {
      await setSetting('$name.$v', v);
    }
  });

  /// Volat jednou za minutu: pokud nejaky usek bezi, znovu spusti sledovane dotazy na useky,
  /// takze se jeho trvani prubezne meni na vsech obrazovkach.
  Future<void> tickRunningEntry() async {
    if (await runningEntry() != null) markTablesUpdated([timeEntries]);
  }

  Future<TimeEntry?> runningEntry() => (select(timeEntries)..where((e) => e.end.isNull())).getSingleOrNull();

  /// Ulozi usek (novy nebo existujici podle [id]) a rozdeli ho pres pulnoc.
  Future<void> saveEntry({int? id, required int taskId, required DateTime start, DateTime? end, String? note}) =>
      transaction(() async {
        start = toMinute(start);
        end = end == null ? null : toMinute(end!);
        final List<(DateTime, DateTime?)> parts = end == null ? [(start, null)] : splitAtMidnight(start, end!);
        for (final (i, (s, e)) in parts.indexed) {
          final c = TimeEntriesCompanion(taskId: Value(taskId), start: Value(s), end: Value(e), note: Value(note));
          if (i == 0 && id != null) {
            await (update(timeEntries)..where((t) => t.id.equals(id))).write(c);
          } else {
            await into(timeEntries).insert(c);
          }
        }
      });

  Future<void> stopRecording() async {
    final r = await runningEntry();
    if (r == null) return;
    // Omylem spusteny usek (zastaven do 2 minut) se neuklada.
    if (DateTime.now().difference(r.start) < const Duration(minutes: 2)) {
      await timeEntries.deleteOne(r);
      return;
    }
    await saveEntry(id: r.id, taskId: r.taskId, start: r.start, end: DateTime.now(), note: r.note);
  }

  /// Klik na ukol: zastavi bezici usek a pokud slo o jiny ukol, spusti novy.
  Future<void> toggleRecording(int taskId) => transaction(() async {
    final r = await runningEntry();
    await stopRecording();
    if (r?.taskId != taskId) {
      await into(timeEntries).insert(TimeEntriesCompanion.insert(taskId: taskId, start: toMinute(DateTime.now())));
    }
  });

  /// Pri otevreni aplikace: bezici usek z minulych dnu ukonci o pulnoci a pokracuje dnes.
  Future<void> splitRunningAtMidnight() => transaction(() async {
    final r = await runningEntry();
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    if (r == null || !r.start.isBefore(today)) return;
    await saveEntry(id: r.id, taskId: r.taskId, start: r.start, end: today, note: r.note);
    await into(timeEntries).insert(TimeEntriesCompanion.insert(taskId: r.taskId, start: today, note: Value(r.note)));
  });

  /// Kolik let se uchovavaji useky (nastaveni `retentionYears`); 0 = nemazat.
  Future<int> retentionYears() async => await getSetting('retentionYears') ?? 5;

  /// Pri otevreni aplikace smaze useky, ktere skoncily pred vice nez [retentionYears] lety
  /// (bezici usek nema konec, zustane).
  Future<void> deleteOldEntries([DateTime? now]) async {
    final years = await retentionYears();
    if (years <= 0) return;
    final n = now ?? DateTime.now();
    final cutoff = DateTime(n.year - years, n.month, n.day);
    await (delete(timeEntries)..where((e) => e.end.isSmallerThanValue(cutoff))).go();
  }

  Future<bool> hasOverlap(DateTime start, DateTime end, {int? excludeId}) async {
    final q = select(timeEntries)
      ..where(
        (e) =>
            e.start.isSmallerThanValue(end) &
            (e.end.isNull() | e.end.isBiggerThanValue(start)) &
            (excludeId == null ? const Constant(true) : e.id.equals(excludeId).not()),
      );
    return (await q.get()).isNotEmpty;
  }

  /// Cas na ukolech v intervalu [from, to), useky orezane na interval.
  // bezici usek se pocita do aktualniho casu; ten SQLite urci pri kazdem spusteni dotazu (viz tickRunningEntry)
  static const _now = "CAST(strftime('%s', 'now') AS INTEGER)";

  Stream<List<ReportRow>> watchReport(DateTime from, DateTime to) {
    int secs(DateTime d) => d.millisecondsSinceEpoch ~/ 1000;
    return customSelect(
      'SELECT c.id AS customer_id, p.id AS project_id, t.id AS task_id, '
      'c.name AS customer, p.name AS project, t.name AS task, '
      'SUM(MIN(COALESCE(e."end", $_now), ?2) - MAX(e.start, ?1)) AS secs '
      'FROM time_entries e '
      'JOIN tasks t ON t.id = e.task_id '
      'JOIN projects p ON p.id = t.project_id '
      'JOIN customers c ON c.id = p.customer_id '
      'WHERE e.start < ?2 AND COALESCE(e."end", $_now) > ?1 '
      'GROUP BY t.id ORDER BY c.name, p.name, t.name',
      variables: [Variable.withInt(secs(from)), Variable.withInt(secs(to))],
      readsFrom: {timeEntries, tasks, projects, customers},
    ).watch().map(
      (rows) => [
        for (final r in rows)
          (
            customerId: r.read<int>('customer_id'),
            projectId: r.read<int>('project_id'),
            taskId: r.read<int>('task_id'),
            customer: r.read<String>('customer'),
            project: r.read<String>('project'),
            task: r.read<String>('task'),
            duration: Duration(seconds: r.read<int>('secs')),
          ),
      ],
    );
  }
}
