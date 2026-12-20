import 'dart:math' as math;
import 'dart:ui';

import 'package:flame/components.dart';
import 'package:flame/game.dart';
import 'package:flutter/painting.dart'
    show FontWeight, TextDirection, TextPainter, TextSpan, TextStyle;

import '../core/studio_roster.dart';
import '../services/agent_activity_hub.dart' show TaskState;
import '../widgets/agent_group/group_chat_coordinator.dart' show AgentStatus;
import 'office_characters.dart';
import 'office_activities.dart';
import 'office_crowd.dart';
import 'office_layout.dart';
import 'office_palette.dart';
import 'office_paths.dart';
import 'office_snapshot.dart';
import 'office_strings.dart';
import 'pixel_sprites.dart' show drawBubble;

/// Flame game that draws the office picture and the team on top of it.
///
/// Layers, bottom to top: background picture → status glow and characters
/// (picture space, they zoom with the picture) → status bubbles, room signs
/// and name tags (screen space, constant size). It only draws what the
/// snapshot says: the bubble follows the real `AgentStatus` and a desk is
/// outlined only while a real task for that agent is running.
class OfficeGame extends FlameGame {
  OfficeSnapshot snapshot;
  OfficeStrings strings;
  final String? fontFamily;
  final List<String>? fontFamilyFallback;
  OfficeCharacterPainter characters;

  /// Who is where (sitting, strolling, delivering). Tests may inject a seeded
  /// crowd and advance it by hand.
  final OfficeCrowd crowd;

  /// Animation clock; tests may fix it.
  double clock = 0;
  final bool animate;

  /// Decoded `office_bg.webp`; null draws a plain background only.
  Image? background;

  /// Zoom / pan state, set by the widget that owns the gestures.
  double viewZoom = 1;
  Offset viewCenter = const Offset(OfficeLayout.imageW / 2, OfficeLayout.imageH / 2);

  /// Tests only: draw seat anchors, clip lines and tap areas with numbers.
  final bool debugSeats;

  /// Tests only: draw obstacles, walkways and nodes.
  final bool debugPaths;

  /// Name tags appear from this zoom; below it only bubbles are shown.
  static const double nameZoom = 1.6;

  OfficeGame({
    required this.snapshot,
    required this.strings,
    this.fontFamily,
    this.fontFamilyFallback,
    this.animate = true,
    this.background,
    this.debugSeats = false,
    this.debugPaths = false,
    this.characters = const CodeCharacterPainter(),
    OfficeCrowd? crowd,
  }) : crowd = crowd ?? OfficeCrowd() {
    this.crowd.sync(snapshot);
  }

  void setData(OfficeSnapshot s, OfficeStrings str) {
    snapshot = s;
    strings = str;
    crowd.sync(s);
  }

  OfficeViewport get viewport =>
      OfficeViewport.restore(Size(size.x, size.y), viewZoom, viewCenter);

  @override
  Color backgroundColor() => OfficePalette.sceneBackground;

  @override
  Future<void> onLoad() async {
    await add(_OfficeScene());
  }

  @override
  void update(double dt) {
    super.update(dt);
    if (animate) {
      clock += dt;
      crowd.update(dt);
    }
  }

