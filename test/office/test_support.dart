import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:personal_agent_app/l10n/app_localizations.dart';
import 'package:personal_agent_app/office/office_characters.dart';

/// Flutter's test font (Ahem) draws every glyph as a square, so the golden
/// tests load fonts already installed on the Windows dev machine (no download,
/// nothing added to the project). If they are missing
/// golden tests are then skipped ([goldenFontsAvailable]).
final _latin = File(r'C:\Windows\Fonts\arial.ttf');
final _thai = File(r'C:\Windows\Fonts\leelawad.ttf');

/// Synchronous so it can be used in `skip:`.
bool get goldenFontsAvailable => _latin.existsSync() && _thai.existsSync();

Future<void> loadGoldenFonts() async {
  if (!goldenFontsAvailable) return;
  Future<void> load(String family, File f) async {
    final loader = FontLoader(family)
      ..addFont(Future.value(ByteData.sublistView(f.readAsBytesSync())));
    await loader.load();
  }

  // Icons: the font ships inside the Flutter SDK already on this machine.
  final icons = File('${Platform.environment['FLUTTER_ROOT'] ?? r'D:\Development\flutter'}'
      r'\bin\cache\artifacts\material_fonts\materialicons-regular.otf');
  if (icons.existsSync()) await load('MaterialIcons', icons);

  await load('TestLatin', _latin);
  await load('TestThai', _thai);
}

Widget testApp(Widget home, {Locale locale = const Locale('en'), bool fonts = false}) {
  return MaterialApp(
    locale: locale,
    supportedLocales: const [Locale('en'), Locale('th')],
    localizationsDelegates: [
      AppLocalizations.delegate,
      ...GlobalMaterialLocalizations.delegates,
    ],
    debugShowCheckedModeBanner: false,
    theme: ThemeData(
      useMaterial3: true,
      fontFamily: fonts ? 'TestLatin' : null,
      fontFamilyFallback: fonts ? const ['TestThai'] : null,
    ),
    home: home,
  );
}

/// Decodes the office picture straight from disk (the asset folder may not be
/// registered in pubspec.yaml yet, so the test bundle cannot serve it).
/// Call inside `tester.runAsync`.
Future<ui.Image> loadOfficeBg() async {
  final bytes = File('assets/office/office_bg.webp').readAsBytesSync();
  final codec = await ui.instantiateImageCodec(bytes);
  return (await codec.getNextFrame()).image;
}

/// The ten character pictures straight from disk (same reason as
/// [loadOfficeBg]). Call inside `tester.runAsync`.
Future<OfficeCharacterPainter> loadCharacterPainter() async {
  final out = <String, ui.Image>{};
  for (final k in ImageCharacterPainter.keys) {
    final bytes = File('assets/office/characters/$k.png').readAsBytesSync();
    final codec = await ui.instantiateImageCodec(bytes);
    out[k] = (await codec.getNextFrame()).image;
  }
  return ImageCharacterPainter(out);
}
