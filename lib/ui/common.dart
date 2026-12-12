import 'package:drift/drift.dart' show TableStatements;
import 'package:material_ui/material_ui.dart';

import '../data/database.dart';
import 'language.dart';

String fmtDuration(Duration d) => '${d.inHours} h ${d.inMinutes.remainder(60)} min';

String fmtDate(BuildContext c, DateTime d) => MaterialLocalizations.of(c).formatShortDate(d);

String fmtTime(BuildContext c, DateTime d) => MaterialLocalizations.of(
  c,
).formatTimeOfDay(TimeOfDay.fromDateTime(d), alwaysUse24HourFormat: MediaQuery.alwaysUse24HourFormatOf(c));

String fmtDateTime(BuildContext c, DateTime d) => '${fmtDate(c, d)} ${fmtTime(c, d)}';

String entryPath(EntryInfo e) => '${e.customer.name} / ${e.project.name} / ${e.task.name}';

Duration entryDuration(TimeEntry e) => (e.end ?? DateTime.now()).difference(e.start);

Future<bool> confirm(BuildContext context, String text) async =>
    await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        content: Text(text),
        actions: [
          TextButton(onPressed: () => Navigator.pop(c, false), child: Text(c.l.cancel)),
          FilledButton(onPressed: () => Navigator.pop(c, true), child: Text(c.l.ok)),
        ],
      ),
    ) ??
    false;

Future<void> confirmDelete(BuildContext context, String name, Future<void> Function() delete) async {
  if (await confirm(context, context.l.deleteConfirm(name))) await delete();
}

/// Formular s nazvem a volitelne nadrazenou polozkou. Vraci (id nadrazene, nazev).
Future<(int?, String)?> nameDialog(
  BuildContext context, {
  required String title,
  String name = '',
  List<(int, String)>? parents,
  int? parentId,
}) {
  final ctrl = TextEditingController(text: name);
  final formKey = GlobalKey<FormState>();
  var parent = parentId;
  return showDialog<(int?, String)>(
    context: context,
    builder: (c) => AlertDialog(
      title: Text(title),
      content: Form(
        key: formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (parents != null)
              DropdownButtonFormField<int>(
                initialValue: parent,
                isExpanded: true,
                items: [for (final (id, label) in parents) DropdownMenuItem(value: id, child: Text(label))],
                onChanged: (v) => parent = v,
                validator: (v) => v == null ? c.l.selectParent : null,
              ),
            TextFormField(
              controller: ctrl,
              autofocus: true,
              decoration: InputDecoration(labelText: c.l.name),
              validator: (v) => v!.trim().isEmpty ? c.l.enterName : null,
            ),
          ],
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(c), child: Text(c.l.cancel)),
        FilledButton(
          onPressed: () {
            if (formKey.currentState!.validate()) Navigator.pop(c, (parent, ctrl.text.trim()));
          },
          child: Text(c.l.save),
        ),
      ],
    ),
  );
}

Future<void> editCustomer(BuildContext context, [Customer? x]) async {
  final r = await nameDialog(context, title: context.l.customer, name: x?.name ?? '');
  if (r == null) return;
  x == null
      ? await db.into(db.customers).insert(CustomersCompanion.insert(name: r.$2))
      : await db.update(db.customers).replace(x.copyWith(name: r.$2));
}

Future<void> editProject(BuildContext context, [Project? x]) async {
  final parents = [for (final c in await db.select(db.customers).get()) (c.id, c.name)];
  if (!context.mounted) return;
  if (parents.isEmpty) return _snack(context, context.l.addCustomerFirst);
  final r = await nameDialog(
    context,
    title: context.l.project,
    name: x?.name ?? '',
    parents: parents,
    parentId: x?.customerId,
  );
  if (r == null) return;
  x == null
      ? await db.into(db.projects).insert(ProjectsCompanion.insert(customerId: r.$1!, name: r.$2))
      : await db.update(db.projects).replace(x.copyWith(customerId: r.$1!, name: r.$2));
}

Future<void> editTask(BuildContext context, [Task? x]) async {
  final tree = await db.watchTree().first;
  final parents = {
    for (final r in tree)
      if (r.project != null) (r.project!.id, '${r.customer.name} / ${r.project!.name}'),
  }.toList();
  if (!context.mounted) return;
  if (parents.isEmpty) return _snack(context, context.l.addProjectFirst);
  final r = await nameDialog(
    context,
    title: context.l.task,
    name: x?.name ?? '',
    parents: parents,
    parentId: x?.projectId,
  );
  if (r == null) return;
  x == null
      ? await db.into(db.tasks).insert(TasksCompanion.insert(projectId: r.$1!, name: r.$2))
      : await db.update(db.tasks).replace(x.copyWith(projectId: r.$1!, name: r.$2));
}

Future<void> editEntry(BuildContext context, [EntryInfo? x]) async {
  final tasks = [
    for (final r in await db.watchTree().first)
      if (r.task != null) (r.task!.id, '${r.customer.name} / ${r.project!.name} / ${r.task!.name}'),
  ];
  if (!context.mounted) return;
  if (tasks.isEmpty) return _snack(context, context.l.addTaskFirst);
  await Navigator.push(
    context,
    MaterialPageRoute<void>(
      builder: (_) => EntryForm(tasks: tasks, existing: x),
    ),
  );
}

void _snack(BuildContext context, String text) =>
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));