  /// Body language of a seated agent for each of the six statuses (and
  /// unknown). Pure, so a test can check that every status moves differently:
  ///  * idle – breathing and now and then a small turn of the head
  ///  * thinking – bobs up and down quickly (working)
  ///  * replied – nods once every few seconds
  ///  * error – shakes sideways
  ///  * timeout – slumped over the desk, not moving
  ///  * cancelled – droops slightly and stays still (also drawn desaturated)
  ///  * unknown (null) – same as idle: no "?" bubble, normal resting life
  static ({double dx, double dy, double rot, double sy}) seatedMotion(
    AgentStatus? status, {
    required double t,
    required double clock,
    required double w,
    required double seed,
    bool animate = true,
  }) {
    var dx = 0.0, dy = 0.0, rot = 0.0, sy = 1.0;
    switch (status) {
      case AgentStatus.timeout:
        rot = 0.2;
        dy = w * 0.04;
      case AgentStatus.cancelled:
        rot = -0.07;
        dy = w * 0.02;
      case _ when !animate:
        break;
      case AgentStatus.thinking:
        sy = 1 + 0.012 * math.sin(t * 1.8);
        dy = -math.sin(clock * 4 + seed).abs() * w * 0.03;
      case AgentStatus.error:
        sy = 1 + 0.012 * math.sin(t * 1.8);
        dx = math.sin(clock * 30) * w * 0.012;
      case AgentStatus.replied:
        sy = 1 + 0.012 * math.sin(t * 1.8);
        final p = (t % 4.0) / 0.6;
        if (p < 1) {
          dy = -math.sin(p * math.pi) * w * 0.03;
          rot = math.sin(p * math.pi) * 0.05;
        }
      default: // idle, and unknown (no task yet) which rests the same way
        sy = 1 + 0.012 * math.sin(t * 1.8);
        final period = 7 + (seed % 3);
        final phase = t % period;
        if (phase < 0.7) rot = math.sin(phase / 0.7 * math.pi) * 0.04;
    }
    return (dx: dx, dy: dy, rot: rot, sy: sy);
  }
}

class _OfficeScene extends Component with HasGameReference<OfficeGame> {
  /// Laid-out tag texts, reused every frame (text layout is the costliest part
  /// of drawing a tag). Cleared when it grows, e.g. during a long pinch zoom.
  final Map<String, TextPainter> _tagText = {};

  TextPainter _tagPainter(String text, double size, Color c, bool bold) {
    final key = '$text|${size.toStringAsFixed(2)}|${c.toARGB32()}|$bold|${game.fontFamily}';
    var tp = _tagText[key];
    if (tp == null) {
      if (_tagText.length > 150) _tagText.clear();
      tp = TextPainter(
        text: TextSpan(text: text, style: _style(size, c, bold: bold)),
        textDirection: TextDirection.ltr,
      )..layout();
      _tagText[key] = tp;
    }
    return tp;
  }

  TextStyle _style(double size, Color c, {bool bold = false}) => TextStyle(
        fontSize: size,
        color: c,
        fontFamily: game.fontFamily,
        fontFamilyFallback: game.fontFamilyFallback,
        fontWeight: bold ? FontWeight.w700 : FontWeight.w400,
      );

  @override
  void render(Canvas canvas) {
    final g = game;
    final vp = g.viewport;
    final origin = vp.toScreen(Offset.zero);
    final running = <String, String>{
      for (final t in g.snapshot.tasks)
        if (t.state == TaskState.running) t.agentName: t.brief,
    };
    final seated = [
      for (final s in OfficeLayout.seats)
        if (g.crowd.actor(s.agent).sitting && !s.stands) s,
    ]..sort((a, b) => a.anchor.dy.compareTo(b.anchor.dy));
    final standing = [
      for (final s in OfficeLayout.seats)
        if (!g.crowd.actor(s.agent).sitting || s.stands) s,
    ]..sort((a, b) => g.crowd
        .actor(a.agent)
        .pos
        .dy
        .compareTo(g.crowd.actor(b.agent).pos.dy));

    // ── Picture space ──
    canvas
      ..save()
      ..translate(origin.dx, origin.dy)
      ..scale(vp.scale);
    final bg = g.background;
    if (bg != null) {
      canvas.drawImage(bg, Offset.zero, Paint()..filterQuality = FilterQuality.medium);
    }
    for (final seat in OfficeLayout.seats) {
      _paintScreen(canvas, seat);
    }
    for (final seat in seated) {
      _paintSitting(canvas, seat);
    }
    for (final seat in standing) {
      _paintStanding(canvas, seat);
    }
    for (final seat in OfficeLayout.seats) {
      _paintRunningRing(canvas, seat, running);
    }
    if (g.debugSeats) _paintDebug(canvas);
    if (g.debugPaths) _paintDebugPaths(canvas);
    canvas.restore();

    // ── Screen space ──
    for (final label in OfficeLayout.roomLabels) {
      _paintRoomSign(canvas, vp, label);
    }
    for (final seat in OfficeLayout.seats) {
      _paintSeatOverlay(canvas, vp, seat, running);
    }
  }

