import 'package:material_ui/material_ui.dart';

import '../data/database.dart';
import 'common.dart';
import 'filter.dart';
import 'language.dart';

class ReportScreen extends StatefulWidget {
  const ReportScreen({super.key});

  @override
  State<ReportScreen> createState() => _ReportScreenState();
}

class _ReportScreenState extends State<ReportScreen> {
  // vychozi interval: aktualni tyden pondeli-nedele
  late DateTime from = () {
    final now = DateTime.now();
    return DateTime(now.year, now.month, now.day - (now.weekday - 1));
  }();
  late DateTime to = DateTime(from.year, from.month, from.day + 6);
  late Stream<List<ReportRow>> report = _query();

  // "do" je vcetne celeho dne
  Stream<List<ReportRow>> _query() => db.watchReport(from, DateTime(to.year, to.month, to.day + 1));

  Future<void> _pick(bool isFrom) async {
    final d = await showDatePicker(
      context: context,
      initialDate: isFrom ? from : to,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (d == null) return;
    setState(() {
      isFrom ? from = d : to = d;
      report = _query();
    });
  }

  @override
  Widget build(BuildContext context) => Column(
    children: [
      Padding(
        padding: const EdgeInsets.all(8),
        child: Row(
          children: [
            Expanded(
              child: OutlinedButton(onPressed: () => _pick(true), child: Text(context.l.from(fmtDate(context, from)))),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: OutlinedButton(onPressed: () => _pick(false), child: Text(context.l.to(fmtDate(context, to)))),
            ),
          ],
        ),
      ),
      Expanded(
        child: StreamBuilder(
          stream: report,
          builder: (context, s) => ValueListenableBuilder(
            valueListenable: filter,
            builder: (context, f, _) {
              final rows = [
                for (final r in s.data ?? <ReportRow>[])
                  if (f.matches(r.customerId, r.projectId, r.taskId)) r,
              ];
              final children = <Widget>[];
              String? lastProject;
              for (final r in rows) {
                final project = '${r.customer} / ${r.project}';
                if (project != lastProject) {
                  lastProject = project;
                  children.add(
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
                      child: Text(project, style: Theme.of(context).textTheme.titleSmall),
                    ),
                  );
                }
                children.add(ListTile(title: Text(r.task), trailing: Text(fmtDuration(r.duration))));
              }
              final total = rows.fold(Duration.zero, (a, r) => a + r.duration);
              return Column(
                children: [
                  Expanded(
                    child: rows.isEmpty
                        ? Center(child: Text(context.l.noWorkInInterval))
                        : ListView(children: children),
                  ),
                  const Divider(height: 1),
                  ListTile(
                    title: Text(context.l.total),
                    trailing: Text(fmtDuration(total), style: Theme.of(context).textTheme.titleMedium),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    ],
  );
}
