import 'dart:math' as math;
import 'dart:ui' as ui;
import 'dart:ui' show Canvas, Rect;

import 'package:flutter/services.dart' show AssetBundle;

import '../widgets/agent_group/group_chat_coordinator.dart' show AgentStatus;
import 'pixel_sprites.dart';

/// Sitting = only the upper body is shown (the desk or chair hides the rest,
/// the caller clips it); standing = the whole figure, used while walking.
enum CharacterPose { sitting, standing }

/// Draws one agent's character. This is the only place that knows how
/// characters look: to change the artwork, change or replace the painter and
/// pass it to `OfficeGame(characters: ...)`.
///
/// [box] is a square [box.width] wide: the figure's feet touch the middle of
/// the bottom edge and the tallest figure is [box.height] high. Status is shown
/// by the bubble, glow and motion that the game adds around the figure.
abstract class OfficeCharacterPainter {
  const OfficeCharacterPainter();

  /// [walkPhase] (radians) is set while the character walks.
  void paint(
    Canvas canvas,
    String agentKey,
    AgentStatus? status,
    Rect box,
    CharacterPose pose, {
    double? walkPhase,
  });
}

/// The owner's character pictures (`assets/office/characters/<id>.png`):
/// one front-facing pose per agent, cropped so the feet are on the bottom
/// edge and all scaled by the same factor, so relative heights are kept.
class ImageCharacterPainter extends OfficeCharacterPainter {
  final Map<String, ui.Image> images;
  final OfficeCharacterPainter fallback;

  const ImageCharacterPainter(this.images, {this.fallback = const CodeCharacterPainter()});

  /// Height in pixels of the tallest picture file (น้องเสิร์ฟใจ / TCAS).
  static const double referenceHeight = 162;

  /// Share of the picture height (from the bottom) that is cut into a left
  /// and a right foot for the walking step.
  static const double footShare = 0.14;

  /// How far the lifted foot rises, as a share of the picture height.
  static const double footLift = 0.07;

  static const List<String> keys = [
    'serve', 'pm', 'food', 'travel', 'fortune', 'tcas', 'dev', 'graphic', 'video', 'qa', //
  ];

  /// Loads all ten pictures. Returns null if any is missing (asset folder not
  /// registered yet) so the caller keeps the code-drawn fallback.
  static Future<Map<String, ui.Image>?> load(AssetBundle bundle) async {
    try {
      final out = <String, ui.Image>{};
      for (final k in keys) {
        final data = await bundle.load('assets/office/characters/$k.png');
        final codec = await ui.instantiateImageCodec(data.buffer.asUint8List());
        out[k] = (await codec.getNextFrame()).image;
      }
      return out;
    } catch (_) {
      return null;
    }
  }

  @override
  void paint(
    Canvas canvas,
    String agentKey,
    AgentStatus? status,
    Rect box,
    CharacterPose pose, {
    double? walkPhase,
  }) {
    final img = images[agentKey];
    if (img == null) {
      fallback.paint(canvas, agentKey, status, box, pose, walkPhase: walkPhase);
      return;
    }
    final iw = img.width.toDouble(), ih = img.height.toDouble();
    final dh = box.height * ih / referenceHeight;
    final dw = dh * iw / ih;
    final left = box.center.dx - dw / 2;
    final top = box.bottom - dh;
    // Soft scaling: the pictures are painted, not sharp pixel art.
    final paint = ui.Paint()
      ..filterQuality = ui.FilterQuality.medium
      ..isAntiAlias = true;

    if (walkPhase == null) {
      canvas.drawImageRect(img, ui.Rect.fromLTWH(0, 0, iw, ih), ui.Rect.fromLTWH(left, top, dw, dh), paint);
      return;
    }

    // Walking step: the body stays, the bottom strip is cut into a left and a
    // right foot that are lifted one after the other.
    final bodyH = ih * (1 - footShare);
    final footH = ih - bodyH;
    final dBody = dh * (1 - footShare);
    final dFoot = dh - dBody;
    final s = math.sin(walkPhase);
    final liftL = s > 0 ? s * footLift * dh : 0.0;
    final liftR = s < 0 ? -s * footLift * dh : 0.0;
    canvas.drawImageRect(
      img,
      ui.Rect.fromLTWH(0, 0, iw, bodyH),
      ui.Rect.fromLTWH(left, top, dw, dBody),
      paint,
    );
    canvas.drawImageRect(
      img,
      ui.Rect.fromLTWH(0, bodyH, iw / 2, footH),
      ui.Rect.fromLTWH(left, top + dBody - liftL, dw / 2, dFoot),
      paint,
    );
    canvas.drawImageRect(
      img,
      ui.Rect.fromLTWH(iw / 2, bodyH, iw / 2, footH),
      ui.Rect.fromLTWH(left + dw / 2, top + dBody - liftR, dw / 2, dFoot),
      paint,
    );
  }
}

/// The original code-drawn busts (`pixel_sprites.dart`), kept as a fallback.
class CodeCharacterPainter extends OfficeCharacterPainter {
  const CodeCharacterPainter();

  @override
  void paint(
    Canvas canvas,
    String agentKey,
    AgentStatus? status,
    Rect box,
    CharacterPose pose, {
    double? walkPhase,
  }) {
    // Bust in the upper 78 % of the box, legs (standing) in the rest.
    final size = box.width * 0.78;
    drawCharacter(
      canvas,
      key: agentKey,
      status: status,
      origin: ui.Offset(box.center.dx - size / 2, box.top),
      px: size / spriteSize,
      legs: pose == CharacterPose.standing,
    );
  }
}
