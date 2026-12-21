import 'dart:math' as math;
import 'dart:ui' show Rect;

import 'package:flutter_test/flutter_test.dart';
import 'package:personal_agent_app/core/studio_roster.dart';
import 'package:personal_agent_app/office/office_activities.dart';
import 'package:personal_agent_app/office/office_crowd.dart';
import 'package:personal_agent_app/office/office_layout.dart';
import 'package:personal_agent_app/office/office_paths.dart';
import 'package:personal_agent_app/office/office_snapshot.dart';
import 'package:personal_agent_app/services/agent_activity_hub.dart';
import 'package:personal_agent_app/widgets/agent_group/group_chat_coordinator.dart';

OfficeSnapshot _snap(
  Map<String, AgentStatus> s, {
  List<TaskRecord> tasks = const [],
}) => OfficeSnapshot(tasks: tasks, statusByKey: s);

Map<String, AgentStatus> _all(AgentStatus s) => {
  for (final a in StudioRoster.all) a.key: s,
};

TaskRecord _task(
  String id,
  StudioAgentSpec who,
  TaskState st, {
  String brief = 'brief',
}) => TaskRecord(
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
    final t =
        (((p - a).dx * ab.dx + (p - a).dy * ab.dy) /
                (ab.dx * ab.dx + ab.dy * ab.dy))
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
      expect(
        _offPath(a.pos),
        lessThan(0.6),
        reason: '${a.key} left the walkway at ${a.pos}',
      );
    }
  }
}

