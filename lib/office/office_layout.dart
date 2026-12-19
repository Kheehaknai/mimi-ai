import 'dart:math' as math;
import 'dart:ui';

import '../core/studio_roster.dart';

/// Everything that depends on the background picture lives in this file:
/// where each agent sits, how its lower body is cut by the desk, where a tap
/// counts, and where the department signs go. All positions are fractions
/// (0–1) of the picture, written as `pixel / pictureSize` so they can be
/// re-measured against `assets/office/office_bg.png` (1230 × 1278).
class OfficeLayout {
  OfficeLayout._();

  static const String backgroundAsset = 'assets/office/office_bg.png';
  static const double imageW = 1230;
  static const double imageH = 1278;
  static const Size imageSize = Size(imageW, imageH);

  /// Seats, in the order shown by the debug overlay (1..10).
  static const List<SeatSpec> seats = [
    // Front office: the reception desk in the middle of the building.
    SeatSpec(
      agent: 'serve',
      screen: Rect.fromLTRB(683 / imageW, 497 / imageH, 727 / imageW, 535 / imageH),
      anchor: Offset(655 / imageW, 552 / imageH),
      width: 0.072,
      clipY: 548 / imageH,
      tap: Rect.fromLTRB(585 / imageW, 440 / imageH, 830 / imageW, 610 / imageH),
    ),
    // Management: single desk, bottom middle room.
    SeatSpec(
      agent: 'pm',
      screen: Rect.fromLTRB(613 / imageW, 772 / imageH, 657 / imageW, 805 / imageH),
      anchor: Offset(633 / imageW, 868 / imageH),
      width: 0.062,
      clipY: 862 / imageH,
      tap: Rect.fromLTRB(540 / imageW, 760 / imageH, 730 / imageW, 900 / imageH),
    ),
    // Advisors, bottom-left room (long desk, two chairs).
    SeatSpec(
      agent: 'food',
      screen: Rect.fromLTRB(158 / imageW, 805 / imageH, 192 / imageW, 832 / imageH),
      anchor: Offset(170 / imageW, 902 / imageH),
      width: 0.05,
      clipY: 896 / imageH,
      tap: Rect.fromLTRB(120 / imageW, 800 / imageH, 212 / imageW, 925 / imageH),
    ),
    SeatSpec(
      agent: 'travel',
      screen: Rect.fromLTRB(225 / imageW, 805 / imageH, 257 / imageW, 832 / imageH),
      anchor: Offset(255 / imageW, 902 / imageH),
      width: 0.05,
      clipY: 896 / imageH,
      tap: Rect.fromLTRB(214 / imageW, 800 / imageH, 330 / imageW, 925 / imageH),
    ),
    // Advisors, bottom-right room (table with two stools).
    SeatSpec(
      agent: 'fortune',
      screen: Rect.fromLTRB(1002 / imageW, 812 / imageH, 1035 / imageW, 836 / imageH),
      anchor: Offset(996 / imageW, 896 / imageH),
      width: 0.05,
      clipY: 890 / imageH,
      tap: Rect.fromLTRB(950 / imageW, 800 / imageH, 1034 / imageW, 925 / imageH),
    ),
    SeatSpec(
      agent: 'tcas',
      screen: Rect.fromLTRB(1002 / imageW, 812 / imageH, 1035 / imageW, 836 / imageH),
      anchor: Offset(1072 / imageW, 896 / imageH),
      width: 0.05,
      clipY: 890 / imageH,
      tap: Rect.fromLTRB(1036 / imageW, 800 / imageH, 1130 / imageW, 925 / imageH),
    ),
    // Production: two desks in the top-left room, video on the lounge sofa.
    SeatSpec(
      agent: 'dev',
      screen: Rect.fromLTRB(283 / imageW, 182 / imageH, 330 / imageW, 212 / imageH),
      anchor: Offset(307 / imageW, 268 / imageH),
      width: 0.062,
      clipY: 262 / imageH,
      tap: Rect.fromLTRB(250 / imageW, 170 / imageH, 365 / imageW, 295 / imageH),
    ),
    SeatSpec(
      agent: 'graphic',
      screen: Rect.fromLTRB(410 / imageW, 182 / imageH, 455 / imageW, 212 / imageH),
      anchor: Offset(433 / imageW, 268 / imageH),
      width: 0.062,
      clipY: 262 / imageH,
      tap: Rect.fromLTRB(375 / imageW, 170 / imageH, 490 / imageW, 295 / imageH),
    ),
    SeatSpec(
      agent: 'video',
      anchor: Offset(385 / imageW, 505 / imageH),
      width: 0.07,
      clipY: 500 / imageH,
      tap: Rect.fromLTRB(215 / imageW, 410 / imageH, 420 / imageW, 530 / imageH),
    ),
    // Quality: top-right room.
    SeatSpec(
      agent: 'qa',
      screen: Rect.fromLTRB(893 / imageW, 178 / imageH, 935 / imageW, 208 / imageH),
      anchor: Offset(908 / imageW, 268 / imageH),
      width: 0.062,
      clipY: 262 / imageH,
      tap: Rect.fromLTRB(830 / imageW, 170 / imageH, 990 / imageW, 295 / imageH),
    ),
  ];

