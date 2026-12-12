import 'dart:async';

// kalender pouziva stary flutter/material; jeho widgety potrebuji tamni Material a Theme.
// ignore: deprecated_member_use
import 'package:flutter/material.dart' as legacy;
import 'package:kalender/kalender.dart';
import 'package:material_ui/material_ui.dart';

import '../data/database.dart';
import 'common.dart';
import 'filter.dart';
import 'language.dart';

class _Event extends KalenderEvent {
  _Event(this.info, {required super.start, required super.end});

  final EntryInfo info;

  @override
  _Event copyWithData({required DateTime start, required DateTime end}) => _Event(info, start: start, end: end);

  @override
  bool operator ==(Object other) => super == other && other is _Event && other.info == info;

  @override
  int get hashCode => Object.hash(super.hashCode, info);
}

// Kazdy pohled si pamatuje vlastni datum, pri prvnim otevreni ukaze dnesek.
// Vychozi chovani prebira datum z predchoziho pohledu, takze den po mesici ukazal 1. den mesice.
FloatingDateTime _restoreOrToday(ViewTransitionContext t) =>
    t.byView[t.newViewConfiguration.name]?.date ?? FloatingDateTime.fromExternal(DateTime.now());

String _label(BuildContext context, String mode) => switch (mode) {
  'month' => context.l.month,
  'week' => context.l.week,
  'day' => context.l.day,
  _ => context.l.agenda,
};

final _views = <String, ViewConfiguration>{
  'month': MonthViewConfiguration.singleMonth(dateResolver: _restoreOrToday),
  'week': MultiDayViewConfiguration.week(
    initialTimeOfDay: const KalenderTime(hour: 7, minute: 0),
    dateResolver: _restoreOrToday,
  ),
  'day': MultiDayViewConfiguration.singleDay(
    initialTimeOfDay: const KalenderTime(hour: 7, minute: 0),
    dateResolver: _restoreOrToday,
  ),
  'agenda': ScheduleViewConfiguration.continuous(dateResolver: _restoreOrToday),
};

class TimelineScreen extends StatefulWidget {
  const TimelineScreen({super.key});

  @override
  State<TimelineScreen> createState() => _TimelineScreenState();
}

class _TimelineScreenState extends State<TimelineScreen> {
  var mode = 'week';
  final events = DefaultEventsController();
  late final kalender = KalenderController(viewConfiguration: _views[mode]!);
  late final StreamSubscription<List<EntryInfo>> sub;
  List<EntryInfo> entries = [];

  @override
  void initState() {
    super.initState();
    sub = db.watchEntries().listen((list) {
      entries = list;
      _show();
    });
    filter.addListener(_show);
  }

  void _show() {
    final f = filter.value;
    events.replaceEvents([
      for (final e in entries)
        if (f.matches(e.customer.id, e.project.id, e.task.id))
          _Event(e, start: e.entry.start, end: e.entry.end ?? DateTime.now()),
    ]);
  }

  @override
  void dispose() {
    filter.removeListener(_show);
    sub.cancel();
    kalender.dispose();
    events.dispose();
    super.dispose();
  }

  Widget _tile(BuildContext context, KalenderEvent event, KalenderDateTimeRange _) {
    final e = (event as _Event).info;
    final scheme = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(color: scheme.primaryContainer, borderRadius: BorderRadius.circular(4)),
      child: Text(
        '${e.task.name}\n${e.customer.name} / ${e.project.name}',
        style: TextStyle(color: scheme.onPrimaryContainer, fontSize: 12),
        overflow: TextOverflow.ellipsis,
      ),
    );
  }

  Widget _scheduleTile(BuildContext context, KalenderEvent event, KalenderDateTimeRange _) {
    final e = (event as _Event).info;
    return ListTile(
      title: Text(e.task.name),
      subtitle: Text(
        '${e.customer.name} / ${e.project.name}\n'
        '${fmtTime(context, e.entry.start)} – ${e.entry.end == null ? context.l.running : fmtTime(context, e.entry.end!)}',
      ),
      trailing: Text(fmtDuration(entryDuration(e.entry))),
    );
  }

  @override
  Widget build(BuildContext context) {
    final tiles = TileComponents(tileBuilder: _tile);
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(8),
          child: SegmentedButton<String>(
            segments: [for (final m in _views.keys) ButtonSegment(value: m, label: Text(_label(context, m)))],
            selected: {mode},
            showSelectedIcon: false,
            onSelectionChanged: (s) => setState(() => kalender.viewConfiguration = _views[mode = s.single]!),
          ),
        ),
        // agenda je souvisly seznam bez stranek a ma vlastni nadpis mesice
        if (mode != 'agenda')
          Row(
            children: [
              IconButton(
                onPressed: kalender.animateToPreviousPage,
                icon: const Icon(Icons.chevron_left),
                tooltip: context.l.previous,
              ),
              Expanded(
                child: ValueListenableBuilder(
                  valueListenable: kalender.floatingVisibleRange,
                  builder: (context, range, _) => Text(
                    MaterialLocalizations.of(context).formatMonthYear(range.dominantMonthDate),
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                ),
              ),
              IconButton(
                onPressed: kalender.animateToNextPage,
                icon: const Icon(Icons.chevron_right),
                tooltip: context.l.next,
              ),
            ],
          ),
        Expanded(
          child: legacy.Theme(
            data: legacy.ThemeData(colorSchemeSeed: Colors.indigo, brightness: Theme.of(context).brightness),
            child: legacy.Material(
              child: KalenderView(
                locale: Localizations.localeOf(context),
                eventsController: events,
                kalenderController: kalender,
                // useky se upravuji formularem, ne pretahovanim v kalendari
                interaction: KalenderInteraction(
                  allowResizing: false,
                  allowRescheduling: false,
                  allowEventCreation: false,
                ),
                callbacks: KalenderCallbacks(onEventTapped: (e) => showEntryDetail(context, (e as _Event).info)),
                views: [
                  MultiDayViewParts(body: MultiDayBody(tileComponents: tiles)),
                  MonthViewParts(body: MonthBody(tileComponents: tiles)),
                  ScheduleViewParts(
                    body: ScheduleBody(tileComponents: ScheduleTileComponents(tileBuilder: _scheduleTile)),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}
