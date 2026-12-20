import 'dart:ui';

import '../widgets/agent_group/group_chat_coordinator.dart' show AgentStatus;
import 'office_palette.dart';

/// Original pixel characters drawn from code (lane D). No image files.
///
/// A character is a 12×12 bust (head + torso) built from a template, then
/// changed per [AgentStatus] (arms / eyes) and topped with a status bubble.
class CharacterLook {
  final Color hair;
  final Color skin;
  final Color shirt;
  final bool longHair;
  const CharacterLook({
    required this.hair,
    required this.skin,
    required this.shirt,
    this.longHair = false,
  });
}


const int spriteSize = 12;

// '.' empty, H hair, S skin, C shirt, E eye, D dark (closed eye / mouth)
const List<String> _base = [
  '...HHHHHH...',
  '..HHHHHHHH..',
  '..HSSSSSSH..',
  '..SSESSESS..',
  '..SSSSSSSS..',
  '...SSDDSS...',
  '....SSSS....',
  '..CCCCCCCC..',
  '.CCCCCCCCCC.',
  '.CCCCCCCCCC.',
  '.CCCCCCCCCC.',
  '.CCCCCCCCCC.',
];

List<List<String>> _grid(CharacterLook look, AgentStatus? status) {
  final g = [for (final r in _base) r.split('')];
  void set(int x, int y, String c) => g[y][x] = c;

  if (look.longHair) {
    for (var y = 3; y <= 7; y++) {
      set(1, y, 'H');
      set(10, y, 'H');
    }
  }
  switch (status) {
    case null:
    case AgentStatus.idle:
      break;
    case AgentStatus.thinking: // hand at the chin
      set(9, 5, 'S');
      set(10, 6, 'S');
      set(10, 7, 'C');
      set(10, 8, 'C');
    case AgentStatus.replied: // arm raised
      for (var y = 3; y <= 8; y++) {
        set(11, y, 'C');
      }
      set(11, 2, 'S');
      set(11, 1, 'S');
    case AgentStatus.error: // hands on head
      for (var y = 3; y <= 8; y++) {
        set(0, y, 'C');
        set(11, y, 'C');
      }
      set(0, 2, 'S');
      set(1, 2, 'S');
      set(11, 2, 'S');
      set(10, 2, 'S');
    case AgentStatus.timeout: // eyes closed, head down
      set(4, 3, 'S');
      set(7, 3, 'S');
      set(4, 4, 'D');
      set(7, 4, 'D');
    case AgentStatus.cancelled: // arms crossed
      for (var x = 1; x <= 10; x++) {
        set(x, 9, 'C');
      }
      set(3, 9, 'S');
      set(8, 9, 'S');
      set(4, 8, 'S');
      set(7, 8, 'S');
  }
  return g;
}

/// Draws a character with its top-left at [origin]; one template cell is
/// [px] logical pixels. Unknown status is drawn faded.
void drawCharacter(
  Canvas canvas, {
  required String key,
  required AgentStatus? status,
  required Offset origin,
  required double px,
  bool legs = false,
}) {
  final look = OfficePalette.characterLooks[key] ?? OfficePalette.fallbackLook;
  final g = _grid(look, status);
  final alpha = status == null ? 0.5 : 1.0;
  final paint = Paint();
  for (var y = 0; y < spriteSize; y++) {
    for (var x = 0; x < spriteSize; x++) {
      final c = switch (g[y][x]) {
        'H' => look.hair,
        'S' => look.skin,
        'C' => look.shirt,
        'E' => OfficePalette.spriteEye,
        'D' => OfficePalette.spriteMouth,
        _ => null,
      };
      if (c == null) continue;
      paint.color = c.withValues(alpha: alpha);
      canvas.drawRect(
        Rect.fromLTWH(origin.dx + x * px, origin.dy + y * px, px + 0.01, px + 0.01),
        paint,
      );
    }
  }
  if (legs) {
    // Two legs and shoes under the torso for the walking pose.
    final legH = px * 3.6;
    final top = origin.dy + spriteSize * px;
    paint.color = OfficePalette.legs.withValues(alpha: alpha);
    canvas.drawRect(
      Rect.fromLTWH(origin.dx + 3 * px, top, 2.4 * px, legH),
      paint,
    );
    canvas.drawRect(
      Rect.fromLTWH(origin.dx + 6.6 * px, top, 2.4 * px, legH),
      paint,
    );
    paint.color = OfficePalette.shoes.withValues(alpha: alpha);
    canvas.drawRect(
      Rect.fromLTWH(origin.dx + 2.6 * px, top + legH - px * 0.9, 3 * px, px * 0.9),
      paint,
    );
    canvas.drawRect(
      Rect.fromLTWH(origin.dx + 6.4 * px, top + legH - px * 0.9, 3 * px, px * 0.9),
      paint,
    );
  }
}


