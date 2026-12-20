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
      mode == ActorMode.toSpot ||
      mode == ActorMode.atSpot ||
      (mode == ActorMode.toSeat && _wanderReturn);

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
/// Everything moves along [OfficePaths]; [random] can be seeded for tests.
class OfficeCrowd {
  /// Picture pixels per second.
  final double walkSpeed;
  final double minCalm;
  final double maxCalm;
  final int maxWanderers;
  final math.Random random;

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
    _startWander();
  }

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
        if (a._stay <= 0) {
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
      case ActorMode.toSeat:
      case ActorMode.returning:
        final wasReturning = a.mode == ActorMode.returning;
        a
          ..mode = ActorMode.sitting
          ..pos = OfficePaths.position(a.seatId)!
          ..brief = null
          ..calm = 0
          .._calmLimit = _mayRoam(_status[a.key]) ? _drawCalm() : 0
          .._wanderReturn = false;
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

class _Delivery {
  final StudioAgentSpec to;
  final String brief;
  _Delivery(this.to, this.brief);
}
