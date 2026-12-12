// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Czech (`cs`).
class AppLocalizationsCs extends AppLocalizations {
  AppLocalizationsCs([String locale = 'cs']) : super(locale);

  @override
  String get cancel => 'Zrušit';

  @override
  String get save => 'Uložit';

  @override
  String get ok => 'OK';

  @override
  String get edit => 'Upravit';

  @override
  String get delete => 'Smazat';

  @override
  String deleteConfirm(String name) {
    return 'Smazat „$name“ včetně všech podřízených položek?';
  }

  @override
  String get selectParent => 'Vyber nadřazenou položku';

  @override
  String get name => 'Název';

  @override
  String get enterName => 'Zadej název';

  @override
  String get customer => 'Zákazník';

  @override
  String get project => 'Projekt';

  @override
  String get task => 'Úkol';

  @override
  String get timeEntry => 'Časový úsek';

  @override
  String get newTimeEntry => 'Nový úsek';

  @override
  String get addCustomerFirst => 'Nejdřív přidej zákazníka';

  @override
  String get addProjectFirst => 'Nejdřív přidej projekt';

  @override
  String get addTaskFirst => 'Nejdřív přidej úkol';

  @override
  String get selectTask => 'Vyber úkol';

  @override
  String get enterEnd => 'Zadej konec';

  @override
  String get endAfterStart => 'Konec musí být po začátku';

  @override
  String get overlapConfirm =>
      'Úsek se překrývá s jiným úsekem. Přesto uložit?';

  @override
  String get start => 'Začátek';

  @override
  String get end => 'Konec';

  @override
  String get running => 'probíhá';

  @override
  String get note => 'Poznámka';

  @override
  String duration(String duration) {
    return 'Trvání: $duration';
  }

  @override
  String get stop => 'Zastavit';

  @override
  String get add => 'Přidat';

  @override
  String get emptyTree => 'Přidej zákazníka, projekt a úkol v dolním menu';

  @override
  String get nothingMatchesFilter => 'Filtru nic neodpovídá';

  @override
  String get filter => 'Filtr';

  @override
  String get filterActive => 'Filtr aktivní';

  @override
  String get all => 'Vše';

  @override
  String get customers => 'Zákazníci';

  @override
  String get projects => 'Projekty';

  @override
  String get tasks => 'Úkoly';

  @override
  String get clearFilter => 'Zrušit filtr';

  @override
  String get apply => 'Použít';

  @override
  String get month => 'Měsíc';

  @override
  String get week => 'Týden';

  @override
  String get day => 'Den';

  @override
  String get agenda => 'Agenda';

  @override
  String get previous => 'Předchozí';

  @override
  String get next => 'Další';

  @override
  String get more => 'Další';

  @override
  String from(String date) {
    return 'Od $date';
  }

  @override
  String to(String date) {
    return 'Do $date';
  }

  @override
  String get noWorkInInterval => 'V tomto intervalu není žádná práce';

  @override
  String get total => 'Celkem';

  @override
  String get exportCsv => 'Export CSV';

  @override
  String get importCsv => 'Import CSV';

  @override
  String get backup => 'Záloha databáze';

  @override
  String get restore => 'Obnovit ze zálohy';

  @override
  String get language => 'Jazyk';

  @override
  String get languageSystem => 'Podle systému';

  @override
  String get retention => 'Mazání starých úseků';

  @override
  String get retentionInfo =>
      'Úseky starší než zvolená doba se smažou při spuštění aplikace.';

  @override
  String get retentionNever => 'Nemazat';

  @override
  String retentionYears(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count let',
      few: '$count roky',
      one: '1 rok',
    );
    return 'Starší než $_temp0';
  }

  @override
  String get exportSaved => 'Export uložen';

  @override
  String imported(int count) {
    return 'Importováno úseků: $count';
  }

  @override
  String importedSkipped(int count, int skipped) {
    return 'Importováno úseků: $count, přeskočeno již existujících: $skipped';
  }

  @override
  String get importFailed => 'Import se nepovedl';

  @override
  String get nothingImported => 'Nic nebylo importováno.';

  @override
  String get notUtf8 =>
      'Soubor není text v kódování UTF-8. V Excelu ho ulož jako „CSV UTF-8“.';

  @override
  String csvLine(int line, String message) {
    return 'Řádek $line: $message';
  }

  @override
  String csvColumns(int count) {
    return 'očekávám aspoň 5 sloupců, je jich $count';
  }

  @override
  String get csvNames => 'chybí název zákazníka, projektu nebo úkolu';

  @override
  String get csvDates =>
      'neplatný začátek nebo konec, očekávám např. 2026-11-23T08:00';

  @override
  String get csvOrder => 'konec musí být po začátku';

  @override
  String get backupSaved => 'Záloha uložena';

  @override
  String get restoreConfirm =>
      'Obnovení nahradí všechna data v aplikaci daty ze zálohy. Současná data se smažou.';

  @override
  String get restored => 'Data obnovena ze zálohy';

  @override
  String get restoreFailed => 'Obnova se nepovedla';

  @override
  String get dataUnchanged => 'Data zůstala beze změny.';

  @override
  String get backupNotBackup => 'Soubor není záloha databáze Local Timesheet.';

  @override
  String get backupNewer =>
      'Záloha je z novější verze aplikace. Nejdřív aplikaci aktualizuj.';

  @override
  String get backupCorrupt => 'Soubor zálohy je poškozený.';

  @override
  String get notificationChannel => 'Záznam času';

  @override
  String get notificationChannelDescription => 'Běžící záznam času';
}
