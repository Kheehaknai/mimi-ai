import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:personal_agent_app/core/agent_colors.dart';
import 'package:personal_agent_app/l10n/app_localizations.dart';
import 'package:personal_agent_app/widgets/about_page.dart';

Future<void> _pump(WidgetTester t, Locale locale, AgentColors colors) async {
  await t.pumpWidget(MaterialApp(
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    locale: locale,
    theme: ThemeData(extensions: [colors]),
    home: const AboutView(),
  ));
  await t.pumpAndSettle();
}

void main() {
  // AboutView reads currentL10n() (default Thai in tests).
  for (final loc in const [Locale('th')]) {
    for (final dark in [false, true]) {
      testWidgets('About shows credits ($loc, dark=$dark) without overflow',
          (tester) async {
        await _pump(tester, loc, dark ? AgentColors.dark() : AgentColors.light());
        final l = lookupAppLocalizations(loc);
        await tester.scrollUntilVisible(
          find.text(l.aboutCreditsLibraries),
          300,
          scrollable: find.byType(Scrollable).first,
        );
        expect(find.text(l.aboutSectionCredits), findsOneWidget);
        expect(find.textContaining('LGPL-3.0'), findsOneWidget);
        expect(find.textContaining('github.com/3d-jq/personal-agent-app'),
            findsOneWidget);
        expect(tester.takeException(), isNull);
      });
    }
  }

  testWidgets('About build label is not the stale 2024 value', (tester) async {
    await _pump(tester, const Locale('th'), AgentColors.light());
    expect(find.text('2024.01'), findsNothing);
    expect(find.text('2026.12'), findsOneWidget);
  });
}