  /// Department signs (a group may have several rooms).
  static const List<RoomLabel> roomLabels = [
    RoomLabel(StudioGroup.production, Offset(185 / imageW, 112 / imageH)),
    RoomLabel(StudioGroup.quality, Offset(770 / imageW, 112 / imageH)),
    RoomLabel(StudioGroup.frontOffice, Offset(700 / imageW, 600 / imageH)),
    RoomLabel(StudioGroup.advisor, Offset(215 / imageW, 712 / imageH)),
    RoomLabel(StudioGroup.management, Offset(545 / imageW, 735 / imageH)),
    RoomLabel(StudioGroup.advisor, Offset(1040 / imageW, 712 / imageH)),
  ];

  static SeatSpec seatOf(String agentKey) =>
      seats.firstWhere((s) => s.agent == agentKey);

  /// The agent whose tap area contains [p] (picture fractions), if any.
  static StudioAgentSpec? hitTest(Offset p) {
    for (final s in seats) {
      if (s.tap.contains(p)) return StudioRoster.all.firstWhere((a) => a.key == s.agent);
    }
    return null;
  }
}

/// Where one agent sits.
class SeatSpec {
  /// `StudioAgentSpec.key`.
  final String agent;

  /// Bottom-center of the character sprite, as picture fractions.
  final Offset anchor;

  /// Sprite width as a fraction of the picture width (sprite is square).
  final double width;

  /// Everything below this y fraction is cut (hidden behind desk or chair).
  final double clipY;

  /// Tap area, picture fractions.
  final Rect tap;

  /// The monitor on this seat's desk (picture fractions), if one is visible.
  /// It glows while the agent is really working.
  final Rect? screen;

  const SeatSpec({
    required this.agent,
    required this.anchor,
    required this.width,
    required this.clipY,
    required this.tap,
    this.screen,
  });
}

class RoomLabel {
  final StudioGroup group;
  final Offset at;
  const RoomLabel(this.group, this.at);
}

/// Zoom and pan over the picture. [zoom] 1 = whole picture visible; the
/// picture point [center] (in picture pixels) is at the middle of the view.
class OfficeViewport {
  static const double minZoom = 1;
  static const double maxZoom = 5;

  final Size view;
  final double zoom;
  final Offset center;

  const OfficeViewport._(this.view, this.zoom, this.center);

  /// Whole picture visible and centered.
  factory OfficeViewport.fit(Size view) => OfficeViewport._(
        view,
        1,
        const Offset(OfficeLayout.imageW / 2, OfficeLayout.imageH / 2),
      );

  /// Same state in a view of another size (rotation / resize).
  factory OfficeViewport.restore(Size view, double zoom, Offset center) =>
      OfficeViewport._(view, zoom, center)._clamped();

  double get baseScale => math.min(
        view.width / OfficeLayout.imageW,
        view.height / OfficeLayout.imageH,
      );
  double get scale => baseScale * zoom;

  Offset get _viewCenter => Offset(view.width / 2, view.height / 2);

  Offset toScreen(Offset imagePoint) =>
      _viewCenter + (imagePoint - center) * scale;

  Offset toImage(Offset screenPoint) =>
      center + (screenPoint - _viewCenter) / scale;

  /// Keeps the picture covering the view when it is larger, centered when not.
  OfficeViewport _clamped() {
    final z = zoom.clamp(minZoom, maxZoom).toDouble();
    final s = baseScale * z;
    double axis(double c, double viewLen, double imgLen) {
      final visible = viewLen / s;
      if (visible >= imgLen) return imgLen / 2;
      return c.clamp(visible / 2, imgLen - visible / 2).toDouble();
    }

    return OfficeViewport._(
      view,
      z,
      Offset(
        axis(center.dx, view.width, OfficeLayout.imageW),
        axis(center.dy, view.height, OfficeLayout.imageH),
      ),
    );
  }

  /// Zoom to [newZoom] keeping the picture point under [focal] (screen) fixed.
  OfficeViewport zoomAround(Offset focal, double newZoom) {
    final p = toImage(focal);
    final z = newZoom.clamp(minZoom, maxZoom).toDouble();
    final s = baseScale * z;
    final c = p - (focal - _viewCenter) / s;
    return OfficeViewport._(view, z, c)._clamped();
  }

  /// Move the picture by [delta] screen pixels.
  OfficeViewport panBy(Offset delta) =>
      OfficeViewport._(view, zoom, center - delta / scale)._clamped();
}
