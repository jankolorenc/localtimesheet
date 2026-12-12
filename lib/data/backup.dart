import 'dart:io';

import 'database.dart';

enum BackupError { notBackup, newer, corrupt }

/// Text chyby sestavi UI podle jazyka.
class BackupException implements Exception {
  BackupException(this.error);

  final BackupError error;

  @override
  String toString() => 'BackupException($error)';
}

/// Tabulky v poradi, ve kterem se smi vkladat (nadrazene pred podrizenymi).
const _dataTables = ['customers', 'projects', 'tasks', 'time_entries'];

extension Backup on AppDatabase {
  /// Konzistentni kopie cele databaze do souboru, i kdyz se do ni prave zapisuje.
  Future<void> backupTo(String path) async {
    final file = File(path);
    if (file.existsSync()) file.deleteSync(); // VACUUM INTO do existujiciho souboru selze
    await customStatement('VACUUM INTO ?', [path]);
  }

  /// Nahradi vsechna data daty ze zalohy. Pri chybe se nezmeni nic.
  Future<void> restoreFrom(String path) async {
    final header = await File(path).openRead(0, 16).expand((b) => b).toList();
    if (String.fromCharCodes(header) != 'SQLite format 3\x00') {
      throw BackupException(BackupError.notBackup);
    }
    // ATTACH nejde uvnitr transakce
    await customStatement('ATTACH DATABASE ? AS backup', [path]);
    try {
      final version = (await customSelect('PRAGMA backup.user_version').getSingle()).read<int>('user_version');
      if (version > schemaVersion) {
        throw BackupException(BackupError.newer);
      }
      final check = (await customSelect('PRAGMA backup.quick_check').getSingle()).read<String>('quick_check');
      if (check != 'ok') throw BackupException(BackupError.corrupt);
      final tables = {
        for (final r in await customSelect("SELECT name FROM backup.sqlite_master WHERE type = 'table'").get())
          r.read<String>('name'),
      };
      if (!_dataTables.every(tables.contains)) {
        throw BackupException(BackupError.notBackup);
      }

      await transaction(() async {
        await customStatement('DELETE FROM customers'); // kaskadove smaze projekty, ukoly i useky
        await customStatement('DELETE FROM settings');
        // shortcut: SELECT * predpoklada stejne sloupce; verze 1 a 2 se lisi jen tabulkou settings.
        // Az migrace zmeni sloupce existujici tabulky, je potreba vypsat sloupce explicitne.
        for (final t in [..._dataTables, if (tables.contains('settings')) 'settings']) {
          await customStatement('INSERT INTO main.$t SELECT * FROM backup.$t');
        }
      });
    } finally {
      await customStatement('DETACH DATABASE backup');
    }
    // data se zmenila mimo drift API; obrazovky a notifikace se maji prekreslit
    markTablesUpdated(allTables);
  }
}
