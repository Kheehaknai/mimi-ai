import 'dart:ui';

import '../widgets/agent_group/group_chat_coordinator.dart' show AgentStatus;
import 'pixel_sprites.dart';

/// Draws one agent's character inside [box] (a square). This is the only
/// place that knows how characters look: to switch from code-drawn busts to
/// the owner's character pictures, add another implementation and pass it to
/// `OfficeGame(characters: ...)`. The status is passed along but the
/// pictures have a single pose, so status is shown by the bubble, the glow
/// and the bounce that the game draws around the character.
abstract class OfficeCharacterPainter {
  const OfficeCharacterPainter();

  /// [box] is where the sprite goes. Anything below the seat's clip line is
  /// cut by the caller.
  void paint(Canvas canvas, String agentKey, AgentStatus? status, Rect box);
}

/// The original characters drawn from code (`pixel_sprites.dart`).
class CodeCharacterPainter extends OfficeCharacterPainter {
  const CodeCharacterPainter();

  @override
  void paint(Canvas canvas, String agentKey, AgentStatus? status, Rect box) {
    drawCharacter(
      canvas,
      key: agentKey,
      status: status,
      origin: box.topLeft,
      px: box.width / spriteSize,
    );
  }
}
