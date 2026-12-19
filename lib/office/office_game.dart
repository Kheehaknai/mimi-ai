import 'dart:ui';

import 'package:flame/components.dart';
import 'package:flame/game.dart';
import 'package:flutter/painting.dart' show TextStyle, FontWeight;

import '../core/studio_roster.dart';
import '../services/agent_activity_hub.dart' show TaskState;
import '../widgets/agent_group/group_chat_coordinator.dart' show AgentStatus;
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

  OfficeGame({
    required this.snapshot,
    required this.strings,
    this.fontFamily,
    this.fontFamilyFallback,
    this.animate = true,
  });

  void setData(OfficeSnapshot s, OfficeStrings str) {
    snapshot = s;
    strings = str;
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
    if (animate) clock += dt;
  }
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
      // Character, then the desk in front of its torso.
      drawCharacter(canvas,
          key: spec.key, status: status, origin: Offset(o.dx + 18, o.dy + 24), px: px);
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
