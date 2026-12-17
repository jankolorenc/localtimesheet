import 'package:drift/drift.dart' show TableStatements;
import 'package:material_ui/material_ui.dart';

import '../data/database.dart';
import 'common.dart';
import 'filter.dart';
import 'language.dart';

class RecordScreen extends StatelessWidget {
  const RecordScreen({super.key});

  @override
  Widget build(BuildContext context) => Column(
    children: [
      StreamBuilder(
        stream: db.watchEntries(),
        builder: (context, s) {
          final entries = s.data ?? [];
          if (entries.isEmpty) return const SizedBox.shrink();
          final e = entries.firstWhere((e) => e.entry.end == null, orElse: () => entries.first);
          return _CurrentEntry(e);
        },
      ),
      const Expanded(child: _TaskTree()),
    ],
  );
}

/// Tlacitko spodni listy na obrazovce Record: menu pro pridani polozek.
class AddButton extends StatelessWidget {
  const AddButton({super.key});

  @override
  Widget build(BuildContext context) => MenuAnchor(
    menuChildren: [
      MenuItemButton(
        leadingIcon: const Icon(Icons.business),
        onPressed: () => editCustomer(context),
        child: Text(context.l.customer),
      ),
      MenuItemButton(
        leadingIcon: const Icon(Icons.folder),
        onPressed: () => editProject(context),
        child: Text(context.l.project),
      ),
      MenuItemButton(
        leadingIcon: const Icon(Icons.task_alt),
        onPressed: () => editTask(context),
        child: Text(context.l.task),
      ),
      MenuItemButton(
        leadingIcon: const Icon(Icons.more_time),
        onPressed: () => editEntry(context),
        child: Text(context.l.timeEntry),
      ),
    ],
    builder: (context, menu, _) => BarButton(Icons.add, context.l.add, () => menu.isOpen ? menu.close() : menu.open()),
  );
}

class _CurrentEntry extends StatelessWidget {
  const _CurrentEntry(this.e);

  final EntryInfo e;

  @override
  Widget build(BuildContext context) {
    final running = e.entry.end == null;
    final scheme = Theme.of(context).colorScheme;
    return Card(
      color: running ? scheme.primaryContainer : null,
      margin: const EdgeInsets.all(8),
      child: ListTile(
        title: Text(e.task.name),
        subtitle: Text(
          '${e.customer.name} / ${e.project.name}\n'
          '${fmtDateTime(context, e.entry.start)} – '
          '${running ? '${context.l.running} · ${fmtDuration(entryDuration(e.entry))}' : fmtDateTime(context, e.entry.end!)}',
        ),
        isThreeLine: true,
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (!running) Text(fmtDuration(entryDuration(e.entry))),
            IconButton(icon: const Icon(Icons.edit), tooltip: context.l.edit, onPressed: () => editEntry(context, e)),
            running
                ? IconButton(
                    icon: Icon(Icons.stop_circle, color: scheme.error),
                    tooltip: context.l.stop,
                    onPressed: db.stopRecording,
                  )
                : IconButton(
                    icon: const Icon(Icons.play_circle_outline),
                    tooltip: context.l.start,
                    onPressed: () => db.toggleRecording(e.task.id),
                  ),
          ],
        ),
        onTap: () => showEntryDetail(context, e),
      ),
    );
  }
}

class _TaskTree extends StatefulWidget {
  const _TaskTree();

  @override
  State<_TaskTree> createState() => _TaskTreeState();
}

class _TaskTreeState extends State<_TaskTree> {
  // Expanded customers and projects (ids); initially only the branch of the entry shown at the top.
  final _expandedCustomers = <int>{};
  final _expandedProjects = <int>{};
  var _initialized = false;

  void _toggle(Set<int> set, int id) => setState(() => set.contains(id) ? set.remove(id) : set.add(id));