Future<DateTime?> pickDateTime(BuildContext context, DateTime init) async {
  final t = await showTimePicker(context: context, initialTime: TimeOfDay.fromDateTime(init));
  if (t == null || !context.mounted) return null;
  final d = await showDatePicker(
    context: context,
    initialDate: init,
    firstDate: DateTime(2000),
    lastDate: DateTime(2100),
  );
  if (d == null) return null;
  return DateTime(d.year, d.month, d.day, t.hour, t.minute);
}

class EntryForm extends StatefulWidget {
  const EntryForm({super.key, required this.tasks, this.existing});

  final List<(int, String)> tasks;
  final EntryInfo? existing;

  @override
  State<EntryForm> createState() => _EntryFormState();
}

class _EntryFormState extends State<EntryForm> {
  late int? taskId = widget.existing?.task.id;
  late DateTime start = widget.existing?.entry.start ?? toMinute(DateTime.now()).subtract(const Duration(hours: 1));
  late DateTime? end = widget.existing == null ? toMinute(DateTime.now()) : widget.existing!.entry.end;
  late final note = TextEditingController(text: widget.existing?.entry.note);

  bool get running => widget.existing != null && widget.existing!.entry.end == null;

  Future<void> save() async {
    String? error;
    if (taskId == null) error = context.l.selectTask;
    if (end == null && !running) error = context.l.enterEnd;
    if (end != null && !end!.isAfter(start)) error = context.l.endAfterStart;
    if (error != null) return _snack(context, error);

    final overlap = await db.hasOverlap(start, end ?? DateTime.now(), excludeId: widget.existing?.entry.id);
    if (!mounted) return;
    if (overlap && !await confirm(context, context.l.overlapConfirm)) return;
    await db.saveEntry(
      id: widget.existing?.entry.id,
      taskId: taskId!,
      start: start,
      end: end,
      note: note.text.trim().isEmpty ? null : note.text.trim(),
    );
    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: Text(widget.existing == null ? context.l.newTimeEntry : context.l.timeEntry),
      actions: [IconButton(onPressed: save, icon: const Icon(Icons.check), tooltip: context.l.save)],
    ),
    body: ListView(
      padding: const EdgeInsets.all(16),
      children: [
        DropdownButtonFormField<int>(
          initialValue: taskId,
          isExpanded: true,
          decoration: InputDecoration(labelText: context.l.task),
          items: [for (final (id, label) in widget.tasks) DropdownMenuItem(value: id, child: Text(label))],
          onChanged: (v) => setState(() => taskId = v),
        ),
        ListTile(
          title: Text(context.l.start),
          subtitle: Text(fmtDateTime(context, start)),
          onTap: () async {
            final d = await pickDateTime(context, start);
            if (d != null) setState(() => start = d);
          },
        ),
        ListTile(
          title: Text(context.l.end),
          subtitle: Text(end == null ? context.l.running : fmtDateTime(context, end!)),
          onTap: () async {
            final d = await pickDateTime(context, end ?? DateTime.now());
            if (d != null) setState(() => end = d);
          },
        ),
        TextField(
          controller: note,
          decoration: InputDecoration(labelText: context.l.note),
          maxLines: null,
        ),
      ],
    ),
  );
}

/// Detail useku s moznosti editace a smazani.
void showEntryDetail(BuildContext context, EntryInfo e) => showModalBottomSheet<void>(
  context: context,
  builder: (c) => Padding(
    padding: const EdgeInsets.all(16),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(e.task.name, style: Theme.of(c).textTheme.titleLarge),
        Text('${e.customer.name} / ${e.project.name}'),
        const SizedBox(height: 8),
        Text('${fmtDateTime(c, e.entry.start)} – ${e.entry.end == null ? c.l.running : fmtDateTime(c, e.entry.end!)}'),
        Text(c.l.duration(fmtDuration(entryDuration(e.entry)))),
        if (e.entry.note != null) Text(e.entry.note!),
        Row(
          mainAxisAlignment: MainAxisAlignment.end,
          children: [
            TextButton.icon(
              icon: const Icon(Icons.delete),
              label: Text(c.l.delete),
              onPressed: () async {
                Navigator.pop(c);
                await confirmDelete(context, e.task.name, () => db.timeEntries.deleteOne(e.entry));
              },
            ),
            TextButton.icon(
              icon: const Icon(Icons.edit),
              label: Text(c.l.edit),
              onPressed: () {
                Navigator.pop(c);
                editEntry(context, e);
              },
            ),
          ],
        ),
      ],
    ),
  ),
);

/// Tlacitko spodni listy: ikona nad popiskem.
class BarButton extends StatelessWidget {
  const BarButton(this.icon, this.label, this.onPressed, {super.key, this.highlighted = false});

  final IconData icon;
  final String label;
  final VoidCallback onPressed;
  final bool highlighted;

  @override
  Widget build(BuildContext context) => TextButton(
    onPressed: onPressed,
    style: TextButton.styleFrom(
      padding: const EdgeInsets.symmetric(horizontal: 2, vertical: 8),
      backgroundColor: highlighted ? Theme.of(context).colorScheme.secondaryContainer : null,
    ),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      // pri velkem pismu se popisek radeji zmensi nez zalomi
      children: [
        Icon(icon),
        FittedBox(fit: BoxFit.scaleDown, child: Text(label, maxLines: 1)),
      ],
    ),
  );
}
