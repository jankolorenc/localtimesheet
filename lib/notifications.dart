import 'dart:ui' show DartPluginRegistrant;

import 'package:flutter_local_notifications/flutter_local_notifications.dart';

import 'data/database.dart';
import 'l10n/app_localizations.dart';
import 'ui/language.dart';

final _plugin = FlutterLocalNotificationsPlugin();
const _id = 1;
const _stopAction = 'stop';

/// Spusti notifikaci beziciho zaznamu: zobrazi se, zmeni nebo zmizi podle databaze.
Future<void> initNotifications() async {
  await _plugin.initialize(
    settings: const InitializationSettings(android: AndroidInitializationSettings('@mipmap/ic_launcher')),
    onDidReceiveNotificationResponse: _onResponse,
    onDidReceiveBackgroundNotificationResponse: _onBackgroundResponse,
  );
  // Android 13+ se zepta jen poprve; bez povoleni notifikace proste nejsou
  await _plugin
      .resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>()
      ?.requestNotificationsPermission();

  db.watchEntries().map((list) => list.where((e) => e.entry.end == null).firstOrNull).distinct().listen(_show);
  // popisek tlacitka Stop podle noveho jazyka
  appLocale.addListener(() => _show(_shown));
}

EntryInfo? _shown;

Future<void> _show(EntryInfo? e) async {
  _shown = e;
  if (e == null) return _plugin.cancel(id: _id);
  final l = lookupAppLocalizations(effectiveLocale());
  await _plugin.show(
    id: _id,
    title: e.task.name,
    body: '${e.customer.name} / ${e.project.name}',
    notificationDetails: NotificationDetails(
      android: AndroidNotificationDetails(
        'recording',
        l.notificationChannel,
        channelDescription: l.notificationChannelDescription,
        importance: Importance.low,
        priority: Priority.low,
        ongoing: true,
        autoCancel: false,
        onlyAlertOnce: true,
        usesChronometer: true,
        when: e.entry.start.millisecondsSinceEpoch,
        actions: [AndroidNotificationAction(_stopAction, l.stop)],
      ),
    ),
  );
}

void _onResponse(NotificationResponse r) {
  if (r.actionId == _stopAction) db.stopRecording();
}

/// Tlacitko Stop, kdyz aplikace nebezi v popredi. Bezi v samostatnem izolatu.
@pragma('vm:entry-point')
Future<void> _onBackgroundResponse(NotificationResponse r) async {
  if (r.actionId != _stopAction) return;
  // drift_flutter hleda cestu k databazi pres plugin path_provider
  DartPluginRegistrant.ensureInitialized();
  await db.stopRecording();
}
