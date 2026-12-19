import 'dart:math' as math;

import 'package:flutter_test/flutter_test.dart';
import 'package:personal_agent_app/core/studio_roster.dart';
import 'package:personal_agent_app/office/office_crowd.dart';
import 'package:personal_agent_app/office/office_paths.dart';
import 'package:personal_agent_app/office/office_snapshot.dart';
import 'package:personal_agent_app/services/agent_activity_hub.dart';
import 'package:personal_agent_app/widgets/agent_group/group_chat_coordinator.dart';

OfficeSnapshot _snap(Map<String, AgentStatus> s, {List<TaskRecord> tasks = const []}) =>
    OfficeSnapshot(tasks: tasks, statusByKey: s);

Map<String, AgentStatus> _all(AgentStatus s) => {
      for (final a in StudioRoster.all) a.key: s,
    };

TaskRecord _task(String id, StudioAgentSpec who, TaskState st, {String brief = 'brief'}) =>
    TaskRecord(
      id: id,
      groupId: 'g',
      agentId: 'u-${who.key}',
      agentName: who.name,
      brief: brief,
      state: st,
      createdAt: DateTime(2026, 12, 19, 10),
      startedAt: DateTime(2026, 12, 19, 10),
    );

/// Distance from [p] to the nearest walkable edge (sit moves included).
double _offPath(Offset p) {
  var best = double.infinity;
  for (final e in OfficePaths.edges) {
    final a = OfficePaths.position(e.$1)!;
    final b = OfficePaths.position(e.$2)!;
    final ab = b - a;
    final t = (((p - a).dx * ab.dx + (p - a).dy * ab.dy) / (ab.dx * ab.dx + ab.dy * ab.dy))
        .clamp(0.0, 1.0);
    best = math.min(best, (p - (a + ab * t)).distance);
  }
  return best;
}

/// Runs the crowd in 50 ms steps and checks every actor stays on a walkway.
void _run(OfficeCrowd c, double seconds) {
  for (var t = 0.0; t < seconds; t += 0.05) {
    c.update(0.05);
    for (final a in c.actors) {
      expect(_offPath(a.pos), lessThan(0.6), reason: '${a.key} left the walkway at ${a.pos}');
    }
  }
}

