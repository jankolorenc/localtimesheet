// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get cancel => 'Cancel';

  @override
  String get save => 'Save';

  @override
  String get ok => 'OK';

  @override
  String get edit => 'Edit';

  @override
  String get delete => 'Delete';

  @override
  String deleteConfirm(String name) {
    return 'Delete \"$name\" including all its items?';
  }

  @override
  String get selectParent => 'Select a parent item';

  @override
  String get name => 'Name';

  @override
  String get enterName => 'Enter a name';

  @override
  String get customer => 'Customer';

  @override
  String get project => 'Project';

  @override
  String get task => 'Task';

  @override
  String get timeEntry => 'Time entry';

  @override
  String get newTimeEntry => 'New time entry';

  @override
  String get addCustomerFirst => 'Add a customer first';

  @override
  String get addProjectFirst => 'Add a project first';

  @override
  String get addTaskFirst => 'Add a task first';

  @override
  String get selectTask => 'Select a task';

  @override
  String get enterEnd => 'Enter the end';

  @override
  String get endAfterStart => 'The end must be after the start';

  @override
  String get overlapConfirm => 'This entry overlaps another one. Save anyway?';

  @override
  String get start => 'Start';

  @override
  String get end => 'End';

  @override
  String get running => 'running';

  @override
  String get note => 'Note';

  @override
  String duration(String duration) {
    return 'Duration: $duration';
  }

  @override
  String get stop => 'Stop';

  @override
  String get add => 'Add';

  @override
  String get emptyTree => 'Add a customer, project and task in the bottom menu';

  @override
  String get nothingMatchesFilter => 'Nothing matches the filter';

  @override
  String get filter => 'Filter';

  @override
  String get filterActive => 'Filter active';

  @override
  String get all => 'All';

  @override
  String get customers => 'Customers';

  @override
  String get projects => 'Projects';

  @override
  String get tasks => 'Tasks';

  @override
  String get clearFilter => 'Clear filter';

  @override
  String get apply => 'Apply';

  @override
  String get month => 'Month';

  @override
  String get week => 'Week';

  @override
  String get day => 'Day';

  @override
  String get agenda => 'Agenda';

  @override
  String get previous => 'Previous';

  @override
  String get next => 'Next';

  @override
  String get more => 'More';

  @override
  String from(String date) {
    return 'From $date';
  }

  @override
  String to(String date) {
    return 'To $date';
  }

  @override
  String get noWorkInInterval => 'No work in this interval';

  @override
  String get total => 'Total';

  @override
  String get exportCsv => 'Export CSV';

  @override
  String get importCsv => 'Import CSV';

  @override
  String get backup => 'Back up database';

  @override
  String get restore => 'Restore from backup';

  @override
  String get language => 'Language';

  @override
  String get languageSystem => 'System default';

  @override
  String get retention => 'Delete old entries';

  @override
  String get retentionInfo =>
      'Entries older than the selected period are deleted when the app starts.';

  @override
  String get retentionNever => 'Never';

  @override
  String retentionYears(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count years',
      one: '1 year',
    );
    return 'Older than $_temp0';
  }

  @override
  String get exportSaved => 'Export saved';

  @override
  String imported(int count) {
    return 'Imported entries: $count';
  }

  @override
  String importedSkipped(int count, int skipped) {
    return 'Imported entries: $count, skipped existing: $skipped';
  }

  @override
  String get importFailed => 'Import failed';

  @override
  String get nothingImported => 'Nothing was imported.';

  @override
  String get notUtf8 =>
      'The file is not UTF-8 text. In Excel, save it as \"CSV UTF-8\".';

  @override
  String csvLine(int line, String message) {
    return 'Line $line: $message';
  }

  @override
  String csvColumns(int count) {
    return 'expected at least 5 columns, found $count';
  }

  @override
  String get csvNames => 'the customer, project or task name is missing';

  @override
  String get csvDates => 'invalid start or end, expected e.g. 2026-11-23T08:00';

  @override
  String get csvOrder => 'the end must be after the start';

  @override
  String get backupSaved => 'Backup saved';

  @override
  String get restoreConfirm =>
      'Restoring replaces all data in the app with the backup. Current data will be deleted.';

  @override
  String get restored => 'Data restored from backup';

  @override
  String get restoreFailed => 'Restore failed';

  @override
  String get dataUnchanged => 'The data was left unchanged.';

  @override
  String get backupNotBackup =>
      'The file is not a Local Timesheet database backup.';

  @override
  String get backupNewer =>
      'The backup is from a newer version of the app. Update the app first.';

  @override
  String get backupCorrupt => 'The backup file is corrupted.';

  @override
  String get notificationChannel => 'Time tracking';

  @override
  String get notificationChannelDescription => 'Running time entry';
}
