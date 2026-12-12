# Local Timesheet

The app specification is in README.md.

## Technical solution

- Flutter. Material widgets from the `material_ui` package, not from the deprecated `package:flutter/material.dart`.
- Database: drift (SQLite), file `lib/data/database.dart`. Cascade deletes via foreign keys (ON DELETE CASCADE, `PRAGMA foreign_keys = ON` on open). The UI updates via reactive queries (`watch`). The report is computed by an SQL query (clipping entries to the interval, SUM, GROUP BY).
- Live time of the running entry: a timer in `main.dart` calls `tickRunningEntry()` once a minute, which re-runs the watched entry queries while an entry is running (`markTablesUpdated`). That is why the report takes the current time directly in SQL (`strftime('%s', 'now')`).
- App settings (e.g. the filter, the last screen under the key `screen`) are stored in the `settings` table (key -> number) in the same database. A list (e.g. customers selected in the filter) is stored as multiple rows `name.<id>`.
- Calendar: the `kalender` package (version 0.x, API changes between minor versions, see the package's MIGRATION.md). It still uses the old `flutter/material`, so in `lib/ui/timeline.dart` it is wrapped in the old `Material` and `Theme`.
- Notifications: the `flutter_local_notifications` package, file `lib/notifications.dart`. The notification is shown, updated and cancelled according to the running entry in the database. The stop button works even when the app is not running: Android starts it in the background in a separate isolate, so the database is opened with `shareAcrossIsolates`.
- CSV: `lib/data/csv.dart` (own RFC 4180 parser, import in a transaction), file selection via the `file_picker` package (`lib/ui/data_menu.dart`).
- Backup: `lib/data/backup.dart`. Copy via `VACUUM INTO`, restore via `ATTACH` and copying tables in a transaction. When a migration changes the columns of an existing table, restore must be updated (currently `SELECT *`).
- Translations: `flutter gen-l10n`, texts in `lib/l10n/app_en.arb` (template) and `lib/l10n/app_cs.arb`; in the UI via `context.l.<key>` (`lib/ui/language.dart`). The data layer returns errors as codes (`CsvError`, `BackupError`); the UI builds the text.
- App icon: the source is `design/app_icon.svg` (108x108 adaptive icon canvas, content in the safe zone). Android 8+ uses the adaptive icon (`res/mipmap-anydpi-v26/ic_launcher.xml`, foreground `res/drawable/ic_launcher_foreground.xml` with the same shapes as the SVG, background color `ic_launcher_background`), older Android uses PNGs in `res/mipmap-*`, iOS uses opaque PNGs in `ios/Runner/Assets.xcassets/AppIcon.appiconset`. When changing the icon, all three places must be updated.
- Structure: `lib/main.dart` (top and bottom bar), `lib/ui/` (screens, forms in `common.dart`, filter in `filter.dart`), `test/`.

## Development

- After a database schema change: bump `schemaVersion`, add a step to `onUpgrade` and run `dart run build_runner build`. The generated `database.g.dart` is in git.
- New text: add the key to both ARB files and run `flutter gen-l10n` (generated files are in git).
- Tests: `flutter test`. Code check: `flutter analyze`. Formatting: `dart format -l 120 lib test`.
- Emulator: `ANDROID_AVD_HOME=~/.config/.android/avd ~/Android/emulator/emulator -avd pixel_api36`, then `flutter run`.