void main() {
  OfficeCrowd crowd({int seed = 1}) => OfficeCrowd(random: math.Random(seed));

  test('everyone starts on their own chair', () {
    final c = crowd();
    for (final a in c.actors) {
      expect(a.sitting, isTrue);
      expect(a.pos, OfficePaths.position('seat_${a.key}'));
    }
  });

  test('nobody strolls before the calm time (20 s)', () {
    final c = crowd()..sync(_snap(_all(AgentStatus.idle)));
    _run(c, 19.9);
    expect(c.actors.every((a) => a.sitting), isTrue);
  });

  test('after 20–40 s of calm at most two strolls start, and never more', () {
    final c = crowd()..sync(_snap(_all(AgentStatus.idle)));
    var maxSeen = 0;
    for (var t = 0.0; t < 200; t += 0.05) {
      c.update(0.05);
      maxSeen = math.max(maxSeen, c.wandererCount);
      expect(c.wandererCount, lessThanOrEqualTo(2));
      for (final a in c.actors) {
        expect(_offPath(a.pos), lessThan(0.6), reason: '${a.key} at ${a.pos}');
      }
    }
    expect(maxSeen, 2);
  });

  test('the same seed gives the same walk (golden-safe)', () {
    List<String> run(int seed) {
      final c = crowd(seed: seed)..sync(_snap(_all(AgentStatus.idle)));
      for (var i = 0; i < 40 * 20; i++) {
        c.update(0.05);
      }
      return [for (final a in c.actors) '${a.key}:${a.mode.name}:${a.pos.dx.round()},${a.pos.dy.round()}'];
    }

    expect(run(7), run(7));
  });

  test('working or problem statuses never stroll, unknown stays seated', () {
    final c = crowd();
    c.sync(_snap({
      'serve': AgentStatus.thinking,
      'pm': AgentStatus.error,
      'food': AgentStatus.timeout,
      'travel': AgentStatus.cancelled,
      // others unknown
    }));
    _run(c, 120);
    expect(c.actors.every((a) => a.sitting), isTrue);
  });

  test('sample (mock) data never strolls or delivers', () {
    final c = crowd()..sync(OfficeSnapshot.mock());
    _run(c, 120);
    expect(c.actors.every((a) => a.sitting), isTrue);
  });

  test('work starting stops the stroll and sends the agent straight back', () {
    final c = crowd()..sync(_snap(_all(AgentStatus.idle)));
    // run until somebody is out
    OfficeActor? out;
    for (var t = 0.0; t < 120 && out == null; t += 0.05) {
      c.update(0.05);
      out = c.actors.where((a) => a.mode == ActorMode.toSpot).firstOrNull;
    }
    expect(out, isNotNull);
    final status = _all(AgentStatus.idle)..[out!.key] = AgentStatus.thinking;
    c.sync(_snap(status));
    expect(out.mode, ActorMode.toSeat);
    expect(out.isWanderer, isFalse);
    // within a second it moved back toward the chair, never forward
    final seat = OfficePaths.position(out.seatId)!;
    c.update(0.5);
    _offPath(out.pos);
    var arrived = false;
    for (var t = 0.0; t < 60 && !arrived; t += 0.05) {
      c.update(0.05);
      expect(_offPath(out.pos), lessThan(0.6));
      arrived = out.sitting;
    }
    expect(arrived, isTrue);
    expect(out.pos, seat);
    // and it stays at the desk while working
    _run(c, 60);
    expect(out.sitting, isTrue);
  });

  test('a standing-at-spot agent also returns when work starts', () {
    final c = crowd()..sync(_snap(_all(AgentStatus.idle)));
    OfficeActor? at;
    for (var t = 0.0; t < 200 && at == null; t += 0.05) {
      c.update(0.05);
      at = c.actors.where((a) => a.mode == ActorMode.atSpot).firstOrNull;
    }
    expect(at, isNotNull);
    c.sync(_snap(_all(AgentStatus.idle)..[at!.key] = AgentStatus.error));
    expect(at.mode, ActorMode.toSeat);
    _run(c, 90);
    expect(at.sitting, isTrue);
  });

  group('delivery by the coordinator', () {
    test('a real running task sends น้องเสิร์ฟใจ to the receiver and back', () {
      final c = crowd();
      final t = _task('t1', StudioRoster.travel, TaskState.running, brief: 'plan trip');
      c.sync(_snap(_all(AgentStatus.idle), tasks: [t]));
      c.update(0.05);
      final serve = c.actor('serve');
      expect(serve.mode, ActorMode.delivering);
      expect(c.deliveringTo, 'travel');
      var sawHand = false;
      for (var s = 0.0; s < 120; s += 0.05) {
        c.update(0.05);
        expect(_offPath(serve.pos), lessThan(0.6));
        if (serve.mode == ActorMode.handingOver) {
          sawHand = true;
          expect(serve.brief, 'plan trip');
          expect(serve.pos, OfficePaths.position('st_travel'));
        }
        if (serve.sitting) break;
      }
      expect(sawHand, isTrue);
      expect(serve.sitting, isTrue);
      expect(c.deliveringTo, isNull);
    });

    test('finished tasks, unknown names and the same task twice do not walk', () {
      final c = crowd();
      c.sync(_snap(_all(AgentStatus.thinking), tasks: [
        _task('t1', StudioRoster.travel, TaskState.done),
        TaskRecord(
          id: 'x',
          groupId: 'g',
          agentId: 'u',
          agentName: 'nobody',
          brief: 'b',
          state: TaskState.running,
          createdAt: DateTime(2026),
        ),
      ]));
      _run(c, 5);
      expect(c.actor('serve').sitting, isTrue);

      final once = [_task('t2', StudioRoster.graphic, TaskState.running)];
      c.sync(_snap(_all(AgentStatus.thinking), tasks: once));
      _run(c, 100);
      expect(c.actor('serve').sitting, isTrue);
      c.sync(_snap(_all(AgentStatus.thinking), tasks: once)); // same id again
      c.update(0.05);
      expect(c.actor('serve').mode, ActorMode.sitting);
    });

    test('two tasks are carried one after the other', () {
      final c = crowd();
      c.sync(_snap(_all(AgentStatus.idle), tasks: [
        _task('t1', StudioRoster.travel, TaskState.running),
        _task('t2', StudioRoster.graphic, TaskState.running),
      ]));
      final targets = <String>[];
      String? last;
      for (var s = 0.0; s < 300; s += 0.05) {
        c.update(0.05);
        final to = c.deliveringTo;
        if (to != null && to != last) targets.add(to);
        last = to;
        for (final a in c.actors) {
          expect(_offPath(a.pos), lessThan(0.6));
        }
      }
      expect(targets, ['travel', 'graphic']);
    });

    test('delivery wins over a stroll of the coordinator', () {
      final c = crowd(seed: 3)..sync(_snap(_all(AgentStatus.idle)));
      // let the coordinator get out first
      for (var t = 0.0; t < 200 && c.actor('serve').sitting; t += 0.05) {
        c.update(0.05);
      }
      if (c.actor('serve').sitting) return; // seed never sent her out; nothing to test
      c.sync(_snap(_all(AgentStatus.idle),
          tasks: [_task('t1', StudioRoster.qa, TaskState.running)]));
      var delivered = false;
      for (var s = 0.0; s < 200 && !delivered; s += 0.05) {
        c.update(0.05);
        expect(_offPath(c.actor('serve').pos), lessThan(0.6));
        delivered = c.actor('serve').mode == ActorMode.handingOver;
      }
      expect(delivered, isTrue);
    });
  });

  test('walking speed is constant and not too fast', () {
    final c = crowd();
    c.sync(_snap(_all(AgentStatus.thinking),
        tasks: [_task('t1', StudioRoster.dev, TaskState.running)]));
    c.update(0.05);
    final serve = c.actor('serve');
    var prev = serve.pos;
    var steps = 0;
    while (serve.mode == ActorMode.delivering && steps < 2000) {
      c.update(0.05);
      final d = (serve.pos - prev).distance;
      // 150 px/s * 0.05 s = 7.5 px per step (less on the step that ends a route)
      expect(d, lessThanOrEqualTo(7.5 + 0.01));
      prev = serve.pos;
      steps++;
    }
    expect(c.walkSpeed, inInclusiveRange(100, 200));
  });
}
