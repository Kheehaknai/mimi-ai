import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:personal_agent_app/core/studio_roster.dart';
import 'package:personal_agent_app/office/office_snapshot.dart';
import 'package:personal_agent_app/office/task_monitor/task_monitor_screen.dart';
import 'package:personal_agent_app/services/agent_activity_hub.dart';
import 'package:personal_agent_app/widgets/agent_group/group_chat_coordinator.dart';
import 'package:personal_agent_app/widgets/agent_group/qa_flow.dart' show QaVerdict;

import 'test_support.dart';

AgentActivityHub _realHub() {
  final hub = AgentActivityHub();
  hub.startTask(
    id: 't1',
    groupId: 'g',
    agentId: 'u-travel',
    agentName: StudioRoster.travel.name,
    brief: 'plan a 3 day trip',
  );
  hub.finishTask('t1', state: TaskState.done, result: 'day 1 temple');
  hub.startTask(
    id: 't2',
    groupId: 'g',
    agentId: 'u-graphic',
    agentName: StudioRoster.graphic.name,
    brief: 'poster for the trip',
  );
  hub.finishTask('t2', state: TaskState.error, result: 'tool unavailable');
  hub.startTask(
    id: 't3',
    groupId: 'g',
    agentId: 'u-qa',
    agentName: StudioRoster.qa.name,
    brief: 'review poster',
  );
  hub.reportStatuses(
    groupId: 'g',
    coordinatorId: 'u-serve',
    statuses: {
      'u-serve': AgentStatus.idle,
      'u-travel': AgentStatus.replied,
      'u-graphic': AgentStatus.error,
      'u-qa': AgentStatus.thinking,
      'u-unknown': AgentStatus.timeout,
    },
  );
  return hub;
}

/// Same shape as [_realHub] but with fixed times so the golden is stable.
OfficeSnapshot _fixedRealSnapshot() {
  final t0 = DateTime(2026, 12, 19, 10, 0, 0);
  TaskRecord task(String id, StudioAgentSpec who, String brief, TaskState st,
      int startSec, int? tookSec, String? result) {
    final s = t0.add(Duration(seconds: startSec));
    return TaskRecord(
      id: id,
      groupId: 'g',
      agentId: 'u-${who.key}',
      agentName: who.name,
      brief: brief,
      state: st,
      createdAt: s,
      startedAt: s,
      finishedAt: tookSec == null ? null : s.add(Duration(seconds: tookSec)),
      resultPreview: result,
      requests: tookSec == null ? null : 2,
    );
  }

  return OfficeSnapshot(
    tasks: [
      task('t1', StudioRoster.travel, 'plan a 3 day trip', TaskState.done, 0, 38, 'day 1 temple'),
      task('t2', StudioRoster.graphic, 'poster for the trip', TaskState.error, 40, 21, 'tool unavailable'),
      task('t3', StudioRoster.qa, 'review poster', TaskState.running, 65, null, null),
    ],
    statusByKey: {
      'serve': AgentStatus.idle,
      'travel': AgentStatus.replied,
      'graphic': AgentStatus.error,
      'qa': AgentStatus.thinking,
    },
  );
}