  StudioAgentSpec _spec(SeatSpec seat) =>
      StudioRoster.all.firstWhere((a) => a.key == seat.agent);

  /// Per-seat constant that desynchronises the idle motions.
  double _offset(SeatSpec seat) => OfficeLayout.seats.indexOf(seat) * 1.37;

  /// Cancelled agents are only slightly desaturated (28 %): brightness and
  /// colour of hair and clothes stay, and nothing turns transparent. The
  /// bubble above the head carries the status.
  static const double _cancelSaturation = 0.72;
  static final List<double> _grayMatrix = _saturationMatrix(_cancelSaturation);

  static List<double> _saturationMatrix(double s) {
    const lr = 0.2126, lg = 0.7152, lb = 0.0722;
    final i = 1 - s;
    return [
      lr * i + s, lg * i, lb * i, 0, 0, //
      lr * i, lg * i + s, lb * i, 0, 0,
      lr * i, lg * i, lb * i + s, 0, 0,
      0, 0, 0, 1, 0,
    ];
  }

  void _beginLook(Canvas canvas, AgentStatus? status, Rect bounds) {
    if (status == AgentStatus.cancelled) {
      canvas.saveLayer(
        bounds,
        Paint()..colorFilter = ColorFilter.matrix(_grayMatrix),
      );
    } else {
      canvas.save();
    }
  }

  /// The monitor glows only while the agent really works (thinking).
  void _paintScreen(Canvas canvas, SeatSpec seat) {
    final g = game;
    final r = seat.screen;
    if (r == null) return;
    final spec = _spec(seat);
    final actor = g.crowd.actor(seat.agent);
    if (!actor.sitting || g.snapshot.statusByKey[spec.key] != AgentStatus.thinking) {
      return;
    }
    final flicker = g.animate
        ? 0.30 + 0.22 * (0.5 + 0.5 * math.sin(g.clock * 9 + _offset(seat) * 3))
        : 0.42;
    canvas.drawRect(
      Rect.fromLTRB(
        r.left * OfficeLayout.imageW,
        r.top * OfficeLayout.imageH,
        r.right * OfficeLayout.imageW,
        r.bottom * OfficeLayout.imageH,
      ),
      Paint()..color = OfficePalette.screenGlow.withValues(alpha: flicker),
    );
  }

  void _paintSitting(Canvas canvas, SeatSpec seat) {
    final g = game;
    final spec = _spec(seat);
    final status = g.snapshot.statusByKey[spec.key];
    final color = OfficePalette.agent(status);
    final w = seat.sizePx;
    final ax = seat.sitFeet.dx;
    final clipY = seat.clipY * OfficeLayout.imageH;
    final feetY = seat.sitFeet.dy;
    final t = g.clock + _offset(seat);

    // Soft status glow on the floor under the character.
    canvas.drawOval(
      Rect.fromCenter(center: Offset(ax, clipY), width: w * 0.9, height: w * 0.26),
      Paint()..color = color.withValues(alpha: status == null ? 0.18 : 0.38),
    );

    final m = OfficeGame.seatedMotion(
      status,
      t: t,
      clock: g.clock,
      w: w,
      seed: _offset(seat),
      animate: g.animate,
    );
    final dx = m.dx, dy = m.dy, rot = m.rot, sy = m.sy;

    _beginLook(canvas, status, Rect.fromLTWH(ax - w, feetY - w * 1.5, w * 2, w * 2));
    canvas.clipRect(Rect.fromLTRB(-1e5, -1e5, 1e5, clipY));
    canvas
      ..translate(ax + dx, clipY + dy)
      ..rotate(rot)
      ..scale(1, sy)
      ..translate(-ax, -clipY);
    g.characters.paint(
      canvas,
      spec.key,
      status,
      Rect.fromLTWH(ax - w / 2, feetY - w, w, w),
      CharacterPose.sitting,
    );
    canvas.restore();
  }

