import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_cs.dart';
import 'app_localizations_en.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('cs'),
    Locale('en'),
  ];

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @save.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get save;

  /// No description provided for @ok.
  ///
  /// In en, this message translates to:
  /// **'OK'**
  String get ok;

  /// No description provided for @edit.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get edit;

  /// No description provided for @delete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get delete;

  /// No description provided for @deleteConfirm.
  ///
  /// In en, this message translates to:
  /// **'Delete \"{name}\" including all its items?'**
  String deleteConfirm(String name);

  /// No description provided for @selectParent.
  ///
  /// In en, this message translates to:
  /// **'Select a parent item'**
  String get selectParent;

  /// No description provided for @name.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get name;

  /// No description provided for @enterName.
  ///
  /// In en, this message translates to:
  /// **'Enter a name'**
  String get enterName;

  /// No description provided for @customer.
  ///
  /// In en, this message translates to:
  /// **'Customer'**
  String get customer;

  /// No description provided for @project.
  ///
  /// In en, this message translates to:
  /// **'Project'**
  String get project;

  /// No description provided for @task.
  ///
  /// In en, this message translates to:
  /// **'Task'**
  String get task;

  /// No description provided for @timeEntry.
  ///
  /// In en, this message translates to:
  /// **'Time entry'**
  String get timeEntry;

  /// No description provided for @newTimeEntry.
  ///
  /// In en, this message translates to:
  /// **'New time entry'**
  String get newTimeEntry;

  /// No description provided for @addCustomerFirst.
  ///
  /// In en, this message translates to:
  /// **'Add a customer first'**
  String get addCustomerFirst;

  /// No description provided for @addProjectFirst.
  ///
  /// In en, this message translates to:
  /// **'Add a project first'**
  String get addProjectFirst;

  /// No description provided for @addTaskFirst.
  ///
  /// In en, this message translates to:
  /// **'Add a task first'**
  String get addTaskFirst;

  /// No description provided for @selectTask.
  ///
  /// In en, this message translates to:
  /// **'Select a task'**
  String get selectTask;

  /// No description provided for @enterEnd.
  ///
  /// In en, this message translates to:
  /// **'Enter the end'**
  String get enterEnd;

  /// No description provided for @endAfterStart.
  ///
  /// In en, this message translates to:
  /// **'The end must be after the start'**
  String get endAfterStart;

  /// No description provided for @overlapConfirm.
  ///
  /// In en, this message translates to:
  /// **'This entry overlaps another one. Save anyway?'**
  String get overlapConfirm;

  /// No description provided for @start.
  ///
  /// In en, this message translates to:
  /// **'Start'**
  String get start;

  /// No description provided for @end.
  ///
  /// In en, this message translates to:
  /// **'End'**
  String get end;

  /// No description provided for @running.
  ///
  /// In en, this message translates to:
  /// **'running'**
  String get running;

  /// No description provided for @note.
  ///
  /// In en, this message translates to:
  /// **'Note'**
  String get note;

  /// No description provided for @duration.
  ///
  /// In en, this message translates to:
  /// **'Duration: {duration}'**
  String duration(String duration);

  /// No description provided for @stop.
  ///
  /// In en, this message translates to:
  /// **'Stop'**
  String get stop;

  /// No description provided for @add.
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get add;

  /// No description provided for @emptyTree.
  ///
  /// In en, this message translates to:
  /// **'Add a customer, project and task in the bottom menu'**
  String get emptyTree;

  /// No description provided for @nothingMatchesFilter.
  ///
  /// In en, this message translates to:
  /// **'Nothing matches the filter'**
  String get nothingMatchesFilter;

  /// No description provided for @filter.
  ///
  /// In en, this message translates to:
  /// **'Filter'**
  String get filter;

  /// No description provided for @filterActive.
  ///
  /// In en, this message translates to:
  /// **'Filter active'**
  String get filterActive;

  /// No description provided for @all.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get all;

  /// No description provided for @customers.
  ///
  /// In en, this message translates to:
  /// **'Customers'**
  String get customers;

  /// No description provided for @projects.
  ///
  /// In en, this message translates to:
  /// **'Projects'**
  String get projects;

  /// No description provided for @tasks.
  ///
  /// In en, this message translates to:
  /// **'Tasks'**
  String get tasks;

  /// No description provided for @clearFilter.
  ///
  /// In en, this message translates to:
  /// **'Clear filter'**
  String get clearFilter;

  /// No description provided for @apply.
  ///
  /// In en, this message translates to:
  /// **'Apply'**
  String get apply;

  /// No description provided for @month.
  ///
  /// In en, this message translates to:
  /// **'Month'**
  String get month;

  /// No description provided for @week.
  ///
  /// In en, this message translates to:
  /// **'Week'**
  String get week;

  /// No description provided for @day.
  ///
  /// In en, this message translates to:
  /// **'Day'**
  String get day;

  /// No description provided for @agenda.
  ///
  /// In en, this message translates to:
  /// **'Agenda'**
  String get agenda;

  /// No description provided for @previous.
  ///
  /// In en, this message translates to:
  /// **'Previous'**
  String get previous;

  /// No description provided for @next.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get next;

  /// No description provided for @more.
  ///
  /// In en, this message translates to:
  /// **'More'**
  String get more;

  /// No description provided for @from.
  ///
  /// In en, this message translates to:
  /// **'From {date}'**
  String from(String date);

  /// No description provided for @to.
  ///
  /// In en, this message translates to:
  /// **'To {date}'**
  String to(String date);

  /// No description provided for @noWorkInInterval.
  ///
  /// In en, this message translates to:
  /// **'No work in this interval'**
  String get noWorkInInterval;

  /// No description provided for @total.
  ///
  /// In en, this message translates to:
  /// **'Total'**
  String get total;

  /// No description provided for @exportCsv.
  ///
  /// In en, this message translates to:
  /// **'Export CSV'**
  String get exportCsv;

  /// No description provided for @importCsv.
  ///
  /// In en, this message translates to:
  /// **'Import CSV'**
  String get importCsv;

  /// No description provided for @backup.
  ///
  /// In en, this message translates to:
  /// **'Back up database'**
  String get backup;

  /// No description provided for @restore.
  ///
  /// In en, this message translates to:
  /// **'Restore from backup'**
  String get restore;

  /// No description provided for @language.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get language;

  /// No description provided for @languageSystem.
  ///
  /// In en, this message translates to:
  /// **'System default'**
  String get languageSystem;

  /// No description provided for @retention.
  ///
  /// In en, this message translates to:
  /// **'Delete old entries'**
  String get retention;

  /// No description provided for @retentionInfo.
  ///
  /// In en, this message translates to:
  /// **'Entries older than the selected period are deleted when the app starts.'**
  String get retentionInfo;

  /// No description provided for @retentionNever.
  ///
  /// In en, this message translates to:
  /// **'Never'**
  String get retentionNever;

  /// No description provided for @retentionYears.
  ///
  /// In en, this message translates to:
  /// **'Older than {count, plural, =1{1 year} other{{count} years}}'**
  String retentionYears(int count);

  /// No description provided for @exportSaved.
  ///
  /// In en, this message translates to:
  /// **'Export saved'**
  String get exportSaved;

  /// No description provided for @imported.
  ///
  /// In en, this message translates to:
  /// **'Imported entries: {count}'**
  String imported(int count);

  /// No description provided for @importedSkipped.
  ///
  /// In en, this message translates to:
  /// **'Imported entries: {count}, skipped existing: {skipped}'**
  String importedSkipped(int count, int skipped);

  /// No description provided for @importFailed.
  ///
  /// In en, this message translates to:
  /// **'Import failed'**
  String get importFailed;

  /// No description provided for @nothingImported.
  ///
  /// In en, this message translates to:
  /// **'Nothing was imported.'**
  String get nothingImported;

  /// No description provided for @notUtf8.
  ///
  /// In en, this message translates to:
  /// **'The file is not UTF-8 text. In Excel, save it as \"CSV UTF-8\".'**
  String get notUtf8;

  /// No description provided for @csvLine.
  ///
  /// In en, this message translates to:
  /// **'Line {line}: {message}'**
  String csvLine(int line, String message);

  /// No description provided for @csvColumns.
  ///
  /// In en, this message translates to:
  /// **'expected at least 5 columns, found {count}'**
  String csvColumns(int count);

  /// No description provided for @csvNames.
  ///
  /// In en, this message translates to:
  /// **'the customer, project or task name is missing'**
  String get csvNames;

  /// No description provided for @csvDates.
  ///
  /// In en, this message translates to:
  /// **'invalid start or end, expected e.g. 2026-11-23T08:00'**
  String get csvDates;

  /// No description provided for @csvOrder.
  ///
  /// In en, this message translates to:
  /// **'the end must be after the start'**
  String get csvOrder;

  /// No description provided for @backupSaved.
  ///
  /// In en, this message translates to:
  /// **'Backup saved'**
  String get backupSaved;

  /// No description provided for @restoreConfirm.
  ///
  /// In en, this message translates to:
  /// **'Restoring replaces all data in the app with the backup. Current data will be deleted.'**
  String get restoreConfirm;

  /// No description provided for @restored.
  ///
  /// In en, this message translates to:
  /// **'Data restored from backup'**
  String get restored;

  /// No description provided for @restoreFailed.
  ///
  /// In en, this message translates to:
  /// **'Restore failed'**
  String get restoreFailed;

  /// No description provided for @dataUnchanged.
  ///
  /// In en, this message translates to:
  /// **'The data was left unchanged.'**
  String get dataUnchanged;

  /// No description provided for @backupNotBackup.
  ///
  /// In en, this message translates to:
  /// **'The file is not a Local Timesheet database backup.'**
  String get backupNotBackup;

  /// No description provided for @backupNewer.
  ///
  /// In en, this message translates to:
  /// **'The backup is from a newer version of the app. Update the app first.'**
  String get backupNewer;

  /// No description provided for @backupCorrupt.
  ///
  /// In en, this message translates to:
  /// **'The backup file is corrupted.'**
  String get backupCorrupt;

  /// No description provided for @notificationChannel.
  ///
  /// In en, this message translates to:
  /// **'Time tracking'**
  String get notificationChannel;

  /// No description provided for @notificationChannelDescription.
  ///
  /// In en, this message translates to:
  /// **'Running time entry'**
  String get notificationChannelDescription;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['cs', 'en'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'cs':
      return AppLocalizationsCs();
    case 'en':
      return AppLocalizationsEn();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
