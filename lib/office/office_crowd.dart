import 'dart:math' as math;
import 'dart:ui';

import '../core/studio_roster.dart';
import '../services/agent_activity_hub.dart' show TaskState;
import '../widgets/agent_group/group_chat_coordinator.dart' show AgentStatus;
import 'office_paths.dart';
import 'office_snapshot.dart';

/// What an actor is doing right now.
enum ActorMode {
  /// On the chair.
  sitting,

  /// Walking to a wander spot (decoration only).
  toSpot,

  /// Standing at a wander spot for a few seconds.
  atSpot,

  /// Walking back to the chair (after wandering, or because work started).
  toSeat,

  /// The coordinator carrying a task to another desk.
  delivering,

  /// The coordinator waiting beside the receiver's desk.
  handingOver,

  /// The coordinator walking back after the hand-over.
  returning,
}

/// One team member in the office. Position is the feet, in picture pixels.
class OfficeActor {
  final String key;
  final String seatId;
  Offset pos;
  ActorMode mode = ActorMode.sitting;
  bool facingLeft = false;

  /// Walk cycle phase (radians). Only advances while walking.
  double walkPhase = 0;

  // route being followed
  List<String> _ids = const [];
  int _next = 0;
  String _from;

  /// Seconds spent calm (idle / replied) while sitting.
  double calm = 0;
  double _calmLimit = 0;
  double _stay = 0;
  String? _spot;

  // ── patrol (QA / PM / fortune teller) ──
  /// Stops still to make on the current patrol, after the one being walked to.
  final List<_Stop> _stops = [];
  bool _patrol = false;
  double _patrolCalm = 0;
  double _patrolLimit = 0;
  double _sinceVisit = 0;
  double _visitLimit = 0;
  int _tourIndex = 0;

  /// Roster key of the colleague being visited right now (standing beside the
  /// desk), else null. Simulation only unless a real task asked for the visit.
  String? inspecting;
  String? _pendingTarget;

  /// Brief of the task being handed over (delivering / handing over only).
  String? brief;

  OfficeActor(this.key)
      : seatId = OfficePaths.seatNode(key),
        pos = OfficePaths.position(OfficePaths.seatNode(key))!,
        _from = OfficePaths.seatNode(key);

  bool get sitting => mode == ActorMode.sitting;
  bool get walking =>
      mode == ActorMode.toSpot ||
      mode == ActorMode.toSeat ||
      mode == ActorMode.delivering ||
      mode == ActorMode.returning;
  bool get isWanderer =>
      !_patrol &&
      (mode == ActorMode.toSpot ||
          mode == ActorMode.atSpot ||
          (mode == ActorMode.toSeat && _wanderReturn));

  /// True while walking a QA / PM / fortune-teller patrol (not a stroll).
  bool get patrolling => _patrol;

  bool _wanderReturn = false;

  /// Node the actor last passed and the node it is heading to (the edge it
  /// is on). Null when not walking.
  (String, String)? get edge =>
      walking && _next < _ids.length ? (_from, _ids[_next]) : null;
}

/// Who is where, driven by the real agent statuses and tasks.
///
/// * Working (thinking) and problem statuses (error, timeout, cancelled) keep
///   or bring an agent to its own desk. Unknown status stays seated.
/// * Idle / replied agents sit; after a calm spell (default 20–40 s) a few of
///   them (at most [maxWanderers] at once) stroll to a spot and come back.
///   That is decoration only and never changes any status.
/// * When a task really starts running (first seen as running in the hub) the
///   coordinator carries it to the receiver's desk along the walkways.
///
/// Patrols (animation, not work): the QA lead walks round the other desks,
/// the PM strolls in the management room and now and then visits another
/// room, the fortune teller walks about her room. The visiting parts are a
/// **simulation** and run only on mock data (`snapshot.isMock`) or when
/// [requestVisit] asks for them, so a real task can drive them later. The UI
/// must never present a simulated visit as real checking.
///
/// Everything moves along [OfficePaths]; [random] can be seeded for tests.
class OfficeCrowd {
  /// Picture pixels per second.
  final double walkSpeed;
  final double minCalm;
  final double maxCalm;
  final int maxWanderers;
  final math.Random random;

  /// Calm seconds (min, max) before a patrol, per roster key.
  final Map<String, (double, double)> patrolCalm;

  /// PM: seconds (min, max) between visits to another room (simulation).
  final (double, double) pmVisitEvery;