void main() {
  setUpAll(loadGoldenFonts);

  void phone(WidgetTester tester) {
    tester.view.physicalSize = const Size(440, 1500);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
  }

  group('OfficeSnapshot.fromHub', () {
    test('uses hub.agentNames so agents without tasks are not unknown', () {
      final hub = AgentActivityHub()
        ..reportStatuses(
          groupId: 'g',
          coordinatorId: 'u-serve',
          statuses: {
            'u-serve': AgentStatus.idle,
            'u-food': AgentStatus.idle,
            'u-dev': AgentStatus.timeout,
            'u-stranger': AgentStatus.thinking,
          },
          agentNames: {
            'u-serve': StudioRoster.serve.name,
            'u-food': StudioRoster.food.name,
            'u-dev': StudioRoster.dev.name,
            'u-stranger': 'not in the roster',
          },
        );
      final snap = OfficeSnapshot.fromHub(hub);
      expect(snap.tasks, isEmpty);
      expect(snap.statusByKey, {
        'serve': AgentStatus.idle,
        'food': AgentStatus.idle,
        'dev': AgentStatus.timeout,
      });
    });

    test('maps uuid statuses to roster keys through tasks and coordinator', () {
      final snap = OfficeSnapshot.fromHub(_realHub());
      expect(snap.isMock, isFalse);
      // QA is still running, so the coordinator waits for the team (it is
      // reported idle by the controller in this fixture) — not idle.
      expect(snap.coordinatorWaiting, isTrue);
      expect(snap.statusByKey['serve'], AgentStatus.thinking);
      expect(snap.statusByKey['travel'], AgentStatus.replied);
      expect(snap.statusByKey['graphic'], AgentStatus.error);
      expect(snap.statusByKey['qa'], AgentStatus.thinking);
      // no agentNames reported, uuid never in a task, not the coordinator
      // -> still unknown (fallback path)
      expect(snap.statusByKey.length, 4);
      expect(snap.tasks.length, 3);
    });

    test('mock snapshot is flagged', () {
      expect(OfficeSnapshot.mock().isMock, isTrue);
    });
  });

  group('plain text and QA verdict', () {
    test('plainText drops Markdown markers', () {
      expect(plainText('**วัน 1** ไปวัด\n## หัวข้อ\n- ข้อ a\n`code` [ลิงก์](http://x)'),
          'วัน 1 ไปวัด\nหัวข้อ\n• ข้อ a\ncode ลิงก์');
    });

    testWidgets('QA card shows pass/fail pill, plain result and rework label', (tester) async {
      phone(tester);
      final t0 = DateTime(2026, 12, 20, 10);
      TaskRecord qa(String id, QaVerdict? v, int attempt) => TaskRecord(
            id: id,
            groupId: 'g',
            agentId: 'u-qa',
            agentName: StudioRoster.qa.name,
            brief: 'review $id',
            state: TaskState.done,
            createdAt: t0,
            startedAt: t0,
            finishedAt: t0.add(const Duration(seconds: 9)),
            resultPreview: '**ผล:** ตรวจแล้ว',
            verdict: v,
            attempt: attempt,
          );
      await tester.pumpWidget(testApp(
        Scaffold(
          body: TaskMonitorView(
            snapshot: OfficeSnapshot(
              tasks: [qa('a', QaVerdict.pass, 1), qa('b', QaVerdict.fail, 2), qa('c', null, 1)],
              statusByKey: const {},
            ),
          ),
        ),
        locale: const Locale('th'),
      ));
      expect(find.text('QA ผ่าน'), findsOneWidget);
      expect(find.text('QA ไม่ผ่าน'), findsOneWidget);
      expect(find.text('ถูกตีกลับ แก้ครั้งที่ 1'), findsOneWidget);
      expect(find.textContaining('**'), findsNothing);
      expect(find.textContaining('ผล: ตรวจแล้ว'), findsNWidgets(3));
    });
  });

  group('TaskMonitorScreen', () {
    testWidgets('empty hub shows the MOCK banner and a badge on each row', (tester) async {
      phone(tester);
      await tester.pumpWidget(testApp(TaskMonitorScreen(hub: AgentActivityHub(), showMockWhenEmpty: true)));
      expect(find.textContaining('MOCK — sample data'), findsOneWidget);
      expect(find.text('MOCK'), findsNWidgets(3));
    });

    testWidgets('empty hub (default) shows a Thai empty state, no fake tasks', (tester) async {
      phone(tester);
      await tester.pumpWidget(testApp(
        TaskMonitorScreen(hub: AgentActivityHub()),
        locale: const Locale('th'),
      ));
      expect(find.text('ยังไม่มีงานที่มอบหมาย'), findsOneWidget);
      expect(find.textContaining('จำลอง'), findsNothing);
      expect(find.textContaining('MOCK'), findsNothing);
      expect(find.byType(Card), findsNothing);
    });

    testWidgets('all task states show the right Thai label', (tester) async {
      phone(tester);
      final hub = AgentActivityHub();
      final states = TaskState.values;
      for (var i = 0; i < states.length; i++) {
        hub.startTask(
          id: 'x$i',
          groupId: 'g',
          agentId: 'u-dev',
          agentName: StudioRoster.dev.name,
          brief: 'งาน $i',
        );
        if (states[i] != TaskState.running) {
          hub.finishTask('x$i', state: states[i] == TaskState.queued ? TaskState.done : states[i], result: 'r$i');
        }
      }
      await tester.pumpWidget(testApp(TaskMonitorScreen(hub: hub), locale: const Locale('th')));
      for (final label in ['กำลังทำ', 'เสร็จ', 'ผิดพลาด', 'หมดเวลา', 'ถูกยกเลิก']) {
        expect(find.text(label), findsWidgets, reason: label);
      }
    });

    testWidgets('Thai locale shows the Thai mock banner', (tester) async {
      phone(tester);
      await tester.pumpWidget(testApp(
        TaskMonitorScreen(hub: AgentActivityHub(), showMockWhenEmpty: true),
        locale: const Locale('th'),
      ));
      expect(find.textContaining('จำลอง — ข้อมูลตัวอย่าง'), findsOneWidget);
    });

    testWidgets('real tasks: no mock banner, shows state, brief, error result', (tester) async {
      phone(tester);
      await tester.pumpWidget(testApp(TaskMonitorScreen(hub: _realHub())));
      expect(find.textContaining('MOCK'), findsNothing);
      expect(find.text('plan a 3 day trip'), findsOneWidget);
      expect(find.text('Done'), findsOneWidget);
      expect(find.text('Running'), findsOneWidget);
      expect(find.textContaining('Error: tool unavailable'), findsOneWidget);
      expect(find.textContaining('Result: day 1 temple'), findsOneWidget);
      expect(find.textContaining('${StudioRoster.food.name} · Unknown'), findsOneWidget);
    });

    testWidgets('updates when the hub changes', (tester) async {
      phone(tester);
      final hub = _realHub();
      await tester.pumpWidget(testApp(TaskMonitorScreen(hub: hub)));
      expect(find.text('Running'), findsOneWidget);
      hub.finishTask('t3', state: TaskState.cancelled);
      await tester.pump();
      expect(find.text('Running'), findsNothing);
      expect(find.text('Cancelled'), findsOneWidget);
    });
  });

  group('golden', () {
    testWidgets('task monitor, empty state, Thai', (tester) async {
      phone(tester);
      await tester.pumpWidget(testApp(
        Scaffold(body: TaskMonitorView(snapshot: OfficeSnapshot(tasks: const [], statusByKey: const {}))),
        locale: const Locale('th'),
        fonts: true,
      ));
      await expectLater(
        find.byType(TaskMonitorView),
        matchesGoldenFile('goldens/task_monitor_empty_th.png'),
      );
    }, skip: !goldenFontsAvailable);

    testWidgets('task monitor, mock data, Thai', (tester) async {
      phone(tester);
      await tester.pumpWidget(testApp(
        Scaffold(
          body: TaskMonitorView(
            snapshot: OfficeSnapshot.mock(now: DateTime(2026, 12, 19, 10, 0, 0)),
          ),
        ),
        locale: const Locale('th'),
        fonts: true,
      ));
      await expectLater(
        find.byType(TaskMonitorView),
        matchesGoldenFile('goldens/task_monitor_mock_th.png'),
      );
    }, skip: !goldenFontsAvailable);

    testWidgets('task monitor, real hub, English', (tester) async {
      phone(tester);
      await tester.pumpWidget(testApp(
        Scaffold(body: TaskMonitorView(snapshot: _fixedRealSnapshot())),
        fonts: true,
      ));
      await expectLater(
        find.byType(TaskMonitorView),
        matchesGoldenFile('goldens/task_monitor_real_en.png'),
      );
    }, skip: !goldenFontsAvailable);
  });
}