// ── Status bubbles (7×7) ──

/// Draws the bubble above a character as smooth vector shapes (Canvas only,
/// no fonts or Material icons, so tests and devices render the same):
/// white round bubble with a tail, ring and symbol in the status [color].
/// The box is 7 × 7 [px] with [origin] at its top-left. [phase] (0..3) only
/// matters for the thinking dots.
void drawBubble(
  Canvas canvas, {
  required AgentStatus? status,
  required Offset origin,
  required double px,
  required Color color,
  int phase = 3,
}) {
  final c = Offset(origin.dx + 3.5 * px, origin.dy + 3.0 * px);
  final r = 3.0 * px;
  final body = Path()
    ..addOval(Rect.fromCircle(center: c, radius: r))
    ..moveTo(c.dx - 0.9 * px, c.dy + r - 0.3 * px)
    ..lineTo(c.dx, origin.dy + 7 * px)
    ..lineTo(c.dx + 0.9 * px, c.dy + r - 0.3 * px)
    ..close();
  canvas.drawPath(body, Paint()..color = OfficePalette.bubbleFill);
  canvas.drawPath(
    body,
    Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.55 * px
      ..strokeJoin = StrokeJoin.round,
  );
  final ink = Paint()
    ..color = color
    ..style = PaintingStyle.stroke
    ..strokeWidth = 0.65 * px
    ..strokeCap = StrokeCap.round
    ..strokeJoin = StrokeJoin.round;
  final dot = Paint()..color = color;
  Offset q(double x, double y) => Offset(c.dx + x * px, c.dy + y * px);

  if (status == AgentStatus.thinking) {
    for (var i = 0; i < 3; i++) {
      if (i < phase) canvas.drawCircle(q(-1.3 + i * 1.3, 0), 0.5 * px, dot);
    }
    return;
  }
  switch (status) {
    case AgentStatus.replied: // check mark
      canvas.drawPath(
        Path()
          ..moveTo(q(-1.3, 0.1).dx, q(-1.3, 0.1).dy)
          ..lineTo(q(-0.4, 1.0).dx, q(-0.4, 1.0).dy)
          ..lineTo(q(1.4, -1.0).dx, q(1.4, -1.0).dy),
        ink,
      );
    case AgentStatus.error: // exclamation
      canvas.drawLine(q(0, -1.5), q(0, 0.4), ink);
      canvas.drawCircle(q(0, 1.3), 0.45 * px, dot);
    case AgentStatus.timeout: // clock
      canvas.drawCircle(q(0, 0), 1.6 * px, ink..strokeWidth = 0.5 * px);
      canvas.drawLine(q(0, 0), q(0, -1.0), ink);
      canvas.drawLine(q(0, 0), q(0.8, 0.4), ink);
    case AgentStatus.cancelled: // cross
      canvas.drawLine(q(-1.2, -1.2), q(1.2, 1.2), ink);
      canvas.drawLine(q(1.2, -1.2), q(-1.2, 1.2), ink);
    case null: // unknown: question mark
      canvas.drawPath(
        Path()
          ..moveTo(q(-1.1, -0.9).dx, q(-1.1, -0.9).dy)
          ..cubicTo(q(-1.1, -2.2).dx, q(-1.1, -2.2).dy, q(1.1, -2.2).dx,
              q(1.1, -2.2).dy, q(1.1, -0.9).dx, q(1.1, -0.9).dy)
          ..cubicTo(q(1.1, 0.1).dx, q(1.1, 0.1).dy, q(0, 0.3).dx, q(0, 0.3).dy,
              q(0, 0.8).dx, q(0, 0.8).dy),
        ink,
      );
      canvas.drawCircle(q(0, 1.6), 0.4 * px, dot);
    default:
      break;
  }
}