  static const Set<String> patrolRoles = {'qa', 'pm', 'fortune'};

  final Map<String, OfficeActor> _actors = {
    for (final a in StudioRoster.all) a.key: OfficeActor(a.key),
  };
  final Map<String, AgentStatus?> _status = {};
  bool _mock = true;

  final Set<String> _seenTasks = {};
  final List<_Delivery> _deliveries = [];
  _Delivery? _delivery;
  double _handOver = 0;

  static const double handOverSeconds = 1.8;

  OfficeCrowd({
    this.walkSpeed = 150,
    this.minCalm = 20,
    this.maxCalm = 40,
    this.maxWanderers = 2,
    this.patrolCalm = const {'qa': (3, 6), 'pm': (5, 9), 'fortune': (2, 4)},
    this.pmVisitEvery = (60, 120),
    math.Random? random,
  }) : random = random ?? math.Random();

  Iterable<OfficeActor> get actors => _actors.values;
  OfficeActor actor(String key) => _actors[key]!;
  int get wandererCount => _actors.values.where((a) => a.isWanderer).length;

  /// Roster key the coordinator is carrying a task to, or null.
  String? get deliveringTo => _delivery?.to.key;

  void sync(OfficeSnapshot snapshot) {
    _mock = snapshot.isMock;
    for (final spec in StudioRoster.all) {
      final s = snapshot.statusByKey[spec.key];
      final old = _status[spec.key];
      _status[spec.key] = s;
      final a = _actors[spec.key]!;
      if (_mayRoam(s)) {
        if (!_mayRoam(old) || (a.sitting && a._calmLimit == 0)) {
          a.calm = 0;
          a._calmLimit = _drawCalm();
        }
      } else {
        a.calm = 0;
        a._calmLimit = 0;
        // Work started (or a problem state): stop strolling, go back now.
        if (a.mode == ActorMode.toSpot || a.mode == ActorMode.atSpot) {
          _recall(a);
        }
      }
    }

    if (_mock) return;
    for (final t in snapshot.tasks) {
      if (!_seenTasks.add(t.id)) continue;
      if (t.state != TaskState.running) continue;
      final to = StudioRoster.byName(t.agentName);
      if (to == null || to.key == StudioRoster.serve.key) continue;
      _deliveries.add(_Delivery(to, t.brief));
    }
  }

  bool _mayRoam(AgentStatus? s) =>
      s == AgentStatus.idle || s == AgentStatus.replied;

  double _drawCalm() => minCalm + random.nextDouble() * (maxCalm - minCalm);

  void update(double dt) {
    for (final a in _actors.values) {
      _step(a, dt);
    }
    _startDelivery();
    _startPatrols(dt);
    _startWander();
  }

  // ── patrols ──

  /// Hook for later: send [fromKey] to stand beside [toKey]'s desk for a few
  /// seconds, then back. A real task (e.g. QA reviewing a result) can call
  /// this; the simulation calls it too. Returns false if it cannot start now
  /// (not at home, busy, or no route).
  bool requestVisit(String fromKey, String toKey, {double stay = 3}) {
    final a = _actors[fromKey];
    if (a == null || !a.sitting || fromKey == toKey) return false;
    return _startPatrol(a, [_Stop(OfficePaths.standNode(toKey), stay, toKey)]);
  }

  bool _startPatrol(OfficeActor a, List<_Stop> stops) {
    if (stops.isEmpty) return false;
    final first = stops.first;
    final ids = OfficePaths.route(a.seatId, first.node);
    if (ids == null) return false;
    a
      .._stops.clear()
      .._stops.addAll(stops.skip(1))
      .._patrol = true
      .._spot = first.node
      .._stay = first.stay
      ..inspecting = null
      .._pendingTarget = first.target;
    _begin(a, ids, ActorMode.toSpot);
    return true;
  }

  void _startPatrols(double dt) {
    for (final key in patrolRoles) {
      final a = _actors[key]!;
      if (!a.sitting) continue;
      final s = _status[key];
      // The fortune teller has no work status of her own: she only stops
      // walking when a working or problem status is reported.
      final ok = key == 'fortune' ? (s == null || _mayRoam(s)) : _mayRoam(s);
      if (!ok) {
        a._patrolCalm = 0;
        continue;
      }
      a._patrolCalm += dt;
      if (key == 'pm') a._sinceVisit += dt;
      if (a._patrolLimit == 0) a._patrolLimit = _drawPatrolCalm(key);
      if (a._patrolCalm < a._patrolLimit) continue;
      a._patrolCalm = 0;
      a._patrolLimit = _drawPatrolCalm(key);
      _startPatrol(a, _planFor(a));
    }
  }

