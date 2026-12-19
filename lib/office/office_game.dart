import 'dart:collection';
import 'dart:math' as math;
import 'dart:ui';

import 'package:flame/components.dart';
import 'package:flame/game.dart';
import 'package:flutter/painting.dart' show TextStyle, FontWeight;

import '../core/studio_roster.dart';
import '../services/agent_activity_hub.dart' show TaskState;
import '../widgets/agent_group/group_chat_coordinator.dart' show AgentStatus;
import 'office_decor.dart';
import 'office_layout.dart';
import 'office_snapshot.dart';
import 'office_strings.dart';
import 'pixel_sprites.dart';

/// Flame game that draws the office from an [OfficeSnapshot].
///
/// It only draws what the snapshot says: one character per roster member, the
/// pose follows the real `AgentStatus`, and a desk is outlined only while a
/// real task for that agent is running. Tasks are handed out one at a time,
/// so at most one running desk is expected.
class OfficeGame extends FlameGame {
  OfficeSnapshot snapshot;
  OfficeStrings strings;
  final String? fontFamily;
  final List<String>? fontFamilyFallback;

  /// Animation clock; tests may fix it.
  double clock = 0;
  final bool animate;

  /// 2dPig sheet for decorations; null = draw without decorations.
  Image? sheet;

  /// Tests only: show the delegation trip frozen at this many seconds.
  final double? tripFreezeAt;

  // ── Delegation trips (real tasks only) ──
  static const double tripOut = 1.0, tripDwell = 0.9, tripBack = 1.0;
  static const double tripTotal = tripOut + tripDwell + tripBack;
  final Set<String> _seenTasks = {};
  final Queue<_Trip> _trips = Queue();
  _Trip? _trip;
  double _tripT = 0;

  /// Roster key the coordinator is currently walking to, or null.
  String? get walkingTo => _trip?.to.key;

  OfficeGame({
    required this.snapshot,
    required this.strings,
    this.fontFamily,
    this.fontFamilyFallback,
    this.animate = true,
    this.sheet,
    this.tripFreezeAt,
  });

  void setData(OfficeSnapshot s, OfficeStrings str) {
    snapshot = s;
    strings = str;
    _collectTrips();
  }

  /// A trip is queued only for a task that is really running in the hub the
  /// first time we see it. Sample data never produces trips, and finished
  /// tasks are not replayed. Tasks run one at a time, so trips are sequential.
  void _collectTrips() {
    if (snapshot.isMock) return;
    for (final task in snapshot.tasks) {
      if (!_seenTasks.add(task.id)) continue;
      if (task.state != TaskState.running) continue;
      final to = StudioRoster.byName(task.agentName);
      if (to == null || to.key == StudioRoster.serve.key) continue;
      _trips.add(_Trip(to, task.brief));
    }
    if (tripFreezeAt != null && _trip == null && _trips.isNotEmpty) {
      _trip = _trips.removeFirst();
      _tripT = tripFreezeAt!;
    }
  }

  @override
  Color backgroundColor() => const Color(0xFFECEFF1);

  @override
  Future<void> onLoad() async {
    await add(_OfficeScene());
  }

  @override
  void update(double dt) {
    super.update(dt);
    if (!animate) return;
    clock += dt;
    if (_trip == null && _trips.isNotEmpty) {
      _trip = _trips.removeFirst();
      _tripT = 0;
    }
    if (_trip != null) {
      _tripT += dt;
      if (_tripT >= tripTotal) _trip = null;
    }
  }

  /// Current walker position/phase for rendering, or null when nobody walks.
  ({Offset pos, StudioAgentSpec to, String brief, bool dwelling, bool moving})? get walker {
    final trip = _trip;
    if (trip == null) return null;
    final home = OfficeLayout.slotOrigin(StudioRoster.serve);
    final away = OfficeLayout.slotOrigin(trip.to);
    final from = Offset(home.dx + 18, home.dy + 24);
    final dest = Offset(away.dx + 40, away.dy + 38);
    final t = _tripT;
    double k;
    var moving = true;
    var dwelling = false;
    if (t < tripOut) {
      k = t / tripOut;
    } else if (t < tripOut + tripDwell) {
      k = 1;
      moving = false;
      dwelling = true;
    } else {
      k = 1 - ((t - tripOut - tripDwell) / tripBack).clamp(0.0, 1.0);
    }
    k = k * k * (3 - 2 * k); // ease
    var pos = Offset.lerp(from, dest, k)!;
    if (moving && k > 0 && k < 1) {
      pos = pos.translate(0, math.sin(_tripT * 18) * 1.2);
    }
    return (pos: pos, to: trip.to, brief: trip.brief, dwelling: dwelling, moving: moving);
  }
}

class _Trip {
  final StudioAgentSpec to;
  final String brief;
  _Trip(this.to, this.brief);
}

class _OfficeScene extends Component with HasGameReference<OfficeGame> {
  static const double px = 3;

