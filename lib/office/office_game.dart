import 'dart:math' as math;
import 'dart:ui';

import 'package:flame/components.dart';
import 'package:flame/game.dart';
import 'package:flutter/painting.dart' show TextStyle, FontWeight;

import '../core/studio_roster.dart';
import '../services/agent_activity_hub.dart' show TaskState;
import '../widgets/agent_group/group_chat_coordinator.dart' show AgentStatus;
import 'office_characters.dart';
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
  final OfficeCharacterPainter characters;

  /// Animation clock; tests may fix it.
  double clock = 0;
  final bool animate;

  /// Decoded `office_bg.png`; null draws a plain background only.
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
  });

  void setData(OfficeSnapshot s, OfficeStrings str) {
    snapshot = s;
    strings = str;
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
    if (animate) clock += dt;
  }
}

class _OfficeScene extends Component with HasGameReference<OfficeGame> {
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
      _paintSeat(canvas, seat, running);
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

  void _paintSeat(Canvas canvas, SeatSpec seat, Map<String, String> running) {
    final g = game;
    final spec = StudioRoster.all.firstWhere((a) => a.key == seat.agent);
    final status = g.snapshot.statusByKey[spec.key];
    final color = OfficePalette.agent(status);
    final w = seat.width * OfficeLayout.imageW;
    final ax = seat.anchor.dx * OfficeLayout.imageW;
    final ay = seat.anchor.dy * OfficeLayout.imageH;
    final clipY = seat.clipY * OfficeLayout.imageH;

    // Soft status glow on the floor under the character.
    canvas.drawOval(
      Rect.fromCenter(center: Offset(ax, clipY), width: w * 1.15, height: w * 0.32),
      Paint()..color = color.withValues(alpha: status == null ? 0.18 : 0.38),
    );

    // Gentle bounce while thinking, a small shake on error.
    var dx = 0.0, dy = 0.0;
    if (g.animate) {
      if (status == AgentStatus.thinking) {
        dy = -math.sin(g.clock * 4).abs() * w * 0.05;
      } else if (status == AgentStatus.error) {
        dx = math.sin(g.clock * 30) * w * 0.012;
      }
    }

    canvas
      ..save()
      ..clipRect(Rect.fromLTRB(-1e5, -1e5, 1e5, clipY));
    g.characters.paint(
      canvas,
      spec.key,
      status,
      Rect.fromLTWH(ax - w / 2 + dx, ay - w + dy, w, w),
    );
    canvas.restore();

    if (running.containsKey(spec.name)) {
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
  }

  void _paintSeatOverlay(
    Canvas canvas,
    OfficeViewport vp,
    SeatSpec seat,
    Map<String, String> running,
  ) {
    final g = game;
    final spec = StudioRoster.all.firstWhere((a) => a.key == seat.agent);
    final status = g.snapshot.statusByKey[spec.key];
    final color = OfficePalette.agent(status);
    final w = seat.width * OfficeLayout.imageW;
    final top = vp.toScreen(Offset(
      seat.anchor.dx * OfficeLayout.imageW,
      seat.anchor.dy * OfficeLayout.imageH - w,
    ));

    // Bubble above the head (not for idle).
    if (status != AgentStatus.idle) {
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

    final isRunning = running.containsKey(spec.name);
    if (vp.zoom >= OfficeGame.nameZoom || isRunning) {
      final base = vp.toScreen(Offset(
        seat.anchor.dx * OfficeLayout.imageW,
        seat.clipY * OfficeLayout.imageH,
      ));
      _pill(canvas, spec.name, Offset(base.dx, base.dy + 6),
          fill: OfficePalette.nameTagFill,
          border: color,
          textColor: OfficePalette.nameTagText,
          size: 10.5);
      if (isRunning && vp.zoom >= OfficeGame.nameZoom) {
        var brief = running[spec.name]!.replaceAll('\n', ' ');
        if (brief.length > 26) brief = '${brief.substring(0, 26)}…';
        _pill(canvas, brief, Offset(base.dx, base.dy + 26),
            fill: OfficePalette.nameTagFill,
            border: OfficePalette.task(TaskState.running),
            textColor: OfficePalette.briefTagText,
            size: 9);
      }
    }
  }

  void _paintRoomSign(Canvas canvas, OfficeViewport vp, RoomLabel label) {
    final at = vp.toScreen(Offset(
      label.at.dx * OfficeLayout.imageW,
      label.at.dy * OfficeLayout.imageH,
    ));
    _pill(canvas, game.strings.groupName(label.group), at,
        fill: OfficePalette.roomSignFill,
        border: OfficePalette.zone(label.group),
        textColor: OfficePalette.roomSignText,
        size: 12,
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
    final tp = TextPaint(style: _style(size, textColor, bold: bold));
    final w = tp.getLineMetrics(text).width + 14;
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
    tp.render(canvas, text, Vector2(rect.left + 7, rect.top + 3.5));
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
      final w = s.width * OfficeLayout.imageW;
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
