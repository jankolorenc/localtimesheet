import 'dart:async';

import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';

import 'data/database.dart';
import 'l10n/app_localizations.dart';
import 'notifications.dart';
import 'ui/data_menu.dart';
import 'ui/filter.dart';
import 'ui/language.dart';
import 'ui/record.dart';
import 'ui/report.dart';
import 'ui/timeline.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await db.splitRunningAtMidnight();
  await db.deleteOldEntries();
  await loadFilter();
  await loadLanguage();
  // nazvy dnu a mesicu pro intl (kalendar); intl ma vestavenou jen en_US
  await initializeDateFormatting();
  // posledni vybrana obrazovka; vychozi je Record
  final screen = (await db.getSetting('screen') ?? 1).clamp(0, _screens.length - 1);
  runApp(
    ValueListenableBuilder(
      valueListenable: appLocale,
      builder: (context, locale, _) => MaterialApp(
        title: 'Local Timesheet',
        theme: ThemeData(colorSchemeSeed: Colors.indigo),
        darkTheme: ThemeData(colorSchemeSeed: Colors.indigo, brightness: Brightness.dark),
        locale: locale,
        supportedLocales: supportedLocales,
        localizationsDelegates: const [AppLocalizations.delegate, ...GlobalMaterialLocalizations.delegates],
        home: Home(initialIndex: screen),
      ),
    ),
  );
  // prubezne se menici cas beziciho useku, zarovnano na celou minutu
  Timer(Duration(seconds: 60 - DateTime.now().second), () {
    db.tickRunningEntry();
    Timer.periodic(const Duration(minutes: 1), (_) => db.tickRunningEntry());
  });
  // az po runApp: zadost o povoleni notifikaci potrebuje zobrazenou aktivitu
  await initNotifications();
}

class Home extends StatefulWidget {
  const Home({super.key, required this.initialIndex});

  final int initialIndex;

  @override
  State<Home> createState() => _HomeState();
}

const _screens = [
  ('Timeline', Icons.calendar_month, TimelineScreen()),
  ('Record', Icons.play_circle, RecordScreen()),
  ('Report', Icons.summarize, ReportScreen()),
];

class _HomeState extends State<Home> {
  late var index = widget.initialIndex;

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: Text(_screens[index].$1),
      actions: [
        for (final (i, (label, icon, _)) in _screens.indexed)
          IconButton(
            icon: Icon(icon),
            tooltip: label,
            isSelected: i == index,
            style: IconButton.styleFrom(
              backgroundColor: i == index ? Theme.of(context).colorScheme.secondaryContainer : null,
            ),
            onPressed: () {
              setState(() => index = i);
              db.setSetting('screen', i);
            },
          ),
        const DataMenu(),
      ],
    ),
    body: _screens[index].$3,
    bottomNavigationBar: BottomAppBar(
      child: Row(
        children: [
          if (index == 1) const Expanded(child: AddButton()),
          const Expanded(child: FilterButton()),
        ],
      ),
    ),
  );
}
