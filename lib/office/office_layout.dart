import 'dart:math' as math;
import 'dart:ui';

import '../core/studio_roster.dart';

/// Everything that depends on the background picture lives in this file:
/// where each agent sits, how its lower body is cut by the desk, where a tap
/// counts, and where the department signs go. All positions are fractions
/// (0–1) of the picture, written as `pixel / pictureSize` so they can be
/// re-measured against `assets/office/office_bg.webp` (1230 × 1278).
class OfficeLayout {
  OfficeLayout._();

  static const String backgroundAsset = 'assets/office/office_bg.webp';
  static const double imageW = 1230;
  static const double imageH = 1278;
  static const Size imageSize = Size(imageW, imageH);

  /// Height of a standing figure (feet to top of head) as a fraction of the
  /// picture width. About 1.4 × the height of an office chair in the picture
  /// (a chair is ~56 px, the picture 1230 px wide); 0.06 gives 1.3 ×, but the
  /// characters were hard to read. The one place to rescale
  /// every character.
  static const double figureSize = 0.065;

  /// Seats, in the order shown by the debug overlay (1..10).
  ///
  /// This is the one place that says where everybody sits (measured on the
  /// owner's reference picture `research/office-layout-reference.webp`, which
  /// is this picture at 655 × 682; everything below is picture pixels).
  ///  * `anchor` – the chair the walkers head for (path node).
  ///  * `sit`    – where the *feet* of the seated figure are drawn. It is
  ///    higher than the chair: the figure sits behind the desk with head and
  ///    shoulders above the desk edge.
  ///  * `clipY`  – the desk's back edge; everything below it is hidden.
  static const List<SeatSpec> seats = [
    // Front office: the reception desk, serve on the left, TCAS on the right.
    SeatSpec(
      agent: 'serve',
      anchor: Offset(655 / imageW, 552 / imageH),
      sit: Offset(660 / imageW, 552 / imageH),
      clipY: 525 / imageH,
      tap: Rect.fromLTRB(585 / imageW, 440 / imageH, 700 / imageW, 610 / imageH),
    ),
    SeatSpec(
      agent: 'tcas',
      tagDy: 15,
      anchor: Offset(745 / imageW, 556 / imageH),
      sit: Offset(740 / imageW, 554 / imageH),
      clipY: 525 / imageH,
      tap: Rect.fromLTRB(700 / imageW, 440 / imageH, 830 / imageW, 610 / imageH),
    ),
    // Management: single desk, bottom middle room.
    SeatSpec(
      agent: 'pm',
      screen: Rect.fromLTRB(613 / imageW, 772 / imageH, 657 / imageW, 805 / imageH),
      anchor: Offset(633 / imageW, 868 / imageH),
      sit: Offset(635 / imageW, 828 / imageH),
      clipY: 806 / imageH,
      tap: Rect.fromLTRB(540 / imageW, 740 / imageH, 730 / imageW, 900 / imageH),
    ),
    // Advisors, bottom-left room: one long desk, two chairs.
    SeatSpec(
      agent: 'food',
      anchor: Offset(178 / imageW, 890 / imageH),
      sit: Offset(174 / imageW, 847 / imageH),
      clipY: 834 / imageH,
      tap: Rect.fromLTRB(120 / imageW, 760 / imageH, 206 / imageW, 925 / imageH),
    ),
    SeatSpec(
      agent: 'travel',
      tagDy: 15,
      anchor: Offset(244 / imageW, 890 / imageH),
      sit: Offset(238 / imageW, 854 / imageH),
      clipY: 834 / imageH,
      tap: Rect.fromLTRB(206 / imageW, 760 / imageH, 330 / imageW, 925 / imageH),
    ),
    // Bottom-right room: video at the desk, the fortune teller stands about.
    SeatSpec(
      agent: 'fortune',
      anchor: Offset(967 / imageW, 931 / imageH),
      sit: Offset(967 / imageW, 931 / imageH),
      clipY: 931 / imageH,
      stands: true,
      tap: Rect.fromLTRB(925 / imageW, 862 / imageH, 1005 / imageW, 950 / imageH),
    ),
    SeatSpec(
      agent: 'video',
      // Behind the desk like dev / graphic; the desk edge cuts him at the
      // waist so head, shoulders, camera and headphones are above the desk.
      anchor: Offset(1020 / imageW, 896 / imageH),
      sit: Offset(1023 / imageW, 838 / imageH),
      clipY: 826 / imageH,
      tap: Rect.fromLTRB(1005 / imageW, 760 / imageH, 1100 / imageW, 905 / imageH),
    ),
    // Production: two desks in the top-left room.
    SeatSpec(
      agent: 'dev',
      screen: Rect.fromLTRB(283 / imageW, 182 / imageH, 330 / imageW, 212 / imageH),
      anchor: Offset(307 / imageW, 268 / imageH),
      sit: Offset(304 / imageW, 224 / imageH),
      clipY: 207 / imageH,
      tap: Rect.fromLTRB(250 / imageW, 140 / imageH, 365 / imageW, 295 / imageH),
    ),
    SeatSpec(
      agent: 'graphic',
      screen: Rect.fromLTRB(410 / imageW, 182 / imageH, 455 / imageW, 212 / imageH),
      anchor: Offset(433 / imageW, 268 / imageH),
      sit: Offset(432 / imageW, 222 / imageH),
      clipY: 207 / imageH,
      tap: Rect.fromLTRB(375 / imageW, 140 / imageH, 490 / imageW, 295 / imageH),
    ),
    // Quality: top-right room.
    SeatSpec(
      agent: 'qa',
      screen: Rect.fromLTRB(893 / imageW, 178 / imageH, 935 / imageW, 208 / imageH),
      anchor: Offset(908 / imageW, 268 / imageH),
      sit: Offset(916 / imageW, 217 / imageH),
      clipY: 202 / imageH,
      tap: Rect.fromLTRB(830 / imageW, 130 / imageH, 990 / imageW, 295 / imageH),
    ),
  ];