  double _drawPatrolCalm(String key) {
    final (lo, hi) = patrolCalm[key] ?? (10, 20);
    return lo + random.nextDouble() * (hi - lo);
  }

  List<_Stop> _planFor(OfficeActor a) {
    double stay(double lo, double hi) => lo + random.nextDouble() * (hi - lo);
    switch (a.key) {
      case 'qa':
        // Simulation only: walk round two or three colleagues, longest-unseen
        // first.
        if (!_mock) return const [];
        final others = [
          for (final s in StudioRoster.all)
            if (s.key != 'qa') s.key,
        ];
        return [
          for (var i = 0; i < 2 + random.nextInt(2); i++)
            () {
              final k = others[a._tourIndex++ % others.length];
              return _Stop(OfficePaths.standNode(k), stay(2.5, 3.5), k);
            }(),
        ];
      case 'pm':
        final spots = ['pm_w1', 'pm_w2'];
        final plan = <_Stop>[
          for (var i = 0; i < 1 + random.nextInt(2); i++)
            _Stop(spots[random.nextInt(spots.length)], stay(3, 5)),
        ];
        if (_mock) {
          if (a._visitLimit == 0) a._visitLimit = _drawVisit();
          if (a._sinceVisit >= a._visitLimit) {
            a._sinceVisit = 0;
            a._visitLimit = _drawVisit();
            final others = [
              for (final s in StudioRoster.all)
                if (s.key != 'pm') s.key,
            ];
            final k = others[random.nextInt(others.length)];
            plan.add(_Stop(OfficePaths.standNode(k), 3, k));
          }
        }
        return plan;
      default: // fortune teller: walk about her room
        const spots = ['e2', 'st_fortune', 'e3'];
        var last = '';
        return [
          for (var i = 0; i < 2 + random.nextInt(3); i++)
            () {
              final options = spots.where((s) => s != last).toList();
              last = options[random.nextInt(options.length)];
              return _Stop(last, stay(1.5, 3.5));
            }(),
        ];
    }
  }

  double _drawVisit() =>
      pmVisitEvery.$1 + random.nextDouble() * (pmVisitEvery.$2 - pmVisitEvery.$1);

  // ── decisions ──

  void _startDelivery() {
    if (_delivery != null || _deliveries.isEmpty) return;
    final serve = _actors[StudioRoster.serve.key]!;
    if (!serve.sitting) {
      if (serve.mode == ActorMode.toSpot || serve.mode == ActorMode.atSpot) {
        _recall(serve);
      }
      return;
    }
    final d = _deliveries.removeAt(0);
    final ids = OfficePaths.route(serve.seatId, OfficePaths.standNode(d.to.key));
    if (ids == null) return;
    _delivery = d;
    serve.brief = d.brief;
    _begin(serve, ids, ActorMode.delivering);
  }

  void _startWander() {
    if (_mock) return;
    var roaming = wandererCount;
    for (final a in _actors.values) {
      if (roaming >= maxWanderers) return;
      if (!a.sitting || a._calmLimit == 0 || a.calm < a._calmLimit) continue;
      if (patrolRoles.contains(a.key) && a.key != 'qa') continue;
      if (!_mayRoam(_status[a.key])) continue;
      if (a.key == StudioRoster.serve.key && (_delivery != null || _deliveries.isNotEmpty)) {
        continue;
      }
      final spot = OfficePaths.wanderSpots[random.nextInt(OfficePaths.wanderSpots.length)];
      final ids = OfficePaths.route(a.seatId, spot);
      if (ids == null) continue;
      a._spot = spot;
      a._stay = 4 + random.nextDouble() * 4;
      _begin(a, ids, ActorMode.toSpot);
      roaming++;
    }
  }