  @override
  void render(Canvas canvas) {
    final g = game;
    final size = Size(g.size.x, g.size.y);
    final f = OfficeLayout.fit(size);
    canvas
      ..save()
      ..translate(f.offset.dx, f.offset.dy)
      ..scale(f.scale);

    TextStyle style(double size, Color c, {bool bold = false}) => TextStyle(
          fontSize: size,
          color: c,
          fontFamily: g.fontFamily,
          fontFamilyFallback: g.fontFamilyFallback,
          fontWeight: bold ? FontWeight.w700 : FontWeight.w400,
        );

    // Wall and floor strips + 2dPig decorations.
    canvas.drawRect(
      Rect.fromLTWH(0, 0, OfficeLayout.width, OfficeLayout.wallH),
      Paint()..color = const Color(0xFFCFD8DC),
    );
    canvas.drawRect(
      Rect.fromLTWH(0, OfficeLayout.wallH - 3, OfficeLayout.width, 3),
      Paint()..color = const Color(0xFF90A4AE),
    );
    canvas.drawRect(
      Rect.fromLTWH(0, OfficeLayout.wallH + OfficeLayout.zonesH,
          OfficeLayout.width, OfficeLayout.floorH),
      Paint()..color = const Color(0xFFD7CCC8),
    );
    final sheet = g.sheet;
    if (sheet != null) OfficeDecor.paint(canvas, sheet);

    for (final z in OfficeLayout.zones) {
      final r = RRect.fromRectAndRadius(
        Rect.fromLTWH(z.x, z.y, z.w, OfficeLayout.zoneH),
        const Radius.circular(6),
      );
      canvas.drawRRect(r, Paint()..color = _zoneColor(z.group));
      canvas.drawRRect(
        r,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1
          ..color = const Color(0x33000000),
      );
      TextPaint(style: style(9, const Color(0xFF37474F), bold: true)).render(
        canvas,
        g.strings.groupName(z.group),
        Vector2(z.x + 6, z.y + 3),
      );
    }

    final running = <String>{
      for (final t in g.snapshot.tasks)
        if (t.state == TaskState.running) t.agentName,
    };
    final phase = g.animate ? (g.clock * 2).floor() % 4 : 3;

    for (final spec in StudioRoster.all) {
      final o = OfficeLayout.slotOrigin(spec);
      final status = g.snapshot.statusByKey[spec.key];
      final color = OfficeColors.agent(status);

      if (running.contains(spec.name)) {
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromLTWH(o.dx + 2, o.dy, OfficeLayout.slotW - 4, OfficeLayout.slotH - 2),
            const Radius.circular(4),
          ),
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = 1.5
            ..color = OfficeColors.task(TaskState.running),
        );
      }

      // Bubble (not drawn for idle).
      if (status != AgentStatus.idle) {
        drawBubble(canvas,
            status: status,
            origin: Offset(o.dx + 25.5, o.dy + 2),
            px: 3,
            color: color,
            phase: phase);
      }
      // Character, then the desk in front of its torso. The coordinator's
      // chair stays empty while it is out delegating.
      final away = spec.key == StudioRoster.serve.key && g.walker != null;
      if (!away) {
        drawCharacter(canvas,
            key: spec.key, status: status, origin: Offset(o.dx + 18, o.dy + 24), px: px);
      }
      canvas.drawRect(
        Rect.fromLTWH(o.dx + 8, o.dy + 52, 56, 8),
        Paint()..color = const Color(0xFF8D6E63),
      );
      canvas.drawRect(
        Rect.fromLTWH(o.dx + 8, o.dy + 52, 56, 2),
        Paint()..color = const Color(0xFFA1887F),
      );
      // little monitor
      canvas.drawRect(
        Rect.fromLTWH(o.dx + 8, o.dy + 43, 11, 9),
        Paint()..color = const Color(0xFF37474F),
      );
      canvas.drawRect(
        Rect.fromLTWH(o.dx + 9, o.dy + 44, 9, 6),
        Paint()..color = color.withValues(alpha: 0.85),
      );

      TextPaint(style: style(8, const Color(0xFF263238))).render(
        canvas,
        spec.name,
        Vector2(o.dx + OfficeLayout.slotW / 2, o.dy + 63),
        anchor: Anchor.topCenter,
      );
    }
    final w = g.walker;
    if (w != null) {
      drawCharacter(
        canvas,
        key: StudioRoster.serve.key,
        status: g.snapshot.statusByKey[StudioRoster.serve.key],
        origin: w.pos,
        px: 2.5,
      );
      if (w.dwelling) {
        var brief = w.brief.replaceAll('\n', ' ');
        if (brief.length > 24) brief = '${brief.substring(0, 24)}…';
        final tp = TextPaint(style: style(7, const Color(0xFF263238)));
        final width = tp.getLineMetrics(brief).width + 8;
        final left = (w.pos.dx - 4).clamp(2.0, OfficeLayout.width - width - 2);
        final r = RRect.fromRectAndRadius(
          Rect.fromLTWH(left.toDouble(), w.pos.dy - 14, width, 11),
          const Radius.circular(3),
        );
        canvas.drawRRect(r, Paint()..color = const Color(0xFFFFFFFF));
        canvas.drawRRect(
          r,
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = 0.8
            ..color = OfficeColors.task(TaskState.running),
        );
        tp.render(canvas, brief, Vector2(left + 4, w.pos.dy - 12.5));
      }
    }
    canvas.restore();
  }

  static Color _zoneColor(StudioGroup g) => switch (g) {
        StudioGroup.frontOffice => const Color(0xFFFFE0B2),
        StudioGroup.management => const Color(0xFFC5CAE9),
        StudioGroup.advisor => const Color(0xFFC8E6C9),
        StudioGroup.production => const Color(0xFFB3E5FC),
        StudioGroup.quality => const Color(0xFFE1BEE7),
      };
}
