# Local Timesheet

A time tracking app for the phone that records the time spent on tasks.
A customer can have zero or more projects. A project can have zero or more tasks. A task can have zero or more time entries.

## User interface

The app has 3 main screens, switched by icons in the top bar:
- Timeline
- Record
- Report

On launch, the last selected screen opens.

The bottom bar is on every screen. It always contains the filter; on the Record screen it also has an Add button.

Czech and English languages, selectable in the menu (three dots): system default, Czech, English. If the system uses neither, English is used. Date and time formats follow the selected language. The choice persists across restarts.

Dark mode follows the phone setting.

### Timeline

Time entries shown as items in a calendar. Calendar modes: month, week, day, agenda.
Above the calendar is a bar with the month name and arrows to the previous and next period. The agenda has no bar, because it is a continuous list with its own month headings.
Each mode remembers its own date; on first open it shows today.
Tapping a time entry shows its duration and the task, project and customer it belongs to. The entry can be edited or deleted.
Entries cannot be dragged or resized in the calendar; they are edited with a form.

### Record

A list of tasks grouped by project and customer. Tapping a task starts or stops recording time. If another task is being recorded, it is stopped and the selected one starts.
Above the list is the current time entry: its hierarchy, when recording started and when it ended ("running" for a running entry). If no task is being recorded, the last time entry is shown. A running entry is highlighted and has a stop button. This entry is never filtered out, so a running recording can always be stopped.
Tasks, projects and customers can be edited or deleted.

The Add button in the bottom bar opens a menu to add a new customer, project, task or time entry. Each form includes the parent items. The forms are also used to edit existing items.

### Report

A list of tasks worked on during the selected interval and how long each task was worked on within the interval (hours and minutes).
The interval is chosen with two date pickers, from and to. Defaults are the start and end of the current week (Monday to Sunday). The report has no interval presets.
For an entry that only partly overlaps the interval, only the part inside the interval counts.
The report is grouped by project, without project totals.
Below the list is the total time spent on tasks (hours and minutes).

### Filter

The bottom bar of every screen can filter the displayed information by customer, project and task.
The filter is a button that opens a form. The form has three dropdown menus with checkboxes (customers, projects, tasks); multiple items can be selected at each level. Nothing checked means everything. The project list narrows to the checked customers, the task list to the checked customers and projects.
When the filter is active, the button must look different (background color, filled icon and the label "Filter active").
The filter is shared by all screens and persists across app restarts. Filtered items that were deleted in the meantime are removed from the filter on startup.

## Functional requirements

Starting to record a time entry creates a record, so closing the app or restarting the phone does not lose the recording.
After a phone restart, it is enough to load the running entry when the app opens.
An entry stopped less than 2 minutes after starting is deleted automatically (accidental recording).
While time is being recorded, an Android notification is shown. It shows the running task and has a stop button.
Time entries are stored in a local database, so Android backs them up automatically.
An entry spanning midnight is split into per-day entries when recording stops (or when the app opens) and when an entry is added or edited manually.
When the app opens, time entries that ended more than N years ago are deleted (menu option (three dots): never, 1, 2, 3, 5, 10 years; default 5). Customers, projects and tasks are kept.
When an entry is added manually, the app warns about overlaps with existing entries but allows adding it after confirmation.
CSV export/import. One file, one row per time entry, columns: customer, project, task, start, end, note. Times in ISO 8601. Customers, projects or tasks without time entries are not exported.
Import adds data to the existing data. Customers, projects and tasks are matched by name within their parent, so no duplicates are created.
Export and import are in the menu (three dots) in the top bar. A running entry is not exported (it has no end). Export is UTF-8 with BOM, so Excel opens it correctly. Import accepts both comma and semicolon as separator (Czech Excel). An entry already in the database (same task, start and end) is skipped. If the file has an error, nothing is imported and the faulty line number is shown.
Backup and restore of the whole database in native SQLite format (including entities without entries, the running entry and settings) are in the same menu. Restore replaces all data and requires confirmation. Before restoring, the file is checked to be the app's database, not from a newer version and not corrupted; otherwise the data is left unchanged.
No support for old Android versions; the app targets the latest and previous Android version.

## Data model

Every entity except a time entry has a name.
A time entry has a start and an end with minute precision and can have a note. Unless it is being recorded, a time entry must have an end. Time entries may overlap.
Every entity except a customer must have a parent.
Deleting an entity automatically deletes its children. Deleting any entity requires a confirmation dialog.

## License

[MIT](LICENSE)