  /// Turn around on the current edge and go back to the chair.
  void _recall(OfficeActor a) {
    a
      .._stops.clear()
      ..inspecting = null;
    final e = a.edge;
    if (e == null) {
      // standing at a spot: route from the spot
      final from = a._spot ?? a._from;
      final ids = OfficePaths.route(from, a.seatId);
      if (ids != null) _begin(a, ids, ActorMode.toSeat, wander: false, keepPos: true);
      return;
    }
    final (from, to) = e;
    final seat = a.seatId;
    final viaFrom = OfficePaths.route(from, seat);
    final viaTo = OfficePaths.route(to, seat);
    double cost(String node, List<String>? r) => r == null
        ? double.infinity
        : (a.pos - OfficePaths.position(node)!).distance +
            OfficePaths.length(r.map((i) => OfficePaths.position(i)!).toList());
    final useFrom = cost(from, viaFrom) <= cost(to, viaTo);
    final ids = useFrom ? viaFrom : viaTo;
    if (ids == null) return;
    a
      ..mode = ActorMode.toSeat
      .._wanderReturn = false
      .._ids = ids
      .._next = 0
      .._from = useFrom ? to : from;
  }

  void _begin(
    OfficeActor a,
    List<String> ids,
    ActorMode mode, {
    bool wander = true,
    bool keepPos = false,
  }) {
    a
      ..mode = mode
      .._wanderReturn = false
      .._ids = ids
      .._next = 1
      .._from = ids.first;
    if (!keepPos) a.pos = OfficePaths.position(ids.first)!;
    if (keepPos) {
      a._next = 0;
    }
  }

  // ── movement ──

  void _step(OfficeActor a, double dt) {
    switch (a.mode) {
      case ActorMode.sitting:
        if (a._calmLimit > 0 && _mayRoam(_status[a.key])) a.calm += dt;
      case ActorMode.atSpot:
        a._stay -= dt;
        if (a._stay <= 0 && a._stops.isNotEmpty) {
          final next = a._stops.removeAt(0);
          final ids = OfficePaths.route(a._spot!, next.node);
          a.inspecting = null;
          if (ids != null) {
            a
              .._spot = next.node
              .._stay = next.stay
              .._pendingTarget = next.target;
            _begin(a, ids, ActorMode.toSpot);
          } else {
            a._stops.clear();
          }
        } else if (a._stay <= 0) {
          a.inspecting = null;
          final ids = OfficePaths.route(a._spot!, a.seatId);
          if (ids != null) {
            _begin(a, ids, ActorMode.toSeat);
            a._wanderReturn = true;
          }
        }
      case ActorMode.handingOver:
        _handOver -= dt;
        if (_handOver <= 0) {
          final ids = OfficePaths.route(
            OfficePaths.standNode(_delivery!.to.key),
            a.seatId,
          );
          if (ids != null) _begin(a, ids, ActorMode.returning);
        }
      case ActorMode.toSpot:
      case ActorMode.toSeat:
      case ActorMode.delivering:
      case ActorMode.returning:
        _walk(a, dt);
    }
  }

  void _walk(OfficeActor a, double dt) {
    var budget = walkSpeed * dt;
    while (budget > 0 && a._next < a._ids.length) {
      final target = OfficePaths.position(a._ids[a._next])!;
      final delta = target - a.pos;
      final d = delta.distance;
      if (d > 0.01 && delta.dx.abs() > 0.15) a.facingLeft = delta.dx < 0;
      if (d <= budget) {
        a.pos = target;
        budget -= d;
        a._from = a._ids[a._next];
        a._next++;
      } else {
        a.pos = a.pos + delta / d * budget;
        budget = 0;
      }
    }
    a.walkPhase += dt * walkSpeed / 28;
    if (a._next >= a._ids.length) _arrive(a);
  }

  void _arrive(OfficeActor a) {
    switch (a.mode) {
      case ActorMode.toSpot:
        a.mode = ActorMode.atSpot;
        a.inspecting = a._pendingTarget;
        a.walkPhase = 0;
      case ActorMode.toSeat:
      case ActorMode.returning:
        final wasReturning = a.mode == ActorMode.returning;
        a
          ..mode = ActorMode.sitting
          ..pos = OfficePaths.position(a.seatId)!
          ..brief = null
          ..calm = 0
          .._calmLimit = _mayRoam(_status[a.key]) ? _drawCalm() : 0
          .._wanderReturn = false
          .._patrol = false
          ..inspecting = null;
        a.walkPhase = 0;
        if (wasReturning) _delivery = null;
      case ActorMode.delivering:
        a.mode = ActorMode.handingOver;
        _handOver = handOverSeconds;
      default:
        break;
    }
  }
}

class _Stop {
  final String node;
  final double stay;

  /// Roster key whose desk this stop is beside, if it is a visit.
  final String? target;
  _Stop(this.node, this.stay, [this.target]);
}

class _Delivery {
  final StudioAgentSpec to;
  final String brief;
  _Delivery(this.to, this.brief);
}