  void _paintStanding(Canvas canvas, SeatSpec seat) {
    final g = game;
    final spec = _spec(seat);
    final actor = g.crowd.actor(seat.agent);
    final status = g.snapshot.statusByKey[spec.key];
    final w = seat.sizePx;
    final walking = actor.walking;
    final phase = actor.walkPhase;

    final bob = walking ? math.sin(phase).abs() : 0.0;
    final tilt = walking ? math.sin(phase) * 0.09 : 0.0;
    final sy = walking
        ? 1 + 0.045 * math.sin(phase * 2)
        : 1 + 0.012 * math.sin((g.clock + _offset(seat)) * 1.8);

    // Shadow under the feet (shrinks a little while the body is up).
    if (!(actor.mode == ActorMode.atSpot && actor.activity == ActivityKind.sofa)) {
      canvas.drawOval(
      Rect.fromCenter(
        center: actor.pos,
        width: w * (0.62 - 0.08 * bob),
        height: w * 0.14,
      ),
      Paint()..color = OfficePalette.shadow,
      );
    }

    _beginLook(
      canvas,
      status,
      Rect.fromCenter(center: actor.pos.translate(0, -w * 0.5), width: w * 2, height: w * 2),
    );
    // The figure faces the viewer and is not mirrored, so things it holds
    // stay in the right hand. The one exception: at a chat / pouf / cafe spot
    // it turns to face its partner (never for the three who hold an item).
    final activity = actor.mode == ActorMode.atSpot ? actor.activity : null;
    final mirror = activity != null &&
        activity != ActivityKind.sofa &&
        actor.facingLeft &&
        !OfficeActivities.neverMirror.contains(spec.key);
    canvas.translate(actor.pos.dx, actor.pos.dy - bob * w * 0.07);
    if (activity == ActivityKind.sofa) {
      // Lying on the sofa: turned onto its side, head to one side.
      final headRight = OfficeLayout.seats.indexOf(seat).isEven;
      // Turned exactly 90° about the middle of the body, so the body lies flat
      // on the cushion with its centre at the spot (feet y − half a figure).
      canvas
        ..translate(0, -w * 0.5)
        ..rotate(headRight ? OfficeActivities.lieAngle : -OfficeActivities.lieAngle)
        ..translate(0, w * 0.5);
    } else {
      canvas
        ..rotate(tilt)
        ..scale(mirror ? -1.0 : 1.0, sy);
    }
    g.characters.paint(
      canvas,
      spec.key,
      status,
      Rect.fromLTWH(-w / 2, -w, w, w),
      CharacterPose.standing,
      walkPhase: walking ? phase : null,
    );
    canvas.restore();
  }

