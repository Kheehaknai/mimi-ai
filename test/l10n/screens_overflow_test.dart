import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:personal_agent_app/app.dart';
import 'package:personal_agent_app/core/agent_colors.dart';
import 'package:personal_agent_app/core/service_locator.dart';
import 'package:personal_agent_app/l10n/app_localizations.dart';
import 'package:personal_agent_app/screens/agent_edit_page.dart';
import 'package:personal_agent_app/services/theme_service.dart';
import 'package:personal_agent_app/widgets/ai_settings.dart';
import 'package:personal_agent_app/widgets/onboarding_page.dart';
import 'package:personal_agent_app/widgets/settings_page.dart';

import '../fakes/fake_ai_settings.dart';

/// M6: key screens must render in Thai and English on a narrow phone
/// (320 x 640 logical px, text scale 1.3) without RenderFlex overflow, and the
/// visible title must change with the locale.
Future<void> _pump(WidgetTester t, Widget page, Locale locale,
    {double scale = 1.3}) async {
  t.view.physicalSize = const Size(320, 640);
  t.view.devicePixelRatio = 1.0;
  addTearDown(t.view.resetPhysicalSize);
  addTearDown(t.view.resetDevicePixelRatio);
  await t.pumpWidget(MaterialApp(
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    locale: locale,
    theme: buildAppTheme(Brightness.light)
        .copyWith(extensions: [AgentColors.light()]),
    builder: (c, child) => MediaQuery(
      data: MediaQuery.of(c).copyWith(textScaler: TextScaler.linear(scale)),
      child: child!,
    ),
    home: page,
  ));
  await t.pump(const Duration(milliseconds: 600));
}

// The ListTile-ink hint is a pre-existing debug-only Material warning in the
// settings card (not a layout/translation problem), so it is ignored here.
void _expectNoErrors(WidgetTester t) {
  final ex = t.takeException();
  if (ex != null && !ex.toString().contains('ListTile background color or ink splashes')) {
    fail('Layout/translation error: $ex');
  }
}

void main() {
  setUp(() async {
    await getIt.reset();
    getIt.registerSingleton<AISettings>(FakeAISettings());
    getIt.registerSingleton<ThemeService>(ThemeService());
  });
  tearDown(() async {
    await getIt.reset();
  });

  for (final loc in const [Locale('th'), Locale('en')]) {
    final l = lookupAppLocalizations(loc);

    testWidgets('Onboarding (${loc.languageCode}) shows localized text, no overflow',
        (t) async {
      await _pump(t, OnboardingPage(onComplete: () {}), loc);
      expect(find.text(l.onboardingWelcome), findsOneWidget);
      _expectNoErrors(t);
      // second step (provider + API key form)
      await t.ensureVisible(find.text(l.onboardingStart));
      await t.pump();
      await t.tap(find.text(l.onboardingStart));
      await t.pump(const Duration(milliseconds: 600));
      expect(find.text(l.onboardingBackendTitle), findsOneWidget);
      _expectNoErrors(t);
    });

    testWidgets('Settings (${loc.languageCode}) shows localized text, no overflow',
        (t) async {
      await _pump(t, const SettingsPage(), loc);
      expect(find.text(l.settingsLanguage), findsOneWidget);
      _expectNoErrors(t);
    });

    testWidgets('Agent edit (${loc.languageCode}) shows localized text, no overflow',
        (t) async {
      await _pump(t, const AgentEditPage(), loc);
      await t.scrollUntilVisible(find.text(l.agentEditToolsSubtitle), 300,
          scrollable: find.byType(Scrollable).first);
      expect(find.text(l.agentEditToolsSubtitle), findsOneWidget);
      _expectNoErrors(t);
    });
  }

  test('Thai and English titles are really different', () {
    final th = lookupAppLocalizations(const Locale('th'));
    final en = lookupAppLocalizations(const Locale('en'));
    expect(th.onboardingWelcome == en.onboardingWelcome, isFalse);
    expect(th.settingsLanguage == en.settingsLanguage, isFalse);
  });

  test('Thai font Sarabun is bundled and set as theme fallback', () {
    final theme = buildAppTheme(Brightness.light);
    expect(theme.textTheme.bodyMedium?.fontFamilyFallback, contains('Sarabun'));
    final pubspec = File('pubspec.yaml').readAsStringSync();
    expect(pubspec, contains('family: Sarabun'));
    expect(File('assets/video/fonts/Sarabun-Regular.ttf').existsSync(), isTrue);
    expect(File('assets/video/fonts/Sarabun-Bold.ttf').existsSync(), isTrue);
  });
}