  /// Department signs (a group may have several rooms).
  static const List<RoomLabel> roomLabels = [
    RoomLabel(StudioGroup.production, Offset(185 / imageW, 112 / imageH)),
    RoomLabel(StudioGroup.quality, Offset(770 / imageW, 112 / imageH)),
    RoomLabel(StudioGroup.frontOffice, Offset(700 / imageW, 600 / imageH)),
    RoomLabel(StudioGroup.advisor, Offset(215 / imageW, 712 / imageH)),
    RoomLabel(StudioGroup.management, Offset(545 / imageW, 735 / imageH)),
    // Video + fortune teller room (the owner has not confirmed the name).
    RoomLabel(StudioGroup.advisor, Offset(1040 / imageW, 712 / imageH),
        titleTh: 'สตูดิโอวิดีโอ & ดวง', titleEn: 'Video & Fortune Studio'),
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

  /// The chair the walkers head for (x = middle of the chair, y = its seat),
  /// as picture fractions. Also the path node `seat_<agent>`.
  final Offset anchor;

  /// Where the feet of the seated (or, for [stands], standing) figure are
  /// drawn, picture fractions.
  final Offset sit;

  /// Everything below this y fraction is cut (hidden behind the desk).
  final double clipY;

  /// Extra pixels the name tag hangs lower, so two neighbours' tags do not
  /// cover each other.
  final double tagDy;

  /// True for someone who has no chair: shown standing at [sit] when at home.
  final bool stands;

  /// Size multiplier on [OfficeLayout.figureSize] for this seat.
  final double scale;

  /// Tap area, picture fractions.
  final Rect tap;

  /// The monitor on this seat's desk (picture fractions), if one is visible.
  /// It glows while the agent is really working.
  final Rect? screen;

  const SeatSpec({
    required this.agent,
    required this.anchor,
    required this.sit,
    required this.clipY,
    required this.tap,
    this.screen,
    this.scale = 1,
    this.stands = false,
    this.tagDy = 0,
  });

  /// Figure height in picture pixels.
  double get sizePx => OfficeLayout.figureSize * scale * OfficeLayout.imageW;

  /// Feet of the seated figure, in picture pixels.
  Offset get sitFeet => Offset(sit.dx * OfficeLayout.imageW, sit.dy * OfficeLayout.imageH);
}

class RoomLabel {
  final StudioGroup group;
  final Offset at;

  /// Sign text that replaces the department name (Thai / English), if set.
  final String? titleTh;
  final String? titleEn;
  const RoomLabel(this.group, this.at, {this.titleTh, this.titleEn});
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
