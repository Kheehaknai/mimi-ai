import 'dart:ui';

import '../widgets/agent_group/group_chat_coordinator.dart' show AgentStatus;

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

/// Look per roster key (`StudioAgentSpec.key`).
const Map<String, CharacterLook> characterLooks = {
  'serve': CharacterLook(hair: Color(0xFF5D4037), skin: Color(0xFFF1C27D), shirt: Color(0xFFE91E63), longHair: true),
  'pm': CharacterLook(hair: Color(0xFF263238), skin: Color(0xFFE0AC69), shirt: Color(0xFF3949AB)),
  'food': CharacterLook(hair: Color(0xFF8D6E63), skin: Color(0xFFFFDBAC), shirt: Color(0xFFFF7043), longHair: true),
  'travel': CharacterLook(hair: Color(0xFF4E342E), skin: Color(0xFFC68642), shirt: Color(0xFF26A69A)),
  'fortune': CharacterLook(hair: Color(0xFF6A1B9A), skin: Color(0xFFF1C27D), shirt: Color(0xFF7E57C2), longHair: true),
  'tcas': CharacterLook(hair: Color(0xFF212121), skin: Color(0xFFE0AC69), shirt: Color(0xFF1E88E5)),
  'dev': CharacterLook(hair: Color(0xFF37474F), skin: Color(0xFFFFDBAC), shirt: Color(0xFF546E7A)),
  'graphic': CharacterLook(hair: Color(0xFFE53935), skin: Color(0xFFF1C27D), shirt: Color(0xFFFDD835), longHair: true),
  'video': CharacterLook(hair: Color(0xFF111111), skin: Color(0xFF8D5524), shirt: Color(0xFF8E24AA)),
  'qa': CharacterLook(hair: Color(0xFF9E9E9E), skin: Color(0xFFE0AC69), shirt: Color(0xFF2E7D32)),
};

const CharacterLook _fallbackLook = CharacterLook(
  hair: Color(0xFF424242),
  skin: Color(0xFFE0AC69),
  shirt: Color(0xFF757575),
);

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
}) {
  final look = characterLooks[key] ?? _fallbackLook;
  final g = _grid(look, status);
  final alpha = status == null ? 0.5 : 1.0;
  final paint = Paint();
  for (var y = 0; y < spriteSize; y++) {
    for (var x = 0; x < spriteSize; x++) {
      final c = switch (g[y][x]) {
        'H' => look.hair,
        'S' => look.skin,
        'C' => look.shirt,
        'E' => const Color(0xFF222222),
        'D' => const Color(0xFF6D3F2A),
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

const Map<String, List<String>> _glyphs = {
  'check': ['.......', '.......', '.....#.', '#...#..', '.#.#...', '..#....', '.......'],
  'bang': ['...#...', '...#...', '...#...', '...#...', '.......', '...#...', '.......'],
  'clock': ['..###..', '.#.#.#.', '.#.##.#', '.#...#.', '..###..', '.......', '.......'],
  'cross': ['.......', '.#...#.', '..#.#..', '...#...', '..#.#..', '.#...#.', '.......'],
  'ask': ['..###..', '.#...#.', '....#..', '...#...', '.......', '...#...', '.......'],
};

/// Draws the bubble above a character. [phase] (0..2) only matters for the
/// thinking dots.
void drawBubble(
  Canvas canvas, {
  required AgentStatus? status,
  required Offset origin,
  required double px,
  required Color color,
  int phase = 3,
}) {
  final bg = Paint()..color = const Color(0xFFFFFFFF);
  final edge = Paint()..color = color;
  void cell(Paint p, int x, int y) => canvas.drawRect(
        Rect.fromLTWH(origin.dx + x * px, origin.dy + y * px, px + 0.01, px + 0.01),
        p,
      );
  for (var y = 0; y < 7; y++) {
    for (var x = 0; x < 7; x++) {
      if (_bubbleShape[y][x] == 'X') cell(bg, x, y);
    }
  }
  // outline: cells of the shape touching empty space
  for (var y = 0; y < 7; y++) {
    for (var x = 0; x < 7; x++) {
      if (_bubbleShape[y][x] != 'X') continue;
      bool empty(int xx, int yy) =>
          xx < 0 || yy < 0 || xx > 6 || yy > 6 || _bubbleShape[yy][xx] != 'X';
      if (empty(x - 1, y) || empty(x + 1, y) || empty(x, y - 1) || empty(x, y + 1)) {
        // draw only a thin frame so the glyph stays readable
        final r = Rect.fromLTWH(origin.dx + x * px, origin.dy + y * px, px + 0.01, px + 0.01);
        canvas.drawRect(r, edge..color = color.withValues(alpha: 0.35));
      }
    }
  }
  edge.color = color;
  if (status == AgentStatus.thinking) {
    for (var i = 0; i < 3; i++) {
      if (i < phase) cell(edge, 1 + i * 2, 3);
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
  if (glyph == null) return; // idle: empty bubble is not drawn by the caller
  final rows = _glyphs[glyph]!;
  for (var y = 0; y < 7; y++) {
    for (var x = 0; x < 7; x++) {
      if (rows[y][x] == '#') cell(edge, x, y);
    }
  }
}
