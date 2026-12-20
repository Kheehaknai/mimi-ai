import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:path_provider/path_provider.dart';

import 'app_localizations.dart';

/// ตัวเลือกภาษาของแอป: ไทย / English / ตามระบบ (เก็บเป็นไฟล์ JSON เหมือน ThemeService)
enum AppLanguage { thai, english, system }

class LocaleController extends ChangeNotifier {
  LocaleController._();
  static final LocaleController instance = LocaleController._();

  AppLanguage _language = AppLanguage.thai;
  AppLanguage get language => _language;

  /// null = ให้ MaterialApp ตัดสินใจตามระบบ (ถ้าไม่รองรับจะใช้ locale แรกใน supportedLocales = ไทย)
  Locale? get locale => switch (_language) {
        AppLanguage.thai => const Locale('th'),
        AppLanguage.english => const Locale('en'),
        AppLanguage.system => null,
      };

  Future<File> _file() async {
    final dir = await getApplicationDocumentsDirectory();
    return File('${dir.path}/locale.json');
  }

  Future<void> load() async {
    try {
      final file = await _file();
      if (await file.exists()) {
        final data = jsonDecode(await file.readAsString());
        final v = data['language'] as String?;
        _language = AppLanguage.values.firstWhere(
          (e) => e.name == v,
          orElse: () => AppLanguage.thai,
        );
        notifyListeners();
      }
    } catch (e) {
      debugPrint('LocaleController.load failed: $e');
    }
  }

  Future<void> setLanguage(AppLanguage language) async {
    if (_language == language) return;
    _language = language;
    notifyListeners();
    try {
      final file = await _file();
      await file.writeAsString(jsonEncode({'language': language.name}));
    } catch (e) {
      debugPrint('LocaleController.save failed: $e');
    }
  }
}

/// Localizations for code that has no BuildContext (helpers, controllers, services).
/// Uses the user's chosen language; for "system" follows the device language
/// (Thai or English, default Thai).
AppLocalizations currentL10n() {
  final chosen = LocaleController.instance.locale;
  final lang = (chosen ??
          WidgetsBinding.instance.platformDispatcher.locale)
      .languageCode;
  return lookupAppLocalizations(Locale(lang == 'en' ? 'en' : 'th'));
}
