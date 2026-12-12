import 'package:drift/drift.dart';

import 'database.dart';

const csvHeader = ['zakaznik', 'projekt', 'ukol', 'zacatek', 'konec', 'poznamka'];

String _two(int n) => n.toString().padLeft(2, '0');

/// ISO 8601 v mistnim case s presnosti na minuty, napr. 2026-11-23T08:00.
String _time(DateTime d) => '${d.year}-${_two(d.month)}-${_two(d.day)}T${_two(d.hour)}:${_two(d.minute)}';

String _cell(String s) => s.contains(RegExp('[",;\r\n]')) ? '"${s.replaceAll('"', '""')}"' : s;

/// Ukoncene useky jako CSV s hlavickou. Bezici usek nema konec, proto se neexportuje.
String entriesToCsv(Iterable<EntryInfo> entries) {
  final rows = [
    csvHeader,
    for (final e in entries)
      if (e.entry.end != null)
        [e.customer.name, e.project.name, e.task.name, _time(e.entry.start), _time(e.entry.end!), e.entry.note ?? ''],
  ];
  return '${rows.map((r) => r.map(_cell).join(',')).join('\r\n')}\r\n';
}

/// CSV podle RFC 4180 (uvozovky, zdvojene uvozovky, novy radek v uvozovkach).
/// Oddelovac je carka, nebo strednik, pokud je ho v prvnim radku vic (cesky Excel).
List<List<String>> parseCsv(String text) {
  if (text.startsWith('\uFEFF')) text = text.substring(1);
  final firstLine = text.split('\n').first;
  final sep = ';'.allMatches(firstLine).length > ','.allMatches(firstLine).length ? ';' : ',';

  final rows = <List<String>>[];
  var row = <String>[];
  final cell = StringBuffer();
  var quoted = false;
  for (var i = 0; i < text.length; i++) {
    final c = text[i];
    if (quoted) {
      if (c != '"') {
        cell.write(c);
      } else if (i + 1 < text.length && text[i + 1] == '"') {
        cell.write('"');
        i++;
      } else {
        quoted = false;
      }
    } else if (c == '"') {
      quoted = true;
    } else if (c == sep) {
      row.add(cell.toString());
      cell.clear();
    } else if (c == '\n' || c == '\r') {
      if (c == '\r' && i + 1 < text.length && text[i + 1] == '\n') i++;
      row.add(cell.toString());
      cell.clear();
      rows.add(row);
      row = [];
    } else {
      cell.write(c);
    }
  }
  if (cell.isNotEmpty || row.isNotEmpty) rows.add(row..add(cell.toString()));
  return [
    for (final r in rows)
      if (r.any((c) => c.trim().isNotEmpty)) r,
  ];
}

enum CsvError { columns, names, dates, order }

/// Chyba na radku [line] (od 1); text sestavi UI podle jazyka.
class CsvImportException implements Exception {
  CsvImportException(this.line, this.error, [this.columns]);

  final int line;
  final CsvError error;

  /// Pocet sloupcu u [CsvError.columns].
  final int? columns;

  @override
  String toString() => 'CsvImportException(line $line: $error)';
}

typedef ImportResult = ({int imported, int skipped});

extension CsvImport on AppDatabase {
  /// Prida useky z CSV. Pri chybe v souboru se neimportuje nic.
  /// Usek, ktery uz v databazi je (stejny ukol, zacatek a konec), se preskoci.
  Future<ImportResult> importCsv(String text) => transaction(() async {
    var imported = 0, skipped = 0;
    for (final (i, row) in parseCsv(text).indexed) {
      final r = [for (final c in row) c.trim()];
      if (i == 0 && r.first.toLowerCase() == csvHeader.first) continue;
      if (r.length < 5) throw CsvImportException(i + 1, CsvError.columns, r.length);
      final [customer, project, task, startText, endText, ...rest] = r;
      if (customer.isEmpty || project.isEmpty || task.isEmpty) {
        throw CsvImportException(i + 1, CsvError.names);
      }
      final start = DateTime.tryParse(startText)?.toLocal();
      final end = DateTime.tryParse(endText)?.toLocal();
      if (start == null || end == null) {
        throw CsvImportException(i + 1, CsvError.dates);
      }
      if (!toMinute(end).isAfter(toMinute(start))) throw CsvImportException(i + 1, CsvError.order);

      final taskId = await _findOrCreateTask(customer, project, task);
      final duplicate = await (select(
        timeEntries,
      )..where((e) => e.taskId.equals(taskId) & e.start.equals(toMinute(start)) & e.end.equals(toMinute(end)))).get();
      if (duplicate.isNotEmpty) {
        skipped++;
        continue;
      }
      await saveEntry(
        taskId: taskId,
        start: start,
        end: end,
        note: rest.isEmpty || rest.first.isEmpty ? null : rest.first,
      );
      imported++;
    }
    return (imported: imported, skipped: skipped);
  });

  Future<int> _findOrCreateTask(String customer, String project, String task) async {
    final c = await (select(customers)..where((x) => x.name.equals(customer))).get();
    final customerId = c.isNotEmpty
        ? c.first.id
        : await into(customers).insert(CustomersCompanion.insert(name: customer));
    final p = await (select(projects)..where((x) => x.customerId.equals(customerId) & x.name.equals(project))).get();
    final projectId = p.isNotEmpty
        ? p.first.id
        : await into(projects).insert(ProjectsCompanion.insert(customerId: customerId, name: project));
    final t = await (select(tasks)..where((x) => x.projectId.equals(projectId) & x.name.equals(task))).get();
    return t.isNotEmpty
        ? t.first.id
        : await into(tasks).insert(TasksCompanion.insert(projectId: projectId, name: task));
  }
}
