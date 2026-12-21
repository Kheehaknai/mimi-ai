import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:personal_agent_app/core/agent_colors.dart';
import 'package:personal_agent_app/l10n/app_localizations.dart';
import 'package:personal_agent_app/office/office_palette.dart';
import 'package:personal_agent_app/office/office_snapshot.dart';
import 'package:personal_agent_app/office/task_monitor/task_monitor_screen.dart';

Future<Color> _bodyColor(WidgetTester tester, Brightness b) async {
  await tester.pumpWidget(MaterialApp(
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    locale: const Locale('th'),
    theme: ThemeData(
      brightness: b,
      extensions: [b == Brightness.dark ? AgentColors.dark() : AgentColors.light()],
    ),
    home: Scaffold(body: TaskMonitorView(snapshot: OfficeSnapshot.mock())),
  ));
  // MaterialApp animates theme changes; let it finish.
  await tester.pump(const Duration(seconds: 1));
  final box = tester.widget<ColoredBox>(find
      .descendant(of: find.byType(TaskMonitorView), matching: find.byType(ColoredBox))
      .first);
  return box.color;
}

void main() {
  testWidgets('Task Monitor body follows the dark theme', (tester) async {
    expect(await _bodyColor(tester, Brightness.light), OfficePalette.pageBackground);
    expect(await _bodyColor(tester, Brightness.dark), AgentColors.dark().background);
  });
}
