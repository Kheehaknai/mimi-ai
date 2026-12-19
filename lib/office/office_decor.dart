import 'dart:ui' as ui;

import 'package:flutter/services.dart';

import 'office_layout.dart';

/// Decorations cut from the CC0 "Pixel Office" sheet by 2dPig
/// (https://2dpig.itch.io/pixel-office). Only pieces that lane E marked
/// "ชัด" (clear) in `OBJECTS.csv` are used. See `assets/office/CREDITS.md`.
class OfficeDecor {
  OfficeDecor._();

  static const String sheetAsset = 'assets/office/PixelOfficeAssets.png';

  /// Scale applied to the 2dPig pixels (characters use 3 logical px per cell).
  static const double scale = 1.5;

  /// Loads the sheet. Returns null when it cannot be loaded (for example the
  /// asset folder is not registered in pubspec yet) so the office still draws
  /// without decorations.
  static Future<ui.Image?> load(AssetBundle bundle) async {
    try {
      final data = await bundle.load(sheetAsset);
      final codec = await ui.instantiateImageCodec(data.buffer.asUint8List());
      return (await codec.getNextFrame()).image;
    } catch (_) {
      return null;
    }
  }

  /// Wall items: source rect in the sheet and left x in the office. Bottoms
  /// sit on the wall baseline.
  static const List<DecorItem> wall = [
    DecorItem(ui.Rect.fromLTWH(59, 96, 26, 21), 8), // window (id 27)
    DecorItem(ui.Rect.fromLTWH(88, 96, 26, 21), 54), // window + orange sign (28)
    DecorItem(ui.Rect.fromLTWH(159, 108, 19, 6), 104), // digital clock (38)
    DecorItem(ui.Rect.fromLTWH(84, 70, 26, 20), 146), // whiteboard (16)
    DecorItem(ui.Rect.fromLTWH(88, 96, 26, 21), 196), // window + orange sign (28)
    DecorItem(ui.Rect.fromLTWH(59, 96, 26, 21), 242), // window (27)
  ];

  /// Floor strip items (bottoms on the floor baseline).
  static const List<DecorItem> floor = [
    DecorItem(ui.Rect.fromLTWH(65, 129, 16, 13), 6), // black cat (47)
    DecorItem(ui.Rect.fromLTWH(119, 66, 33, 15), 36), // grey sofa (14)
    DecorItem(ui.Rect.fromLTWH(116, 143, 9, 14), 94), // green bin (54)
    DecorItem(ui.Rect.fromLTWH(126, 143, 9, 14), 110), // red bin (55)
    DecorItem(ui.Rect.fromLTWH(59, 146, 24, 11), 134), // orange cat (57)
    DecorItem(ui.Rect.fromLTWH(159, 123, 24, 34), 200), // vending machine (44)
    DecorItem(ui.Rect.fromLTWH(184, 126, 24, 31), 240), // drinks machine (45)
  ];

  static void paint(ui.Canvas canvas, ui.Image sheet) {
    final paint = ui.Paint()..filterQuality = ui.FilterQuality.none;
    void draw(DecorItem it, double baseline) {
      final w = it.src.width * scale;
      final h = it.src.height * scale;
      canvas.drawImageRect(
        sheet,
        it.src,
        ui.Rect.fromLTWH(it.x, baseline - h, w, h),
        paint,
      );
    }

    for (final it in wall) {
      draw(it, OfficeLayout.wallH - 2);
    }
    final floorBase = OfficeLayout.wallH + OfficeLayout.zonesH + OfficeLayout.floorH - 2;
    for (final it in floor) {
      draw(it, floorBase);
    }
  }
}

class DecorItem {
  final ui.Rect src;
  final double x;
  const DecorItem(this.src, this.x);
}
