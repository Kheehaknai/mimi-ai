import 'dart:ui';

import '../core/studio_roster.dart';

/// Logical office coordinates (independent of the screen size) and the fit
/// transform shared by the Flame scene and tap hit-testing.
class OfficeLayout {
  OfficeLayout._();

  static const double width = 300;
  /// Decorative wall strip above the zones and floor strip below them.
  static const double wallH = 34;
  static const double floorH = 54;
  static const double zonesH = 318;
  static const double height = wallH + zonesH + floorH;
  static const double slotW = 72;
  static const double slotH = 80;
  static const double zoneH = 100;

  /// Zone panels: (group, x, y, width). Desks are placed inside, left to right.
  static const List<ZoneSpec> zones = [
    ZoneSpec(StudioGroup.frontOffice, 0, wallH + 0, 144),
    ZoneSpec(StudioGroup.management, 156, wallH + 0, 144),
    ZoneSpec(StudioGroup.advisor, 0, wallH + 106, 300),
    ZoneSpec(StudioGroup.production, 0, wallH + 212, 216),
    ZoneSpec(StudioGroup.quality, 222, wallH + 212, 78),
  ];

  static ZoneSpec zoneOf(StudioGroup g) => zones.firstWhere((z) => z.group == g);

  /// Top-left of the desk slot of a roster member.
  static Offset slotOrigin(StudioAgentSpec spec) {
    final zone = zoneOf(spec.group);
    final inGroup = StudioRoster.all.where((a) => a.group == spec.group).toList();
    final i = inGroup.indexOf(spec);
    final usedW = inGroup.length * slotW;
    final startX = zone.x + (zone.w - usedW) / 2;
    return Offset(startX + i * slotW, zone.y + 18);
  }

  /// Scale and offset that fit the logical office into [size], centered.
  static ({double scale, Offset offset}) fit(Size size) {
    final s = (size.width / width) < (size.height / height)
        ? size.width / width
        : size.height / height;
    return (
      scale: s,
      offset: Offset((size.width - width * s) / 2, (size.height - height * s) / 2),
    );
  }

  /// The roster member whose desk slot contains the screen point [p], if any.
  static StudioAgentSpec? hitTest(Size size, Offset p) {
    final f = fit(size);
    final lx = (p.dx - f.offset.dx) / f.scale;
    final ly = (p.dy - f.offset.dy) / f.scale;
    for (final spec in StudioRoster.all) {
      final o = slotOrigin(spec);
      if (Rect.fromLTWH(o.dx, o.dy, slotW, slotH).contains(Offset(lx, ly))) return spec;
    }
    return null;
  }
}

class ZoneSpec {
  final StudioGroup group;
  final double x, y, w;
  const ZoneSpec(this.group, this.x, this.y, this.w);
}