  @override
  Widget build(BuildContext context) => StreamBuilder(
    // Bezici usek se meni jen pres timeEntries, ktere watchEntries sleduje.
    stream: db.watchEntries(),
    builder: (context, entries) {
      final runningTask = entries.data?.where((e) => e.entry.end == null).firstOrNull?.task.id;
      if (!_initialized && entries.hasData) {
        _initialized = true;
        final list = entries.data!;
        // same entry as the card at the top of RecordScreen
        final top = list.where((e) => e.entry.end == null).firstOrNull ?? list.firstOrNull;
        if (top != null) {
          _expandedCustomers.add(top.customer.id);
          _expandedProjects.add(top.project.id);
        }
      }
      return StreamBuilder(
        stream: db.watchTree(),
        builder: (context, s) => ValueListenableBuilder(
          valueListenable: filter,
          builder: (context, f, _) {
            final rows = [
              for (final r in s.data ?? <TreeRow>[])
                if (f.matches(r.customer.id, r.project?.id, r.task?.id)) r,
            ];
            if (rows.isEmpty) {
              return Center(child: Text(f.active ? context.l.nothingMatchesFilter : context.l.emptyTree));
            }
            final children = <Widget>[];
            Customer? lastCustomer;
            Project? lastProject;
            for (final r in rows) {
              if (r.customer.id != lastCustomer?.id) {
                lastCustomer = r.customer;
                children.add(
                  _header(
                    context,
                    r.customer.name,
                    Theme.of(context).textTheme.titleMedium,
                    _expandedCustomers.contains(r.customer.id),
                    () => _toggle(_expandedCustomers, r.customer.id),
                    () => editCustomer(context, r.customer),
                    () => confirmDelete(context, r.customer.name, () => db.customers.deleteOne(r.customer)),
                  ),
                );
              }
              if (!_expandedCustomers.contains(r.customer.id)) continue;
              final p = r.project;
              if (p != null && p.id != lastProject?.id) {
                lastProject = p;
                children.add(
                  Padding(
                    padding: const EdgeInsets.only(left: 16),
                    child: _header(
                      context,
                      p.name,
                      Theme.of(context).textTheme.titleSmall,
                      _expandedProjects.contains(p.id),
                      () => _toggle(_expandedProjects, p.id),
                      () => editProject(context, p),
                      () => confirmDelete(context, p.name, () => db.projects.deleteOne(p)),
                    ),
                  ),
                );
              }
              final t = r.task;
              if (t != null && _expandedProjects.contains(p?.id)) {
                final recording = t.id == runningTask;
                children.add(
                  ListTile(
                    contentPadding: const EdgeInsets.only(left: 40, right: 0),
                    leading: Icon(
                      recording ? Icons.stop_circle : Icons.play_circle_outline,
                      color: recording ? Theme.of(context).colorScheme.error : null,
                    ),
                    title: Text(t.name),
                    selected: recording,
                    onTap: () => db.toggleRecording(t.id),
                    trailing: _menu(
                      () => editTask(context, t),
                      () => confirmDelete(context, t.name, () => db.tasks.deleteOne(t)),
                    ),
                  ),
                );
              }
            }
            return ListView(children: children);
          },
        ),
      );
    },
  );

  Widget _header(
    BuildContext context,
    String name,
    TextStyle? style,
    bool expanded,
    VoidCallback toggle,
    VoidCallback edit,
    VoidCallback delete,
  ) => InkWell(
    onTap: toggle,
    child: Row(
      children: [
        const SizedBox(width: 8),
        Icon(expanded ? Icons.expand_more : Icons.chevron_right),
        const SizedBox(width: 8),
        Expanded(child: Text(name, style: style)),
        _menu(edit, delete),
      ],
    ),
  );

  Widget _menu(VoidCallback edit, VoidCallback delete) => PopupMenuButton<VoidCallback>(
    onSelected: (f) => f(),
    itemBuilder: (c) => [
      PopupMenuItem(value: edit, child: Text(c.l.edit)),
      PopupMenuItem(value: delete, child: Text(c.l.delete)),
    ],
  );
}
