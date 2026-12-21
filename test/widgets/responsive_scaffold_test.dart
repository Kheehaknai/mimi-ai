import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:personal_agent_app/core/agent_colors.dart';
import 'package:personal_agent_app/l10n/app_localizations.dart';
import 'package:personal_agent_app/screens/main_shell.dart';
import 'package:personal_agent_app/widgets/responsive_scaffold.dart';

class _Counter extends StatefulWidget {
  const _Counter();
  @override
  State<_Counter> createState() => _CounterState();
}

class _CounterState extends State<_Counter> {
  int n = 0;
  @override
  Widget build(BuildContext context) => GestureDetector(
        key: const ValueKey('counter'),
        onTap: () => setState(() => n++),
        child: SizedBox.expand(child: Text('N=$n')),
      );
}

Widget _app({Locale locale = const Locale('th')}) => MaterialApp(
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      locale: locale,
      theme: ThemeData(extensions: [AgentColors.light()]),
      home: MainShell(
        initialTab: MainTab.chat,
        officeBuilder: (_) => const Text('OFFICE_BODY'),
        teamTasksBuilder: (_) => const Text('TASKS_BODY'),
        chatBuilder: (_) => const _Counter(),
      ),
    );

void _size(WidgetTester t, double w, double h) {
  t.view.physicalSize = Size(w, h);
  t.view.devicePixelRatio = 1;
  addTearDown(t.view.reset);
}

void main() {
  test('breakpoints: <600 compact, 600–840 medium, >840 expanded', () {
    expect(screenClassOf(360), ScreenClass.compact);
    expect(screenClassOf(599.9), ScreenClass.compact);
    expect(screenClassOf(600), ScreenClass.medium);
    expect(screenClassOf(840), ScreenClass.medium);
    expect(screenClassOf(841), ScreenClass.expanded);
  });

  testWidgets('360x800 phone: bottom bar, no rail, body fills the width', (t) async {
    _size(t, 360, 800);
    await t.pumpWidget(_app());
    expect(find.byType(NavigationRail), findsNothing);
    expect(find.byType(MainShellNavBar), findsOneWidget);
    expect(t.getSize(find.byKey(const ValueKey('counter'))).width, 360);
    expect(tester(t).bodyHeightFitsAboveBar, isTrue);
  });

  testWidgets('700x1000 tablet: rail instead of the bottom bar, full-width body', (t) async {
    _size(t, 700, 1000);
    await t.pumpWidget(_app());
    expect(find.byType(NavigationRail), findsOneWidget);
    expect(find.byType(MainShellNavBar), findsNothing);
    final w = t.getSize(find.byKey(const ValueKey('counter'))).width;
    expect(w, lessThanOrEqualTo(700 - 70));
    expect(w, greaterThan(500));
    // rail still switches tabs (same keys as the bottom bar)
    await t.tap(find.byKey(const ValueKey('tab_teamTasks')));
    await t.pump();
    expect(find.text('TASKS_BODY'), findsOneWidget);
    expect(find.text(lookupAppLocalizations(const Locale('th')).tabOffice), findsOneWidget);
  });

  testWidgets('1200x800 desktop: rail + chat limited to 720 and centered', (t) async {
    _size(t, 1200, 800);
    await t.pumpWidget(_app());
    expect(find.byType(NavigationRail), findsOneWidget);
    final r = t.getRect(find.byKey(const ValueKey('counter')));
    expect(r.width, 720);
    final railW = t.getSize(find.byType(NavigationRail)).width;
    final free = 1200 - railW - 1; // rail + divider
    expect(r.left, closeTo(railW + 1 + (free - 720) / 2, 1));
  });

  testWidgets('office page fills the frame at 1200x800 (not limited)', (t) async {
    _size(t, 1200, 800);
    await t.pumpWidget(MaterialApp(
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      locale: const Locale('th'),
      theme: ThemeData(extensions: [AgentColors.light()]),
      home: MainShell(
        initialTab: MainTab.office,
        officeBuilder: (_) => const SizedBox.expand(key: ValueKey('office-fill')),
        chatBuilder: (_) => const SizedBox(),
        teamTasksBuilder: (_) => const SizedBox(),
      ),
    ));
    final s = t.getSize(find.byKey(const ValueKey('office-fill')));
    expect(s.width, greaterThan(1000));
  });

  testWidgets('resizing (rotate / fold / unfold) keeps the tab state', (t) async {
    _size(t, 360, 800);
    await t.pumpWidget(_app());
    await t.tap(find.byKey(const ValueKey('counter')));
    await t.tap(find.byKey(const ValueKey('counter')));
    await t.pump();
    expect(find.text('N=2'), findsOneWidget);

    t.view.physicalSize = const Size(700, 1000); // unfold
    await t.pump();
    expect(find.byType(NavigationRail), findsOneWidget);
    expect(find.text('N=2'), findsOneWidget);

    t.view.physicalSize = const Size(1200, 800); // wide window
    await t.pump();
    expect(find.text('N=2'), findsOneWidget);

    t.view.physicalSize = const Size(360, 800); // fold again
    await t.pump();
    expect(find.byType(NavigationRail), findsNothing);
    expect(find.text('N=2'), findsOneWidget);
    expect(t.takeException(), isNull);
  });

  testWidgets('English labels on the rail', (t) async {
    _size(t, 700, 1000);
    await t.pumpWidget(_app(locale: const Locale('en')));
    final en = lookupAppLocalizations(const Locale('en'));
    expect(find.text(en.tabOffice), findsOneWidget);
    expect(find.text(en.tabChat), findsOneWidget);
  });
}

// tiny helper to keep the phone test readable
_Probe tester(WidgetTester t) => _Probe(t);

class _Probe {
  final WidgetTester t;
  _Probe(this.t);
  bool get bodyHeightFitsAboveBar {
    final body = t.getRect(find.byKey(const ValueKey('counter')));
    final bar = t.getRect(find.byType(MainShellNavBar));
    return body.bottom <= bar.top + 0.5;
  }
}
