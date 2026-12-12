import 'dart:ui' show PlatformDispatcher;

import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../data/database.dart';
import '../l10n/app_localizations.dart';

/// Anglictina prvni: je zalozni jazyk, kdyz system nema ani cestinu, ani anglictinu.
const supportedLocales = [Locale('en'), Locale('cs')];

/// Vybrany jazyk; null = podle systemu.
final appLocale = ValueNotifier<Locale?>(null);

/// Volby ulozene v nastaveni pod klicem `locale` jako index.
const languageChoices = <Locale?>[null, Locale('cs'), Locale('en')];

/// Jazyk, ve kterem aplikace skutecne bezi (i mimo strom widgetu, napr. v notifikaci).
Locale effectiveLocale() =>
    appLocale.value ??
    PlatformDispatcher.instance.locales
        .map((l) => Locale(l.languageCode))
        .firstWhere(supportedLocales.contains, orElse: () => supportedLocales.first);

/// Nacte ulozeny jazyk a od te doby ho pri kazde zmene uklada.
Future<void> loadLanguage() async {
  appLocale.value = languageChoices[(await db.getSetting('locale') ?? 0).clamp(0, languageChoices.length - 1)];
  _applyIntl();
  appLocale.addListener(() {
    db.setSetting('locale', languageChoices.indexOf(appLocale.value));
    _applyIntl();
  });
}

// intl (DateFormat, nazvy dnu v kalendari) bere vychozi jazyk odsud
void _applyIntl() => Intl.defaultLocale = effectiveLocale().languageCode;

extension L10n on BuildContext {
  AppLocalizations get l => AppLocalizations.of(this);
}
