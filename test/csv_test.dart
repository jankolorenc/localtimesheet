import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:local_timesheet/data/csv.dart';
import 'package:local_timesheet/data/database.dart';

void main() {
  late AppDatabase db;

  // test export/importu zamerne pouziva dve databaze v pameti
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  setUp(() => db = AppDatabase(NativeDatabase.memory()));
  tearDown(() => db.close());

  test('parseCsv: uvozovky, zdvojene uvozovky, novy radek, BOM a strednik', () {
    expect(parseCsv('\uFEFFa,"b,c","d ""x""",\r\n"radek\nnovy",2\r\n\r\n'), [
      ['a', 'b,c', 'd "x"', ''],
      ['radek\nnovy', '2'],
    ]);
    expect(parseCsv('a;b,c;d\n'), [
      ['a', 'b,c', 'd'],
    ]);
  });

  test('export a import zpet do prazdne databaze', () async {
    await db.importCsv('"Z, s.r.o.",P,U,2026-01-01T08:00,2026-01-01T09:30,"poznamka ""a"""\n');
    await db.toggleRecording((await db.select(db.tasks).get()).single.id); // bezici usek se neexportuje
    final csv = entriesToCsv(await db.watchEntries().first);

    expect(
      csv,
      'zakaznik,projekt,ukol,zacatek,konec,poznamka\r\n'
      '"Z, s.r.o.",P,U,2026-01-01T08:00,2026-01-01T09:30,"poznamka ""a"""\r\n',
    );

    final other = AppDatabase(NativeDatabase.memory());
    addTearDown(other.close);
    expect(await other.importCsv(csv), (imported: 1, skipped: 0));
    final e = (await other.watchEntries().first).single;
    expect((e.customer.name, e.project.name, e.task.name), ('Z, s.r.o.', 'P', 'U'));
    expect(
      (e.entry.start, e.entry.end, e.entry.note),
      (DateTime(2026, 1, 1, 8), DateTime(2026, 1, 1, 9, 30), 'poznamka "a"'),
    );
  });

  test('import paruje polozky podle nazvu a preskoci duplicity', () async {
    const csv =
        'zakaznik;projekt;ukol;zacatek;konec;poznamka\n'
        'Z;P;U1;2026-01-01T08:00;2026-01-01T09:00;\n'
        'Z;P;U2;2026-01-01T10:00;2026-01-01T11:00;\n';
    expect(await db.importCsv(csv), (imported: 2, skipped: 0));
    expect(await db.importCsv(csv), (imported: 0, skipped: 2));
    expect(await db.select(db.customers).get(), hasLength(1));
    expect(await db.select(db.projects).get(), hasLength(1));
    expect(await db.select(db.tasks).get(), hasLength(2));
  });

  test('chyba v souboru: nic se neimportuje a hlaska ma cislo radku', () async {
    const csv =
        'Z,P,U,2026-01-01T08:00,2026-01-01T09:00\n'
        'Z,P,U,vcera,2026-01-01T09:00\n';
    await expectLater(
      db.importCsv(csv),
      throwsA(isA<CsvImportException>().having((e) => (e.line, e.error), 'chyba', (2, CsvError.dates))),
    );
    expect(await db.select(db.timeEntries).get(), isEmpty);
    expect(await db.select(db.customers).get(), isEmpty);
  });
}
