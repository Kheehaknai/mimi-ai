import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:personal_agent_app/core/studio_roster.dart';
import 'package:personal_agent_app/office/office_crowd.dart';
import 'package:personal_agent_app/office/office_snapshot.dart';
import 'package:personal_agent_app/office/office_strings.dart';
import 'package:personal_agent_app/office/office_tip.dart';
import 'package:personal_agent_app/office/task_monitor/task_monitor_screen.dart';
import 'package:personal_agent_app/services/agent_activity_hub.dart';
import 'package:personal_agent_app/widgets/agent_group/group_chat_coordinator.dart';
import 'package:personal_agent_app/widgets/agent_group/qa_flow.dart';

import 'test_support.dart';

/// A hub as the controller fills it: the coordinator is reported idle/replied
/// while a delegated task is still open (the case seen on the phone).
AgentActivityHub _hub({
  required AgentStatus serve,
  required void Function(AgentActivityHub) tasks,
}) {
  final h = AgentActivityHub();
  tasks(h);
  h.reportStatuses(
    groupId: 'g',
    coordinatorId: 'u-serve',
    statuses: {'u-serve': serve},
    agentNames: {'u-serve': StudioRoster.serve.name},
  );
  return h;
}

void _start(AgentActivityHub h, StudioAgentSpec who, String id,
    {int attempt = 1, String brief = 'do it', String? req}) {
  h.startTask(
    id: id,
    groupId: 'g',
    agentId: 'u-${who.key}',
    agentName: who.name,
    brief: brief,
    attempt: attempt,
    userRequest: req,
  );
}

