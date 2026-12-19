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

const _bubbleShape = [
  '.XXXXX.',
  'XXXXXXX',
  'XXXXXXX',
  'XXXXXXX',
  'XXXXXXX',
  '.XXXXX.',
  '..XX...',
];

// 5×5 glyphs drawn inside the bubble (offset 1,1).
const Map<String, List<String>> _glyphs = {
  'check': ['.....', '....#', '#..#.', '.##..', '.....'],
  'bang': ['..#..', '..#..', '..#..', '.....', '..#..'],
  'clock': ['.###.', '#.#.#', '#.###', '#...#', '.###.'],
  'cross': ['#...#', '.#.#.', '..#..', '.#.#.', '#...#'],
  'ask': ['.###.', '#...#', '...#.', '.....', '..#..'],
};

/// Draws the bubble above a character: white fill, ring and symbol in the
/// status [color]. [phase] (0..3) only matters for the thinking dots.
void drawBubble(
  Canvas canvas, {
  required AgentStatus? status,
  required Offset origin,
  required double px,
  required Color color,
  int phase = 3,
}) {
  final bg = Paint()..color = OfficePalette.bubbleFill;
  final ink = Paint()..color = color;
  void cell(Paint p, int x, int y) => canvas.drawRect(
        Rect.fromLTWH(origin.dx + x * px, origin.dy + y * px, px + 0.01, px + 0.01),
        p,
      );
  bool filled(int x, int y) =>
      x >= 0 && y >= 0 && x <= 6 && y <= 6 && _bubbleShape[y][x] == 'X';
  for (var y = 0; y < 7; y++) {
    for (var x = 0; x < 7; x++) {
      if (!filled(x, y)) continue;
      final ring = !filled(x - 1, y) ||
          !filled(x + 1, y) ||
          !filled(x, y - 1) ||
          !filled(x, y + 1);
      cell(ring ? ink : bg, x, y);
    }
  }
  if (status == AgentStatus.thinking) {
    for (var i = 0; i < 3; i++) {
      if (i < phase) cell(ink, 1 + i * 2, 3);
    }
    return;
  }
  final glyph = switch (status) {
    AgentStatus.replied => 'check',
    AgentStatus.error => 'bang',
    AgentStatus.timeout => 'clock',
    AgentStatus.cancelled => 'cross',
    _ => status == null ? 'ask' : null,
  };
  if (glyph == null) return;
  final rows = _glyphs[glyph]!;
  for (var y = 0; y < 5; y++) {
    for (var x = 0; x < 5; x++) {
      if (rows[y][x] == '#') cell(ink, x + 1, y + 1);
    }
  }
}
