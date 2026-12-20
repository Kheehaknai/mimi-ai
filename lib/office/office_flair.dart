import 'dart:math' as math;
import 'dart:ui';

import 'office_palette.dart';

/// Master switch for the small decorative effects above the characters
/// (sleeping "Z", chat lines, coffee cup, steam). Set to false to hide them
/// all, e.g. while recording. They are **decoration only**: animations
/// that never report real work and never contain real data or real names.
const bool kOfficeFlair = true;

/// Most flair effects drawn in one frame (keeps the office light).
const int kOfficeFlairMaxPerFrame = 8;

/// How long one chat line stays before the other partner answers (seconds).
const double kFlairChatSlot = 4;

/// Number of chat lines in the ARB files (`officeFlairChat1…N`).
const int kFlairChatLineCount = 6;

/// Which chat line is shown in time slot [slot] for the pair [pairKey].
/// Pure and deterministic (no random), so goldens are stable.
int flairChatLine(String pairKey, int slot) {
  var h = 0;
  for (final c in pairKey.codeUnits) {
    h = (h * 31 + c) & 0x7fffffff;
  }
  return (h + slot) % kFlairChatLineCount;
}

/// True when [key] is the one "speaking" in [slot]. The pair is ordered by
/// key so exactly one of the two speaks at a time.
bool flairIsSpeaker(String key, String partner, int slot) =>
    (key.compareTo(partner) < 0) == (slot.isEven);

/// Pixel pictures (1 = ink) drawn with [px]-sized squares.
const List<String> _zGrid = ['11111', '00010', '00100', '01000', '11111'];
const List<String> _noteGrid = ['00111', '00101', '00100', '11100', '11100'];
const List<String> _cupGrid = [
  '1111100',
  '1111110',
  '1111101',
  '1111110',
  '0111100',
  '1111110',
];

void _pixels(Canvas canvas, List<String> grid, Offset topLeft, double px, Color c) {
  final paint = Paint()..color = c;
  for (var y = 0; y < grid.length; y++) {
    for (var x = 0; x < grid[y].length; x++) {
      if (grid[y][x] == '1') {
        canvas.drawRect(
          Rect.fromLTWH(topLeft.dx + x * px, topLeft.dy + y * px, px, px),
          paint,
        );
      }
    }
  }
}

/// Counts how many effects were drawn in the current frame.
class FlairBudget {
  int used = 0;
  bool take() => used < kOfficeFlairMaxPerFrame && ++used > 0;
}

/// Three small "Z" rising from [head] and fading out, one after another.
/// [t] is the animation clock in seconds; [px] the pixel size on screen.
void paintSleepZ(Canvas canvas, Offset head, double t, double px) {
  const period = 3.6;
  for (var i = 0; i < 3; i++) {
    final p = ((t / period) + i / 3) % 1.0;
    final grow = 0.6 + 0.6 * p; // smaller Z first, bigger as it rises
    final size = px * grow;
    final at = Offset(
      head.dx + px * 2 + math.sin((p + i) * 5) * px * 1.2 + p * px * 4,
      head.dy - px * 3 - p * px * 16,
    );
    final alpha = (p < 0.15 ? p / 0.15 : (1 - p) / 0.85).clamp(0.0, 1.0);
    _pixels(canvas, _zGrid, at, size, OfficePalette.flairZ.withValues(alpha: alpha * 0.9));
  }
}

/// A bubble holding a small coffee cup (ordering at the chalkboard).
void paintCoffeeBubble(Canvas canvas, Offset top, double px) {
  final origin = Offset(top.dx - px * 3.5, top.dy - px * 7 - 2);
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
      ..color = OfficePalette.flairCup
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.55 * px
      ..strokeJoin = StrokeJoin.round,
  );
  final p = px * 0.52;
  _pixels(canvas, _cupGrid, Offset(c.dx - 3.5 * p, c.dy - 3 * p), p, OfficePalette.flairCup);
}

/// Steam: three soft puffs rising from [cup] and fading (sipping at the table).
void paintSteam(Canvas canvas, Offset cup, double t, double px) {
  final paint = Paint();
  for (var i = 0; i < 3; i++) {
    final p = ((t / 2.4) + i / 3) % 1.0;
    final x = cup.dx + (i - 1) * px * 1.6 + math.sin(t * 2 + i * 2) * px * 0.8;
    final y = cup.dy - p * px * 10;
    final alpha = (math.sin(p * math.pi)).clamp(0.0, 1.0) * 0.8;
    paint.color = OfficePalette.flairSteam.withValues(alpha: alpha);
    canvas.drawRect(Rect.fromLTWH(x, y, px * 1.8, px * 1.8), paint);
  }
}

/// A small music note drifting up beside a resting agent (sitting on a pouf).
void paintMusicNote(Canvas canvas, Offset head, double t, double px) {
  for (var i = 0; i < 2; i++) {
    final p = ((t / 3.0) + i / 2) % 1.0;
    final at = Offset(
      head.dx + px * 3 + math.sin((p + i) * 6) * px * 1.5,
      head.dy - px * 2 - p * px * 12,
    );
    final alpha = (p < 0.15 ? p / 0.15 : (1 - p) / 0.85).clamp(0.0, 1.0);
    _pixels(canvas, _noteGrid, at, px * 0.9, OfficePalette.flairNote.withValues(alpha: alpha * 0.95));
  }
}