void main() {
  setUpAll(loadGoldenFonts);

  group('coordinator waits for the team (real hub data)', () {
    test('open task of another agent: coordinator is working, not idle', () {
      for (final s in [AgentStatus.idle, AgentStatus.replied, AgentStatus.thinking]) {
        final snap = OfficeSnapshot.fromHub(_hub(
          serve: s,
          tasks: (h) => _start(h, StudioRoster.travel, 't1'),
        ));
        expect(snap.coordinatorWaiting, isTrue);
        expect(snap.statusByKey['serve'], AgentStatus.thinking, reason: '$s');
        expect(snap.reworkRound, 0);
      }
    });

    test('nothing open: idle stays idle, replied stays replied', () {
      final h = _hub(serve: AgentStatus.idle, tasks: (h) {
        _start(h, StudioRoster.travel, 't1');
        h.finishTask('t1', state: TaskState.done);
      });
      final snap = OfficeSnapshot.fromHub(h);
      expect(snap.coordinatorWaiting, isFalse);
      expect(snap.statusByKey['serve'], AgentStatus.idle);
    });

    test('errors of the coordinator itself are never hidden', () {
      final snap = OfficeSnapshot.fromHub(_hub(
        serve: AgentStatus.error,
        tasks: (h) => _start(h, StudioRoster.travel, 't1'),
      ));
      expect(snap.statusByKey['serve'], AgentStatus.error);
    });

    test('rework round comes from the real attempt numbers', () {
      // worker is on its 2nd attempt after QA sent it back once
      var snap = OfficeSnapshot.fromHub(_hub(
        serve: AgentStatus.thinking,
        tasks: (h) {
          _start(h, StudioRoster.travel, 'a1');
          h.finishTask('a1', state: TaskState.done);
          _start(h, StudioRoster.qa, 'q1');
          h.finishTask('q1', state: TaskState.done, verdict: QaVerdict.fail);
          _start(h, StudioRoster.travel, 'a2', attempt: 2);
        },
      ));
      expect(snap.reworkRound, 1);
      // QA then reviews the reworked work: still round 1
      snap = OfficeSnapshot.fromHub(_hub(
        serve: AgentStatus.thinking,
        tasks: (h) {
          _start(h, StudioRoster.travel, 'a1');
          h.finishTask('a1', state: TaskState.done);
          _start(h, StudioRoster.travel, 'a2', attempt: 2);
          h.finishTask('a2', state: TaskState.done);
          _start(h, StudioRoster.qa, 'q2');
        },
      ));
      expect(snap.reworkRound, 1);
    });

    test('tip: "waiting for the team · sent back #N" in Thai and English', () {
      final snap = OfficeSnapshot.fromHub(_hub(
        serve: AgentStatus.idle,
        tasks: (h) {
          _start(h, StudioRoster.travel, 'a1');
          h.finishTask('a1', state: TaskState.done);
          _start(h, StudioRoster.travel, 'a2', attempt: 2);
        },
      ));
      final c = OfficeCrowd(random: math.Random(1))..sync(snap);
      final th = officeTipText(
        s: OfficeStrings.thai(),
        snapshot: snap,
        spec: StudioRoster.serve,
        actor: c.actor('serve'),
      );
      expect(th, '${StudioRoster.serve.name}: รอทีม · ตีกลับครั้งที่ 1');
      final en = officeTipText(
        s: OfficeStrings.english(),
        snapshot: snap,
        spec: StudioRoster.serve,
        actor: c.actor('serve'),
      );
      expect(en, '${StudioRoster.serve.name}: waiting for the team · sent back #1');
    });

    test('the coordinator does not wander off while waiting', () {
      final snap = OfficeSnapshot.fromHub(_hub(
        serve: AgentStatus.idle,
        tasks: (h) => _start(h, StudioRoster.travel, 't1'),
      ));
      final c = OfficeCrowd(random: math.Random(2))..sync(snap);
      for (var t = 0.0; t < 120; t += 0.1) {
        c.update(0.1);
        // (a real delivery of the running task is allowed, a stroll is not)
        final a = c.actor('serve');
        expect(a.activity, isNull);
      }
    });

    testWidgets('Task Monitor chip says "รอทีม" for the coordinator', (tester) async {
      tester.view.physicalSize = const Size(440, 900);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final snap = OfficeSnapshot.fromHub(_hub(
        serve: AgentStatus.idle,
        tasks: (h) => _start(h, StudioRoster.travel, 't1'),
      ));
      await tester.pumpWidget(testApp(TaskMonitorView(snapshot: snap), locale: const Locale('th')));
      await tester.pump();
      expect(find.textContaining('${StudioRoster.serve.name} · รอทีม'), findsOneWidget);
      expect(find.textContaining('${StudioRoster.serve.name} · ว่าง'), findsNothing);
    });
  });

  group('task title for the user', () {
    test('English brief + known user request: shows the (shortened) request', () {
      final h = AgentActivityHub();
      _start(h, StudioRoster.travel, 't1',
          brief: 'Plan a 3 day trip to Chiang Mai with a budget',
          req: 'วางแผนเที่ยวเชียงใหม่ 3 วัน 2 คืน งบ 8000 บาท ขอที่พักด้วย และร้านอาหารเหนือแท้ๆ หลายร้าน');
      final t = h.tasks.single;
      expect(t.displayBrief.startsWith('วางแผนเที่ยวเชียงใหม่'), isTrue);
      expect(t.displayBrief.length, lessThanOrEqualTo(61));
    });

    test('Thai brief stays as is; no request: brief stays', () {
      final h = AgentActivityHub();
      _start(h, StudioRoster.travel, 't1', brief: 'วางแผนทริปเชียงใหม่', req: 'อะไรก็ได้');
      _start(h, StudioRoster.food, 't2', brief: 'Find food');
      expect(h.tasks[0].displayBrief, 'วางแผนทริปเชียงใหม่');
      expect(h.tasks[1].displayBrief, 'Find food');
    });

    testWidgets('Task Monitor card shows the Thai title, not the English brief', (tester) async {
      tester.view.physicalSize = const Size(440, 900);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final h = AgentActivityHub();
      _start(h, StudioRoster.travel, 't1', brief: 'Plan a trip', req: 'วางแผนเที่ยวภูเก็ต');
      await tester.pumpWidget(testApp(
        TaskMonitorView(snapshot: OfficeSnapshot.fromHub(h)),
        locale: const Locale('th'),
      ));
      await tester.pump();
      expect(find.text('วางแผนเที่ยวภูเก็ต'), findsOneWidget);
      expect(find.text('Plan a trip'), findsNothing);
    });
  });
}