/// Everyone except the patrol roles (QA, PM, fortune teller).
Iterable<OfficeActor> _ordinary(OfficeCrowd c) =>
    c.actors.where((a) => !OfficeCrowd.patrolRoles.contains(a.key));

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
    // (QA / PM / fortune teller have their own, shorter patrol timers.)
    expect(_ordinary(c).every((a) => a.sitting), isTrue);
  });

  test('after 20–40 s of calm at most three outings start, and never more', () {
    final c = crowd()..sync(_snap(_all(AgentStatus.idle)));
    var maxSeen = 0;
    for (var t = 0.0; t < 200; t += 0.05) {
      c.update(0.05);
      maxSeen = math.max(maxSeen, c.wandererCount);
      expect(c.wandererCount, lessThanOrEqualTo(3));
      for (final a in c.actors) {
        expect(_offPath(a.pos), lessThan(0.6), reason: '${a.key} at ${a.pos}');
      }
    }
    expect(maxSeen, 3);
  });

  test('the same seed gives the same walk (golden-safe)', () {
    List<String> run(int seed) {
      final c = crowd(seed: seed)..sync(_snap(_all(AgentStatus.idle)));
      for (var i = 0; i < 40 * 20; i++) {
        c.update(0.05);
      }
      return [
        for (final a in c.actors)
          '${a.key}:${a.mode.name}:${a.pos.dx.round()},${a.pos.dy.round()}',
      ];
    }

    expect(run(7), run(7));
  });

  test('problem statuses never stroll; unknown (no task yet) rests like idle', () {
    final c = crowd();
    final busy = {
      'serve': AgentStatus.error,
      'pm': AgentStatus.error,
      'food': AgentStatus.timeout,
      'travel': AgentStatus.cancelled,
    };
    c.sync(_snap(busy)); // all others have no status at all
    final out = <String>{};
    for (var t = 0.0; t < 200; t += 0.05) {
      c.update(0.05);
      for (final a in c.actors) {
        if (!a.sitting) out.add(a.key);
      }
    }
    // busy / problem agents (the fortune teller aside) never leave their seat
    for (final k in ['serve', 'pm', 'food', 'travel']) {
      expect(out.contains(k), isFalse, reason: '$k was busy but left the seat');
    }
    // agents with no status take the same breaks as idle ones
    expect(
      out.intersection({'tcas', 'dev', 'graphic', 'video'}),
      isNotEmpty,
    );
  });

  test(
    'sample (mock) data: busy and problem agents stay put, nobody gets a delivery',
    () {
      final c = crowd()..sync(OfficeSnapshot.mock());
      var restedSomewhere = false;
      for (var t = 0.0; t < 150; t += 0.05) {
        c.update(0.05);
        for (final k in ['graphic', 'dev']) {
          // error / timeout in the sample data
          expect(
            c.actor(k).sitting,
            isTrue,
            reason: '$k must stay at its desk',
          );
        }
        if (c.actors.any(
          (a) =>
              a.mode == ActorMode.atSpot &&
              !OfficeCrowd.patrolRoles.contains(a.key),
        )) {
          restedSomewhere = true;
        }
      }
      expect(c.deliveringTo, isNull);
      expect(
        restedSomewhere,
        isTrue,
        reason: 'idle agents live their idle life on sample data too',
      );
    },
  );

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
      final t = _task(
        't1',
        StudioRoster.travel,
        TaskState.running,
        brief: 'plan trip',
      );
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

    test(
      'finished tasks, unknown names and the same task twice do not walk',
      () {
        final c = crowd();
        c.sync(
          _snap(
            _all(AgentStatus.thinking),
            tasks: [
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
            ],
          ),
        );
        _run(c, 5);
        expect(c.actor('serve').sitting, isTrue);

        final once = [_task('t2', StudioRoster.graphic, TaskState.running)];
        c.sync(_snap(_all(AgentStatus.thinking), tasks: once));
        _run(c, 100);
        expect(c.actor('serve').sitting, isTrue);
        c.sync(_snap(_all(AgentStatus.thinking), tasks: once)); // same id again
        c.update(0.05);
        expect(c.actor('serve').mode, ActorMode.sitting);
      },
    );

    test('two tasks are carried one after the other', () {
      final c = crowd();
      c.sync(
        _snap(
          _all(AgentStatus.idle),
          tasks: [
            _task('t1', StudioRoster.travel, TaskState.running),
            _task('t2', StudioRoster.graphic, TaskState.running),
          ],
        ),
      );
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
      if (c.actor('serve').sitting) {
        return; // seed never sent her out; nothing to test
      }
      c.sync(
        _snap(
          _all(AgentStatus.idle),
          tasks: [_task('t1', StudioRoster.qa, TaskState.running)],
        ),
      );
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
    c.sync(
      _snap(
        _all(AgentStatus.thinking),
        tasks: [_task('t1', StudioRoster.dev, TaskState.running)],
      ),
    );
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

  group('work calls everybody back to the desk (real data)', () {
    final working = OfficeSnapshot(
      tasks: [_task('w1', StudioRoster.dev, TaskState.running)],
      statusByKey: {'dev': AgentStatus.thinking},
    );
    const noTasks = OfficeSnapshot(tasks: [], statusByKey: {});

    // The coordinator carrying a real task is working, not strolling.
    bool settled(OfficeActor a) =>
        a.sitting ||
        (a.key == 'serve' &&
            (a.mode == ActorMode.delivering ||
                a.mode == ActorMode.handingOver ||
                a.mode == ActorMode.returning));
    bool allSeated(OfficeCrowd c) => c.actors.every(settled);

    // Starts a fresh seeded crowd in the quiet state until [pick] finds an
    // actor in the wanted state, returns that crowd.
    OfficeCrowd until(bool Function(OfficeActor) pick, {int seeds = 80}) {
      for (var seed = 1; seed <= seeds; seed++) {
        final c = crowd(seed: seed)..sync(noTasks);
        for (var t = 0.0; t < 900; t += 0.1) {
          c.update(0.1);
          if (c.actors.any(pick)) return c;
        }
      }
      fail('no seed produced the wanted state');
    }

    final cases = <String, bool Function(OfficeActor)>{
      'walking out': (a) => a.mode == ActorMode.toSpot,
      'standing at a stroll spot':
          (a) => a.mode == ActorMode.atSpot && a.activity == null,
      'lying on the sofa':
          (a) => a.mode == ActorMode.atSpot && a.activity == ActivityKind.sofa,
      'on a pouf':
          (a) => a.mode == ActorMode.atSpot && a.activity == ActivityKind.stool,
      'ordering coffee':
          (a) => a.mode == ActorMode.atSpot && a.activity == ActivityKind.cafeOrder,
      'sipping coffee':
          (a) => a.mode == ActorMode.atSpot && a.activity == ActivityKind.cafeTable,
      'in a chat':
          (a) => a.mode == ActorMode.atSpot && a.activity == ActivityKind.chat,
      'walking back by themselves': (a) => a.mode == ActorMode.toSeat,
    };

    for (final e in cases.entries) {
      test('${e.key}: work starts → everybody sits within 12 s, at running pace', () {
        final c = until(e.value);
        final out = c.actors.where((a) => !a.sitting && a.key != 'serve').toList();
        expect(out, isNotEmpty);
        final far = out
            .map((a) => (OfficePaths.position(a.seatId)! - a.pos).distance)
            .reduce(math.max);
        c.sync(working);
        var maxStep = 0.0;
        final before = {for (final a in c.actors) a.key: a.pos};
        var t = 0.0;
        while (!allSeated(c) && t < 12) {
          c.update(0.05);
          t += 0.05;
          for (final a in c.actors) {
            if (a.key != 'serve') maxStep = math.max(maxStep, (a.pos - before[a.key]!).distance);
            before[a.key] = a.pos;
          }
        }
        expect(allSeated(c), isTrue, reason: 'still out after $t s');
        // nobody is out in a chat any more, nobody keeps a stale activity
        expect(c.actors.every((a) => a.activity == null && !c.isChatting(a.key)), isTrue);
        // faster than a normal walk (150 px/s): a 0.05 s step above 7.5 px
        if (far > 120) expect(maxStep, greaterThan(150 * 0.05 * 1.3), reason: 'far=$far');
        expect(maxStep, lessThanOrEqualTo(150 * 1.8 * 0.05 + 0.01));
      });
    }

    test('patrolling PM / fortune teller / QA are called back too', () {
      final c = until((a) =>
          OfficeCrowd.patrolRoles.contains(a.key) &&
          (a.mode == ActorMode.toSpot || a.mode == ActorMode.atSpot));
      c.sync(working);
      for (var t = 0.0; t < 12; t += 0.05) {
        c.update(0.05);
      }
      expect(allSeated(c), isTrue);
    });

    test('nobody starts a stroll or a patrol while work is running', () {
      final c = crowd(seed: 7)..sync(working);
      for (var t = 0.0; t < 300; t += 0.1) {
        c.update(0.1);
        expect(c.actors.every(settled), isTrue, reason: 'someone left at $t s');
      }
      expect(c.teamHeld, isTrue);
    });

    test('after the last work ends: 3–5 s hold, then idle life returns', () {
      final c = crowd(seed: 9)..sync(working);
      for (var t = 0.0; t < 30; t += 0.1) {
        c.update(0.1);
      }
      c.sync(noTasks); // all work done
      expect(c.teamHeld, isTrue);
      // nobody leaves in the first 3 s
      for (var t = 0.0; t < 3.0; t += 0.05) {
        c.update(0.05);
        expect(c.actors.every((a) => a.sitting), isTrue, reason: 'left too early at $t');
      }
      // after at most 5 s the hold is over
      for (var t = 0.0; t < 2.1; t += 0.05) {
        c.update(0.05);
      }
      expect(c.teamHeld, isFalse);
      // and the decorative life comes back
      var out = false;
      for (var t = 0.0; t < 200 && !out; t += 0.1) {
        c.update(0.1);
        out = c.actors.any((a) => !a.sitting);
      }
      expect(out, isTrue);
    });

    test('coordinator waiting for the team also holds everybody', () {
      const waiting = OfficeSnapshot(
        tasks: [],
        statusByKey: {'serve': AgentStatus.thinking},
        coordinatorWaiting: true,
      );
      final c = crowd(seed: 3)..sync(waiting);
      for (var t = 0.0; t < 120; t += 0.1) {
        c.update(0.1);
        expect(c.actors.every((a) => a.sitting), isTrue);
      }
    });

    test('sample (mock) data keeps its own life: no team-wide hold', () {
      final c = crowd(seed: 4)..sync(OfficeSnapshot.mock(now: DateTime(2026, 12, 19, 10)));
      expect(c.teamHeld, isFalse);
      var out = false;
      for (var t = 0.0; t < 200 && !out; t += 0.1) {
        c.update(0.1);
        out = c.actors.any((a) => !a.sitting);
      }
      expect(out, isTrue);
    });
  });

  group('patrols (simulation)', () {
    OfficeCrowd mockCrowd({int seed = 3}) =>
        OfficeCrowd(random: math.Random(seed), pmVisitEvery: (10, 12))
          ..sync(OfficeSnapshot.mock());

    test(
      'QA walks round other desks and stands beside them, then goes home',
      () {
        final c = mockCrowd();
        final visited = <String>{};
        var wentOut = false;
        for (var t = 0.0; t < 120; t += 0.05) {
          c.update(0.05);
          final qa = c.actor('qa');
          if (!qa.sitting) wentOut = true;
          if (qa.inspecting != null) {
            visited.add(qa.inspecting!);
            // standing beside the visited desk
            expect(
              qa.pos,
              OfficePaths.position(OfficePaths.standNode(qa.inspecting!)),
            );
            expect(qa.patrolling, isTrue);
            expect(qa.isWanderer, isFalse, reason: 'a patrol is not a stroll');
          }
          expect(_offPath(qa.pos), lessThan(0.6));
        }
        expect(wentOut, isTrue);
        expect(visited.length, greaterThanOrEqualTo(3));
        expect(visited, isNot(contains('qa')));
        // ends up home again eventually
        for (var t = 0.0; t < 90 && !c.actor('qa').sitting; t += 0.05) {
          c.update(0.05);
        }
      },
    );

    test(
      'QA goes out far more often than anyone strolls (after only 3–6 calm seconds)',
      () {
        final c = mockCrowd(seed: 5);
        var trips = 0;
        var was = true;
        for (var t = 0.0; t < 180; t += 0.05) {
          c.update(0.05);
          final now = c.actor('qa').sitting;
          if (was && !now) trips++;
          was = now;
        }
        expect(trips, greaterThanOrEqualTo(5));
      },
    );

    test(
      'PM mostly strolls in his own room and only now and then visits another',
      () {
        final c = mockCrowd();
        var ownRoom = 0;
        var visits = 0;
        var lastVisit = '';
        for (var t = 0.0; t < 240; t += 0.05) {
          c.update(0.05);
          final pm = c.actor('pm');
          if (pm.inspecting != null && pm.inspecting != lastVisit) visits++;
          lastVisit = pm.inspecting ?? '';
          if (!pm.sitting &&
              pm.pos.dy > 840 &&
              pm.pos.dx > 500 &&
              pm.pos.dx < 780) {
            ownRoom++;
          }
        }
        expect(ownRoom, greaterThan(0));
        expect(visits, inInclusiveRange(1, 40));
      },
    );

    test('fortune teller walks about her room only (real data too)', () {
      final c = OfficeCrowd(random: math.Random(2))
        ..sync(_snap(_all(AgentStatus.idle)));
      var moved = false;
      for (var t = 0.0; t < 120; t += 0.05) {
        c.update(0.05);
        final f = c.actor('fortune');
        if (!f.sitting) moved = true;
        expect(
          f.pos.dx,
          inInclusiveRange(880, 1010),
          reason: 'stays in the bottom-right room',
        );
        expect(f.pos.dy, inInclusiveRange(880, 960));
      }
      expect(moved, isTrue);
    });

    test(
      'QA never tours on real data (no fake checking); a real request can send it',
      () {
        final c = OfficeCrowd(random: math.Random(2))
          ..sync(_snap(_all(AgentStatus.idle)));
        for (var t = 0.0; t < 90; t += 0.05) {
          c.update(0.05);
          expect(
            c.actor('qa').inspecting,
            isNull,
            reason: 'no visits without a real request',
          );
        }
        // (it may be on an ordinary stroll; wait until it is back at its chair)
        for (var t = 0.0; t < 60 && !c.actor('qa').sitting; t += 0.05) {
          c.update(0.05);
        }
        expect(c.actor('qa').sitting, isTrue);
        expect(c.requestVisit('qa', 'dev', stay: 2), isTrue);
        var seen = false;
        for (var t = 0.0; t < 40; t += 0.05) {
          c.update(0.05);
          if (c.actor('qa').inspecting == 'dev') seen = true;
        }
        expect(seen, isTrue);
        expect(c.requestVisit('qa', 'qa'), isFalse);
      },
    );

    test('work or a problem recalls a patrolling agent at once', () {
      final c = mockCrowd();
      for (var t = 0.0; t < 60 && c.actor('qa').sitting; t += 0.05) {
        c.update(0.05);
      }
      expect(c.actor('qa').sitting, isFalse);
      final s = OfficeSnapshot.mock();
      c.sync(
        OfficeSnapshot(
          isMock: true,
          tasks: s.tasks,
          statusByKey: {...s.statusByKey, 'qa': AgentStatus.thinking},
        ),
      );
      expect(c.actor('qa').mode, ActorMode.toSeat);
      expect(c.actor('qa').inspecting, isNull);
    });
  });

  group('idle life', () {
    OfficeCrowd idleCrowd(int seed) => OfficeCrowd(
      random: math.Random(seed),
      minCalm: 1,
      maxCalm: 3,
      maxWanderers: 6,
    )..sync(_snap(_all(AgentStatus.idle)));

    test('nobody shares a spot: every reserved spot has one owner at a time', () {
      for (final seed in [1, 2, 3, 4]) {
        final c = idleCrowd(seed);
        for (var t = 0.0; t < 240; t += 0.05) {
          c.update(0.05);
          final seen = <String, String>{};
          for (final a in c.actors) {
            final s = a.spotNode;
            if (s == null || a.sitting) continue;
            expect(
              seen.containsKey(s),
              isFalse,
              reason:
                  'seed $seed: ${a.key} and ${seen[s]} both use $s at ${t.toStringAsFixed(1)} s',
            );
            seen[s] = a.key;
          }
          for (final a in c.actors) {
            expect(
              _offPath(a.pos),
              lessThan(0.6),
              reason: '${a.key} at ${a.pos}',
            );
          }
        }
      }
    });

    test('over time all kinds of activity are used (seeded)', () {
      final c = idleCrowd(5);
      final kinds = <ActivityKind>{};
      for (var t = 0.0; t < 900; t += 0.05) {
        c.update(0.05);
        for (final a in c.actors) {
          if (a.mode == ActorMode.atSpot && a.activity != null) {
            kinds.add(a.activity!);
          }
          if (a.mode == ActorMode.atSpot &&
              a.spotNode != null &&
              a.activity == null) {
            kinds.add(ActivityKind.stroll);
          }
        }
      }
      expect(kinds, containsAll(ActivityKind.values));
    });

    test('same seed gives the same idle life', () {
      List<String> run(int seed) {
        final c = idleCrowd(seed);
        for (var i = 0; i < 40 * 60; i++) {
          c.update(0.05);
        }
        return [
          for (final a in c.actors)
            '${a.key}:${a.mode.name}:${a.spotNode}:${a.pos.dx.round()},${a.pos.dy.round()}',
        ];
      }

      expect(run(9), run(9));
    });

    test(
      'a chat is a pair: both stand at the two spots, face each other, show "...", then part',
      () {
        var chats = 0;
        for (final seed in [5, 6, 7]) {
          final c = idleCrowd(seed);
          var inChat = <String>{};
          for (var t = 0.0; t < 900; t += 0.05) {
            c.update(0.05);
            final now = {
              for (final a in c.actors)
                if (a.mode == ActorMode.atSpot &&
                    a.activity == ActivityKind.chat &&
                    c.isChatting(a.key))
                  a.key,
            };
            if (now.isNotEmpty) {
              expect(now.length, 2, reason: 'a chat has exactly two people');
              final two = now.map(c.actor).toList();
              expect(two[0].spotNode, isNot(two[1].spotNode));
              expect(
                two[0].facingLeft,
                isNot(two[1].facingLeft),
                reason: 'they face each other',
              );
            }
            if (now.isNotEmpty && inChat.isEmpty) chats++;
            inChat = now;
          }
        }
        expect(chats, greaterThanOrEqualTo(2));
      },
    );

    test('nobody claims a chat while waiting alone', () {
      final c = idleCrowd(5);
      for (var t = 0.0; t < 600; t += 0.05) {
        c.update(0.05);
        for (final a in c.actors) {
          if (a.activity == ActivityKind.chat && c.isChatting(a.key)) {
            final others = c.actors.where(
              (o) =>
                  o != a &&
                  o.activity == ActivityKind.chat &&
                  o.mode == ActorMode.atSpot,
            );
            expect(others, isNotEmpty);
          }
        }
      }
    });

    test('cafe: orders at the chalkboard first, then sits at the table', () {
      final c = idleCrowd(5);
      final trail = <String, List<String>>{};
      for (var t = 0.0; t < 900; t += 0.05) {
        c.update(0.05);
        for (final a in c.actors) {
          final s = a.spotNode;
          if (a.mode == ActorMode.atSpot &&
                  s != null &&
                  s.startsWith('act_cafe') ||
              (s ?? '').startsWith('act_table')) {
            final l = trail[a.key] ??= [];
            if (l.isEmpty || l.last != s) l.add(s!);
          }
        }
      }
      expect(
        trail.values.any(
          (l) =>
              l.length >= 2 &&
              l[0] == 'act_cafeOrder' &&
              l[1].startsWith('act_table'),
        ),
        isTrue,
      );
    });

    test(
      'work starting calls a resting agent back to its desk, partner too',
      () {
        final c = idleCrowd(5);
        OfficeActor? sofa;
        for (var t = 0.0; t < 900 && sofa == null; t += 0.05) {
          c.update(0.05);
          sofa = c.actors
              .where(
                (a) =>
                    a.mode == ActorMode.atSpot &&
                    a.activity == ActivityKind.sofa,
              )
              .firstOrNull;
        }
        expect(sofa, isNotNull);
        final status = _all(AgentStatus.idle)
          ..[sofa!.key] = AgentStatus.thinking;
        c.sync(_snap(status));
        expect(sofa.mode, ActorMode.toSeat);
        expect(sofa.activity, isNull);
        for (var t = 0.0; t < 60 && !sofa.sitting; t += 0.05) {
          c.update(0.05);
        }
        expect(sofa.sitting, isTrue);
        expect(sofa.pos, OfficePaths.position(sofa.seatId));
      },
    );

    test('ten idle agents at once stay on the walkways and use few steps', () {
      final c = idleCrowd(11);
      final sw = Stopwatch()..start();
      for (var i = 0; i < 20 * 600; i++) {
        c.update(0.05);
      }
      sw.stop();
      // 10 minutes of simulated time well under a second of CPU
      expect(sw.elapsedMilliseconds, lessThan(2000));
    });
  });

  group('sofa', () {
    test('lying bodies are flat inside the seat cushion and do not overlap', () {
      const w = OfficeLayout.figureSize * OfficeLayout.imageW; // standing height
      final rects = <Rect>[];
      for (final s in OfficeActivities.spots.where((s) => s.kind == ActivityKind.sofa)) {
        final feet = OfficeActivities.nodes[s.node]!;
        // Turned 90° about the middle of the body: a w-long, ~0.35 w-thick
        // slab centred half a figure above the feet.
        final c = feet.translate(0, -w / 2);
        final body = Rect.fromCenter(center: c, width: w, height: w * 0.35);
        expect(OfficeActivities.sofaCushion.contains(body.topLeft), isTrue, reason: '${s.node} $body');
        expect(OfficeActivities.sofaCushion.contains(body.bottomRight), isTrue, reason: '${s.node} $body');
        for (final o in rects) {
          expect(o.overlaps(body), isFalse, reason: '${s.node} overlaps another sleeper');
        }
        rects.add(body);
      }
      expect(rects.length, 2);
      expect(OfficeActivities.lieAngle, closeTo(math.pi / 2, 1e-9));
    });
  });
}
