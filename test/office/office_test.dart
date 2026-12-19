import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:personal_agent_app/core/studio_roster.dart';
import 'package:personal_agent_app/office/office_layout.dart';
import 'package:personal_agent_app/office/office_screen.dart';
import 'package:personal_agent_app/office/office_snapshot.dart';
import 'package:personal_agent_app/services/agent_activity_hub.dart';
import 'package:personal_agent_app/widgets/agent_group/group_chat_coordinator.dart';

import 'test_support.dart';

/// All six statuses on six desks, fixed times, no mock flag.
OfficeSnapshot _allStatuses() => OfficeSnapshot(
      tasks: [
        TaskRecord(
          id: 'r1',
          groupId: 'g',
          agentId: 'u-qa',
          agentName: StudioRoster.qa.name,
          brief: 'review poster',
          state: TaskState.running,
          createdAt: DateTime(2026, 12, 19, 10),
          startedAt: DateTime(2026, 12, 19, 10),
        ),
      ],
      statusByKey: {
        'serve': AgentStatus.idle,
        'pm': AgentStatus.thinking,
        'food': AgentStatus.replied,
        'travel': AgentStatus.error,
        'fortune': AgentStatus.timeout,
        'tcas': AgentStatus.cancelled,
        'qa': AgentStatus.thinking,
        // dev, graphic, video: unknown
      },
    );

void main() {
  setUpAll(loadGoldenFonts);

  void phone(WidgetTester tester) {
    tester.view.physicalSize = const Size(400, 560);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
  }

  group('OfficeLayout', () {
    test('every roster member has a desk inside its zone, none overlap', () {
      final rects = <Rect>[];
      for (final spec in StudioRoster.all) {
        final o = OfficeLayout.slotOrigin(spec);
        final r = Rect.fromLTWH(o.dx, o.dy, OfficeLayout.slotW, OfficeLayout.slotH);
        final z = OfficeLayout.zoneOf(spec.group);
        expect(r.left, greaterThanOrEqualTo(z.x), reason: spec.key);
        expect(r.right, lessThanOrEqualTo(z.x + z.w), reason: spec.key);
        expect(r.bottom, lessThanOrEqualTo(z.y + OfficeLayout.zoneH), reason: spec.key);
        for (final other in rects) {
          expect(r.overlaps(other), isFalse, reason: spec.key);
        }
        rects.add(r);
      }
      expect(rects.length, 10);
      expect(rects.map((r) => r.bottom).reduce((a, b) => a > b ? a : b),
          lessThanOrEqualTo(OfficeLayout.height));
    });

    test('hitTest finds the desk under a point', () {
      const size = Size(400, 424);
      final f = OfficeLayout.fit(size);
      final o = OfficeLayout.slotOrigin(StudioRoster.travel);
      final p = Offset(
        f.offset.dx + (o.dx + 30) * f.scale,
        f.offset.dy + (o.dy + 30) * f.scale,
      );
      expect(OfficeLayout.hitTest(size, p), StudioRoster.travel);
      expect(OfficeLayout.hitTest(size, const Offset(1, 1)), isNull);
    });
  });

  group('OfficeScreen', () {
    testWidgets('empty hub shows the MOCK banner', (tester) async {
      phone(tester);
      await tester.pumpWidget(testApp(OfficeScreen(hub: AgentActivityHub())));
      await tester.pump();
      expect(find.textContaining('MOCK — sample data'), findsOneWidget);
    });

    testWidgets('real hub: no mock banner; tapping a desk opens its task', (tester) async {
      phone(tester);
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
      );
      await tester.pumpWidget(testApp(OfficeScreen(hub: hub), fonts: true));
      await tester.pump();
      await tester.pump();
      expect(find.textContaining('MOCK'), findsNothing);

      final box = tester.getRect(find.byType(OfficeView));
      final f = OfficeLayout.fit(box.size);
      final o = OfficeLayout.slotOrigin(StudioRoster.travel);
      await tester.tapAt(box.topLeft +
          Offset(f.offset.dx + (o.dx + 30) * f.scale, f.offset.dy + (o.dy + 30) * f.scale));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
      expect(find.text(StudioRoster.travel.name), findsOneWidget);
      expect(find.text('Running · plan a 3 day trip'), findsOneWidget);
      expect(find.text('Current task'), findsOneWidget);
    });
  });

  group('golden', () {
    testWidgets('office, all statuses, Thai', (tester) async {
      phone(tester);
      await tester.pumpWidget(testApp(
        Scaffold(
          body: OfficeView(
            snapshot: _allStatuses(),
            animate: false,
            fontFamily: 'TestLatin',
            fontFamilyFallback: const ['TestThai'],
          ),
        ),
        locale: const Locale('th'),
        fonts: true,
      ));
      await tester.pump();
      await tester.pump();
      await expectLater(
        find.byType(OfficeView),
        matchesGoldenFile('goldens/office_all_statuses_th.png'),
      );
    }, skip: !goldenFontsAvailable);

    testWidgets('office, mock data, English', (tester) async {
      phone(tester);
      await tester.pumpWidget(testApp(
        Scaffold(
          body: OfficeView(
            snapshot: OfficeSnapshot.mock(now: DateTime(2026, 12, 19, 10)),
            animate: false,
            fontFamily: 'TestLatin',
            fontFamilyFallback: const ['TestThai'],
          ),
        ),
        fonts: true,
      ));
      await tester.pump();
      await tester.pump();
      await expectLater(
        find.byType(OfficeView),
        matchesGoldenFile('goldens/office_mock_en.png'),
      );
    }, skip: !goldenFontsAvailable);
  });
}