  void _paintRunningRing(Canvas canvas, SeatSpec seat, Map<String, String> running) {
    if (!running.containsKey(_spec(seat).name)) return;
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTRB(
          seat.tap.left * OfficeLayout.imageW,
          seat.tap.top * OfficeLayout.imageH,
          seat.tap.right * OfficeLayout.imageW,
          seat.tap.bottom * OfficeLayout.imageH,
        ),
        const Radius.circular(14),
      ),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 4
        ..color = OfficePalette.task(TaskState.running),
    );
  }

  double _spotTagDy(OfficeActor a) =>
      a.mode == ActorMode.atSpot ? (OfficeActivities.tagDy[a.spotNode] ?? 0) : 0;

  /// Top of the head in picture pixels (seated, standing or lying).
  Offset _headTopImg(SeatSpec seat) {
    final actor = game.crowd.actor(seat.agent);
    final w = seat.sizePx;
    if (actor.sitting && !seat.stands) return Offset(seat.sitFeet.dx, seat.sitFeet.dy - w);
    final lying = actor.mode == ActorMode.atSpot && actor.activity == ActivityKind.sofa;
    return actor.pos.translate(0, lying ? -w * 0.7 : -w);
  }

  /// Screen rectangle of the status bubble above [seat]'s head, or null when
  /// none is shown (idle and not chatting).
  Rect? _bubbleBox(OfficeViewport vp, SeatSpec seat) {
    final g = game;
    final spec = _spec(seat);
    final status = g.snapshot.statusByKey[spec.key];
    if ((status == null || status == AgentStatus.idle) && !g.crowd.isChatting(spec.key)) {
      return null;
    }
    final top = vp.toScreen(_headTopImg(seat));
    final cell = 3.0 + 0.6 * math.min(vp.zoom, 3);
    return Rect.fromLTWH(top.dx - cell * 3.5, top.dy - cell * 7 - 2, cell * 7, cell * 7);
  }

  void _paintSeatOverlay(
    Canvas canvas,
    OfficeViewport vp,
    SeatSpec seat,
    Map<String, String> running,
  ) {
    final g = game;
    final spec = _spec(seat);
    final actor = g.crowd.actor(seat.agent);
    final status = g.snapshot.statusByKey[spec.key];
    final color = OfficePalette.agent(status);

    // Head top and feet depend on whether the agent sits or stands.
    final seated = actor.sitting && !seat.stands;
    final headTopImg = _headTopImg(seat);
    final feetImg =
        seated ? Offset(seat.sitFeet.dx, seat.clipY * OfficeLayout.imageH) : actor.pos;
    final top = vp.toScreen(headTopImg);

    // Bubble above the head (not for idle).
    // A chat shows only grey "..." (a picture of talking, never text).
    final chatting = g.crowd.isChatting(spec.key);
    if (chatting) {
      final cell = 3.0 + 0.6 * math.min(vp.zoom, 3);
      drawBubble(
        canvas,
        status: AgentStatus.thinking,
        origin: Offset(top.dx - cell * 3.5, top.dy - cell * 7 - 2),
        px: cell,
        color: OfficePalette.chatBubble,
        phase: g.animate ? (g.clock * 1.5).floor() % 4 : 3,
      );
    } else if (status != null && status != AgentStatus.idle) {
      // Bubbles keep a readable size but grow a little with the zoom.
      final cell = 3.0 + 0.6 * math.min(vp.zoom, 3);
      final phase = g.animate ? (g.clock * 2).floor() % 4 : 3;
      drawBubble(
        canvas,
        status: status,
        origin: Offset(top.dx - cell * 3.5, top.dy - cell * 7 - 2),
        px: cell,
        color: color,
        phase: phase,
      );
    }

    final carrying = actor.mode == ActorMode.delivering ||
        actor.mode == ActorMode.handingOver ||
        actor.mode == ActorMode.returning;
    final isRunning = running.containsKey(spec.name);
    if (vp.zoom >= OfficeGame.nameZoom || isRunning || carrying) {
      final base = vp.toScreen(feetImg);
      _pill(canvas, spec.name, Offset(base.dx, base.dy + 6 + seat.tagDy + _spotTagDy(actor)),
          fill: OfficePalette.nameTagFill,
          border: color,
          textColor: OfficePalette.nameTagText,
          size: 10.5);
      final brief = actor.mode == ActorMode.handingOver
          ? actor.brief
          : (isRunning && vp.zoom >= OfficeGame.nameZoom ? running[spec.name] : null);
      if (brief != null) {
        var text = brief.replaceAll('\n', ' ');
        if (text.length > 26) text = '${text.substring(0, 26)}…';
        _pill(canvas, text, Offset(base.dx, base.dy + 26 + seat.tagDy + _spotTagDy(actor)),
            fill: OfficePalette.nameTagFill,
            border: OfficePalette.task(TaskState.running),
            textColor: OfficePalette.briefTagText,
            size: 9);
      }
    }
  }

  void _paintRoomSign(Canvas canvas, OfficeViewport vp, RoomLabel label) {
    var at = vp.toScreen(Offset(
      label.at.dx * OfficeLayout.imageW,
      label.at.dy * OfficeLayout.imageH,
    ));
    final text =
        (game.strings.th ? label.titleTh : label.titleEn) ?? game.strings.groupName(label.group);
    const size = 12.0;
    final w = _tagPainter(text, size, OfficePalette.roomSignText, true).width + 14;
    const h = size + 8;
    // Keep the sign clear of every status bubble: slide it up above any
    // bubble it would cover (signs are only labels, bubbles carry status).
    final bubbles = [
      for (final s in OfficeLayout.seats) ?_bubbleBox(vp, s),
    ];
    for (var pass = 0; pass < 4; pass++) {
      final rect = Rect.fromCenter(center: at, width: w, height: h).inflate(2);
      final hit = bubbles.where(rect.overlaps).toList();
      if (hit.isEmpty) break;
      final topMost = hit.map((b) => b.top).reduce(math.min);
      at = Offset(at.dx, topMost - 4 - h / 2 - 2);
    }
    _pill(
        canvas,
        text,
        at,
        fill: OfficePalette.roomSignFill,
        border: OfficePalette.zone(label.group),
        textColor: OfficePalette.roomSignText,
        size: size,
        bold: true,
        borderWidth: 2);
  }

  /// A rounded text tag centered horizontally at [at.dx], top at [at.dy] for
  /// name tags (`topAnchored`) or centered for room signs.
  void _pill(
    Canvas canvas,
    String text,
    Offset at, {
    required Color fill,
    required Color border,
    required Color textColor,
    required double size,
    bool bold = false,
    double borderWidth = 1.2,
  }) {
    final tp = _tagPainter(text, size, textColor, bold);
    final w = tp.width + 14;
    final h = size + 8;
    // Room signs are centered on [at]; tags hang below it. Both use the same
    // box: top-left = at - (w/2, h/2) for signs, at - (w/2, 0) for tags.
    final centered = bold;
    final rect = Rect.fromLTWH(
      at.dx - w / 2,
      centered ? at.dy - h / 2 : at.dy,
      w,
      h,
    );
    final r = RRect.fromRectAndRadius(rect, Radius.circular(h / 2));
    canvas.drawRRect(r, Paint()..color = fill.withValues(alpha: 0.94));
    canvas.drawRRect(
      r,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = borderWidth
        ..color = border,
    );
    tp.paint(canvas, Offset(rect.left + 7, rect.top + 3.5));
  }

  void _paintDebug(Canvas canvas) {
    final tapPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3
      ..color = OfficePalette.debugTap;
    final clipPaint = Paint()
      ..strokeWidth = 3
      ..color = OfficePalette.debugClip;
    for (var i = 0; i < OfficeLayout.seats.length; i++) {
      final s = OfficeLayout.seats[i];
      final tap = Rect.fromLTRB(
        s.tap.left * OfficeLayout.imageW,
        s.tap.top * OfficeLayout.imageH,
        s.tap.right * OfficeLayout.imageW,
        s.tap.bottom * OfficeLayout.imageH,
      );
      canvas.drawRect(tap, tapPaint);
      final ax = s.anchor.dx * OfficeLayout.imageW;
      final ay = s.anchor.dy * OfficeLayout.imageH;
      final cy = s.clipY * OfficeLayout.imageH;
      final w = s.sizePx;
      canvas.drawLine(Offset(ax - w / 2, cy), Offset(ax + w / 2, cy), clipPaint);
      canvas.drawCircle(Offset(ax, ay), 4, Paint()..color = OfficePalette.debugTap);
      final tp = TextPaint(
        style: _style(26, OfficePalette.debugText).copyWith(
          background: Paint()..color = OfficePalette.debugTextBack,
        ),
      );
      tp.render(canvas, '${i + 1} ${s.agent}', Vector2(tap.left + 2, tap.top + 2));
    }
  }

  void _paintDebugPaths(Canvas canvas) {
    final fill = Paint()..color = OfficePalette.debugObstacle;
    final edge = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2
      ..color = OfficePalette.debugObstacleEdge;
    for (final r in OfficePaths.obstacles) {
      canvas.drawRect(r, fill);
      canvas.drawRect(r, edge);
    }
    for (final e in OfficePaths.edges) {
      canvas.drawLine(
        OfficePaths.position(e.$1)!,
        OfficePaths.position(e.$2)!,
        Paint()
          ..strokeWidth = 5
          ..color = OfficePaths.isSitEdge(e)
              ? OfficePalette.debugSitEdge
              : OfficePalette.debugEdge,
      );
    }
    final tp = TextPaint(
      style: _style(15, OfficePalette.debugText).copyWith(
        background: Paint()..color = OfficePalette.debugTextBack,
      ),
    );
    final ids = <String>[
      ...OfficePaths.nodes.keys,
      for (final s in OfficeLayout.seats) 'seat_${s.agent}',
    ];
    for (final id in ids) {
      final p = OfficePaths.position(id)!;
      canvas.drawCircle(p, 7, Paint()..color = OfficePalette.debugNode);
      tp.render(canvas, id, Vector2(p.dx + 8, p.dy - 8));
    }
  }
}
