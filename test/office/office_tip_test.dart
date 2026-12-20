import 'dart:math' as math;

import 'package:flame/game.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:personal_agent_app/core/studio_roster.dart';
import 'package:personal_agent_app/l10n/app_localizations.dart';
import 'package:personal_agent_app/office/office_crowd.dart';
import 'package:personal_agent_app/office/office_game.dart';
import 'package:personal_agent_app/office/office_layout.dart';
import 'package:personal_agent_app/office/office_screen.dart';
import 'package:personal_agent_app/office/office_snapshot.dart';
import 'package:personal_agent_app/office/office_strings.dart';
import 'package:personal_agent_app/office/office_tip.dart';
import 'package:personal_agent_app/services/agent_activity_hub.dart';
import 'package:personal_agent_app/widgets/agent_group/group_chat_coordinator.dart';

import 'test_support.dart';

OfficeSnapshot _workingTravel() {
  final hub = AgentActivityHub()
    ..startTask(
      id: 't1',
      groupId: 'g',
      agentId: 'u-travel',
      agentName: StudioRoster.travel.name,
      brief: 'plan a 3 day trip',
    );
  hub.reportStatuses(
    groupId: 'g',
    coordinatorId: null,
    statuses: {'u-travel': AgentStatus.thinking},
    agentNames: {'u-travel': StudioRoster.travel.name},
  );
  return OfficeSnapshot.fromHub(hub);
}

