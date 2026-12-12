import 'package:material_ui/material_ui.dart';

import '../data/database.dart';
import 'common.dart';
import 'language.dart';

/// Vybrana id na kazde urovni; prazdna mnozina = vse.
typedef Filter = ({Set<int> customers, Set<int> projects, Set<int> tasks});

const Filter noFilter = (customers: {}, projects: {}, tasks: {});

/// Filtr je spolecny pro vsechny obrazovky.
final filter = ValueNotifier<Filter>(noFilter);

/// Nacte ulozeny filtr z databaze, napr. po obnove ze zalohy.
Future<void> reloadFilter() async {
  // polozka mohla byt mezitim smazana; filtr jen na neexistujici id by skryl vse
  final tree = await db.watchTree().first;
  Future<Set<int>> load(String name, Iterable<int?> existing) async =>
      (await db.getSettingList(name)).toSet().intersection(existing.toSet());

  filter.value = (
    customers: await load('filter.customer', tree.map((r) => r.customer.id)),
    projects: await load('filter.project', tree.map((r) => r.project?.id)),
    tasks: await load('filter.task', tree.map((r) => r.task?.id)),
  );
}

/// Nacte ulozeny filtr a od te doby ho pri kazde zmene uklada.
Future<void> loadFilter() async {
  await reloadFilter();
  filter.addListener(() {
    final f = filter.value;
    db.setSettingList('filter.customer', f.customers);
    db.setSettingList('filter.project', f.projects);
    db.setSettingList('filter.task', f.tasks);
  });
}

extension FilterX on Filter {
  bool get active => customers.isNotEmpty || projects.isNotEmpty || tasks.isNotEmpty;

  bool matches(int customerId, int? projectId, int? taskId) =>
      (customers.isEmpty || customers.contains(customerId)) &&
      (projects.isEmpty || projects.contains(projectId)) &&
      (tasks.isEmpty || tasks.contains(taskId));
}

class FilterButton extends StatelessWidget {
  const FilterButton({super.key});

  @override
  Widget build(BuildContext context) => ValueListenableBuilder(
    valueListenable: filter,
    builder: (context, f, _) => BarButton(
      f.active ? Icons.filter_alt : Icons.filter_alt_outlined,
      f.active ? context.l.filterActive : context.l.filter,
      () => _showFilterDialog(context),
      highlighted: f.active,
    ),
  );
}

Future<void> _showFilterDialog(BuildContext context) async {
  final tree = await db.watchTree().first;
  if (!context.mounted) return;
  final f = filter.value;
  final sel = (customers: {...f.customers}, projects: {...f.projects}, tasks: {...f.tasks});
  final result = await showDialog<Filter>(
    context: context,
    builder: (c) => StatefulBuilder(
      builder: (c, setState) {
        final customers = {for (final r in tree) r.customer.id: r.customer.name};
        final projects = {
          for (final r in tree)
            if (r.project != null && (sel.customers.isEmpty || sel.customers.contains(r.customer.id)))
              r.project!.id: '${r.customer.name} / ${r.project!.name}',
        };
        // po odskrtnuti nadrazene polozky zahodit vybrane podrizene, ktere uz nejsou v nabidce
        sel.projects.retainAll(projects.keys);
        final tasks = {
          for (final r in tree)
            if (r.task != null &&
                (sel.customers.isEmpty || sel.customers.contains(r.customer.id)) &&
                (sel.projects.isEmpty || sel.projects.contains(r.project!.id)))
              r.task!.id: '${r.project!.name} / ${r.task!.name}',
        };
        sel.tasks.retainAll(tasks.keys);

        Widget multiSelect(String label, Map<int, String> options, Set<int> selected) => MenuAnchor(
          menuChildren: [
            for (final e in options.entries)
              CheckboxMenuButton(
                value: selected.contains(e.key),
                closeOnActivate: false,
                onChanged: (v) => setState(() => v! ? selected.add(e.key) : selected.remove(e.key)),
                child: Text(e.value),
              ),
          ],
          builder: (c, menu, _) => InkWell(
            onTap: options.isEmpty ? null : () => menu.isOpen ? menu.close() : menu.open(),
            child: InputDecorator(
              decoration: InputDecoration(labelText: label, suffixIcon: const Icon(Icons.arrow_drop_down)),
              child: Text(
                selected.isEmpty ? c.l.all : [for (final id in selected) options[id]].join(', '),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ),
        );

        return AlertDialog(
          title: Text(c.l.filter),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              multiSelect(c.l.customers, customers, sel.customers),
              const SizedBox(height: 8),
              multiSelect(c.l.projects, projects, sel.projects),
              const SizedBox(height: 8),
              multiSelect(c.l.tasks, tasks, sel.tasks),
            ],
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(c, noFilter), child: Text(c.l.clearFilter)),
            FilledButton(onPressed: () => Navigator.pop(c, sel), child: Text(c.l.apply)),
          ],
        );
      },
    ),
  );
  if (result != null) filter.value = result;
}
