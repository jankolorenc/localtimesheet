import 'dart:convert';
import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:material_ui/material_ui.dart';

import '../data/backup.dart';
import '../data/csv.dart';
import '../data/database.dart';
import 'common.dart';
import 'filter.dart';
import 'language.dart';

/// Menu v horni liste: CSV export a import, zaloha a obnova cele databaze, jazyk, mazani starych useku.
class DataMenu extends StatelessWidget {
  const DataMenu({super.key});

  @override
  Widget build(BuildContext context) => PopupMenuButton<void Function(BuildContext)>(
    tooltip: context.l.more,
    onSelected: (f) => f(context),
    itemBuilder: (c) => [
      PopupMenuItem(
        value: _exportCsv,
        child: ListTile(leading: const Icon(Icons.upload_file), title: Text(c.l.exportCsv)),
      ),
      PopupMenuItem(
        value: _importCsv,
        child: ListTile(leading: const Icon(Icons.file_open), title: Text(c.l.importCsv)),
      ),
      const PopupMenuDivider(),
      PopupMenuItem(
        value: _backup,
        child: ListTile(leading: const Icon(Icons.save), title: Text(c.l.backup)),
      ),
      PopupMenuItem(
        value: _restore,
        child: ListTile(leading: const Icon(Icons.settings_backup_restore), title: Text(c.l.restore)),
      ),
      const PopupMenuDivider(),
      PopupMenuItem(
        value: _language,
        child: ListTile(leading: const Icon(Icons.language), title: Text(c.l.language)),
      ),
      PopupMenuItem(
        value: _retention,
        child: ListTile(leading: const Icon(Icons.auto_delete), title: Text(c.l.retention)),
      ),
    ],
  );
}

void _message(BuildContext context, String text) =>
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));

Future<void> _error(BuildContext context, String title, String text) => showDialog<void>(
  context: context,
  builder: (c) => AlertDialog(
    title: Text(title),
    content: Text(text),
    actions: [TextButton(onPressed: () => Navigator.pop(c), child: Text(c.l.ok))],
  ),
);

String _fileName(String extension) {
  final now = DateTime.now();
  String two(int n) => n.toString().padLeft(2, '0');
  return 'local-timesheet-${now.year}-${two(now.month)}-${two(now.day)}.$extension';
}

Future<void> _exportCsv(BuildContext context) async {
  final entries = (await db.watchEntries().first).reversed; // od nejstarsiho
  final saved = await FilePicker.saveFile(
    fileName: _fileName('csv'),
    // BOM, aby Excel poznal UTF-8 a spravne zobrazil diakritiku
    bytes: utf8.encode('\uFEFF${entriesToCsv(entries)}'),
    mimeType: 'text/csv',
  );
  if (saved != null && context.mounted) _message(context, context.l.exportSaved);
}

Future<void> _importCsv(BuildContext context) async {
  final l = context.l;
  final file = await FilePicker.pickFile();
  if (file == null) return;
  String error;
  try {
    final r = await db.importCsv(utf8.decode(await file.readAsBytes()));
    if (context.mounted) {
      _message(
        context,
        r.skipped > 0 ? context.l.importedSkipped(r.imported, r.skipped) : context.l.imported(r.imported),
      );
    }
    return;
  } on CsvImportException catch (e) {
    error = l.csvLine(e.line, switch (e.error) {
      CsvError.columns => l.csvColumns(e.columns!),
      CsvError.names => l.csvNames,
      CsvError.dates => l.csvDates,
      CsvError.order => l.csvOrder,
    });
  } on FormatException {
    error = l.notUtf8;
  }
  if (context.mounted) await _error(context, l.importFailed, '$error\n\n${l.nothingImported}');
}

Future<void> _backup(BuildContext context) async {
  final tmp = File('${Directory.systemTemp.path}/backup.sqlite');
  try {
    await db.backupTo(tmp.path);
    final saved = await FilePicker.saveFile(
      fileName: _fileName('sqlite'),
      bytes: await tmp.readAsBytes(),
      mimeType: 'application/vnd.sqlite3',
    );
    if (saved != null && context.mounted) _message(context, context.l.backupSaved);
  } finally {
    if (tmp.existsSync()) tmp.deleteSync();
  }
}

Future<void> _restore(BuildContext context) async {
  final file = await FilePicker.pickFile();
  if (file == null || !context.mounted) return;
  if (!await confirm(context, context.l.restoreConfirm)) {
    return;
  }
  final tmp = File('${Directory.systemTemp.path}/restore.sqlite');
  try {
    await tmp.writeAsBytes(await file.readAsBytes());
    await db.restoreFrom(tmp.path);
    await reloadFilter();
    if (context.mounted) _message(context, context.l.restored);
  } on BackupException catch (e) {
    if (!context.mounted) return;
    final l = context.l;
    final message = switch (e.error) {
      BackupError.notBackup => l.backupNotBackup,
      BackupError.newer => l.backupNewer,
      BackupError.corrupt => l.backupCorrupt,
    };
    await _error(context, l.restoreFailed, '$message\n\n${l.dataUnchanged}');
  } finally {
    if (tmp.existsSync()) tmp.deleteSync();
  }
}

Future<void> _language(BuildContext context) => showDialog<void>(
  context: context,
  builder: (c) => SimpleDialog(
    title: Text(c.l.language),
    children: [
      for (final (locale, label) in [
        (languageChoices[0], c.l.languageSystem),
        // nazvy jazyku vzdy v danem jazyce, aby je uzivatel poznal
        (languageChoices[1], 'Čeština'),
        (languageChoices[2], 'English'),
      ])
        SimpleDialogOption(
          onPressed: () {
            appLocale.value = locale;
            Navigator.pop(c);
          },
          child: Row(
            children: [
              Icon(locale == appLocale.value ? Icons.radio_button_checked : Icons.radio_button_unchecked),
              const SizedBox(width: 16),
              Text(label),
            ],
          ),
        ),
    ],
  ),
);

Future<void> _retention(BuildContext context) async {
  final current = await db.retentionYears();
  if (!context.mounted) return;
  await showDialog<void>(
    context: context,
    builder: (c) => SimpleDialog(
      title: Text(c.l.retention),
      children: [
        Padding(padding: const EdgeInsets.fromLTRB(24, 0, 24, 8), child: Text(c.l.retentionInfo)),
        for (final years in const [0, 1, 2, 3, 5, 10])
          SimpleDialogOption(
            onPressed: () {
              db.setSetting('retentionYears', years);
              Navigator.pop(c);
            },
            child: Row(
              children: [
                Icon(years == current ? Icons.radio_button_checked : Icons.radio_button_unchecked),
                const SizedBox(width: 16),
                Text(years == 0 ? c.l.retentionNever : c.l.retentionYears(years)),
              ],
            ),
          ),
      ],
    ),
  );
}