void main() {
  setUpAll(loadGoldenFonts);
  const noTasks = OfficeSnapshot(tasks: [], statusByKey: {});

  group('tip text', () {
    test('real running task: name + task from the hub (Thai and English)', () {
      final c = OfficeCrowd(random: math.Random(1))..sync(_workingTravel());
      final th = officeTipText(
        s: OfficeStrings.thai(),
        snapshot: _workingTravel(),
        spec: StudioRoster.travel,
        actor: c.actor('travel'),
      );
      expect(th, '${StudioRoster.travel.name}: กำลังทำ plan a 3 day trip');
      final en = officeTipText(
        s: OfficeStrings.english(),
        snapshot: _workingTravel(),
        spec: StudioRoster.travel,
        actor: c.actor('travel'),
      );
      expect(en, '${StudioRoster.travel.name}: working on plan a 3 day trip');
    });

    test('no work: "idle" + what the decoration is doing, never claims work', () {
      final c = OfficeCrowd(random: math.Random(1))..sync(noTasks);
      final t = officeTipText(
        s: OfficeStrings.thai(),
        snapshot: noTasks,
        spec: StudioRoster.fortune,
        actor: c.actor('fortune'),
      );
      expect(t, '${StudioRoster.fortune.name}: ว่าง · นั่งพักที่โต๊ะ');
      expect(t.contains('กำลังทำ'), isFalse);
    });

    test('sample data is labelled as sample', () {
      final snap = OfficeSnapshot.mock(now: DateTime(2026, 12, 19, 10));
      final c = OfficeCrowd(random: math.Random(1))..sync(snap);
      final t = officeTipText(
        s: OfficeStrings.thai(),
        snapshot: snap,
        spec: StudioRoster.fortune,
        actor: c.actor('fortune'),
      );
      expect(t.startsWith('จำลอง · '), isTrue);
    });

    test('every activity the decoration can show has a label in both languages', () {
      final c = OfficeCrowd(random: math.Random(3))..sync(noTasks);
      final seen = <String>{};
      for (var t = 0.0; t < 400; t += 0.1) {
        c.update(0.1);
        for (final a in c.actors) {
          seen.add(officeActivityLabel(OfficeStrings.thai(), a));
          expect(officeActivityLabel(OfficeStrings.english(), a), isNotEmpty);
        }
      }
      expect(seen.length, greaterThanOrEqualTo(4));
    });
  });

  group('press and hold / hover', () {
    Future<OfficeGame> pump(WidgetTester tester, OfficeSnapshot snap, {bool fonts = false}) async {
      tester.view.physicalSize = const Size(400, 480);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(testApp(
        Scaffold(body: OfficeView(snapshot: snap, animate: false)),
        fonts: fonts,
      ));
      await tester.pump();
      await tester.pump();
      return tester.widget<GameWidget<OfficeGame>>(find.byType(GameWidget<OfficeGame>)).game!;
    }

    Offset seatPoint(WidgetTester tester, String key) {
      final box = tester.getRect(find.byType(OfficeView));
      final vp = OfficeViewport.fit(box.size);
      final seat = OfficeLayout.seatOf(key);
      return box.topLeft +
          vp.toScreen(Offset(
            seat.sitFeet.dx,
            seat.sitFeet.dy - seat.sizePx * 0.5,
          ));
    }

    testWidgets('long press shows the tip for that agent, release hides it after ~2.5 s',
        (tester) async {
      final game = await pump(tester, noTasks);
      final at = seatPoint(tester, 'travel');
      final g = await tester.startGesture(at);
      await tester.pump(const Duration(milliseconds: 700));
      expect(game.tipKey, 'travel');
      await g.up();
      await tester.pump(const Duration(seconds: 1));
      expect(game.tipKey, 'travel'); // still there a moment
      await tester.pump(const Duration(seconds: 2));
      expect(game.tipKey, isNull);
    });

    testWidgets('a short tap still opens the details and shows no tip', (tester) async {
      final game = await pump(tester, noTasks);
      await tester.tapAt(seatPoint(tester, 'travel'));
      await tester.pump(const Duration(milliseconds: 400));
      expect(find.text(StudioRoster.travel.name), findsOneWidget);
      expect(game.tipKey, isNull);
    });

    testWidgets('mouse hover shows the tip where the platform sends hover', (tester) async {
      final game = await pump(tester, noTasks);
      final m = await tester.createGesture(kind: PointerDeviceKind.mouse);
      await m.addPointer(location: Offset.zero);
      addTearDown(m.removePointer);
      await m.moveTo(seatPoint(tester, 'dev'));
      await tester.pump();
      expect(game.tipKey, 'dev');
      await m.moveTo(seatPoint(tester, 'qa')); // only one at a time
      await tester.pump();
      expect(game.tipKey, 'qa');
      await m.moveTo(const Offset(2, 2));
      await tester.pump(const Duration(seconds: 3));
      expect(game.tipKey, isNull);
    });

    testWidgets('pinch zoom still works after the change', (tester) async {
      final game = await pump(tester, noTasks);
      final c = tester.getCenter(find.byType(OfficeView));
      final a = await tester.startGesture(c - const Offset(20, 0));
      final b = await tester.startGesture(c + const Offset(20, 0));
      await a.moveBy(const Offset(-60, 0));
      await b.moveBy(const Offset(60, 0));
      await a.up();
      await b.up();
      await tester.pump();
      expect(game.viewZoom, greaterThan(1.5));
      expect(game.tipKey, isNull);
    });
  });

  group('golden', () {
    Future<void> pumpTip(
      WidgetTester tester,
      OfficeSnapshot snap,
      String agent, {
      Locale locale = const Locale('th'),
    }) async {
      tester.view.physicalSize = const Size(400, 480);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final bg = await tester.runAsync(loadOfficeBg);
      final characters = await tester.runAsync(loadCharacterPainter);
      await tester.pumpWidget(testApp(
        Scaffold(
          body: OfficeView(
            snapshot: snap,
            controlsBottom: 80,
            animate: false,
            background: bg,
            characters: characters,
            fontFamily: 'TestLatin',
            fontFamilyFallback: const ['TestThai'],
          ),
          floatingActionButton: FloatingActionButton.extended(
            onPressed: () {},
            icon: const Icon(Icons.forum_outlined),
            label: Text(lookupAppLocalizations(locale).officeCommandTeam),
          ),
        ),
        locale: locale,
        fonts: true,
      ));
      await tester.pump();
      await tester.pump();
      final box = tester.getRect(find.byType(OfficeView));
      final vp = OfficeViewport.fit(box.size);
      final seat = OfficeLayout.seatOf(agent);
      final at = box.topLeft +
          vp.toScreen(Offset(seat.sitFeet.dx, seat.sitFeet.dy - seat.sizePx * 0.5));
      final g = await tester.startGesture(at);
      await tester.pump(const Duration(milliseconds: 700));
      addTearDown(() => g.up());
    }

    testWidgets('tip: real running task (Thai)', (tester) async {
      await pumpTip(tester, _workingTravel(), 'travel');
      await expectLater(
        find.byType(Scaffold),
        matchesGoldenFile('goldens/office_tip_working_th.png'),
      );
    }, skip: !goldenFontsAvailable);

    testWidgets('tip: idle, English', (tester) async {
      await pumpTip(tester, noTasks, 'dev', locale: const Locale('en'));
      await expectLater(
        find.byType(Scaffold),
        matchesGoldenFile('goldens/office_tip_idle_en.png'),
      );
    }, skip: !goldenFontsAvailable);

    testWidgets('tip: agent in the bottom-right corner stays clear of the buttons',
        (tester) async {
      await pumpTip(tester, noTasks, 'video');
      await expectLater(
        find.byType(Scaffold),
        matchesGoldenFile('goldens/office_tip_corner_th.png'),
      );
    }, skip: !goldenFontsAvailable);
  });
}
