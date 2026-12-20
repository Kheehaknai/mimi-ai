import 'dart:collection';
import 'dart:math' as math;
import 'dart:ui';

import 'office_activities.dart';
import 'office_layout.dart';

/// Walkways on `assets/office/office_bg.webp`, in **picture pixels** (the same
/// 1230 × 1278 space as the picture). A character only ever moves along the
/// edges of this graph, and every edge is checked against [obstacles] by
/// `test/office/office_paths_test.dart`, so nobody walks through a desk, chair,
/// sofa, plant or wall.
///
/// Naming: `seat_<key>` the chair (feet position when sitting), `st_<key>` the
/// spot beside the chair where the character stands up, `d*` doors, `k*`
/// corridors, `h*` hall, `l*` lobby, `w_*` / `l_*` places to wander to.
class OfficePaths {
  OfficePaths._();

  /// Stand spot next to each seat (agent key → node id).
  static String standNode(String agentKey) => 'st_$agentKey';
  static String seatNode(String agentKey) => 'seat_$agentKey';

  /// Nodes that are not seats. Seat nodes come from [OfficeLayout.seats].
  static final Map<String, Offset> nodes = {
    ...OfficeActivities.nodes,
    // stand spots
    'st_serve': Offset(575, 555),
    'st_tcas': Offset(835, 578),
    'st_pm': Offset(630, 915),
    'st_food': Offset(110, 885),
    'st_travel': Offset(338, 893),
    'st_fortune': Offset(940, 918),
    'st_dev': Offset(307, 303),
    'st_graphic': Offset(433, 303),
    'st_video': Offset(1105, 926),
    'st_qa': Offset(908, 303),
    // top-left room (production)
    'a3': Offset(552, 303),
    'a_w': Offset(210, 303),
    'w_board': Offset(210, 265),
    'dA': Offset(552, 326),
    // top-right room (quality)
    'b3': Offset(890, 303),
    'dB': Offset(890, 326),
    // hall
    'hA': Offset(552, 395),
    'hA2': Offset(552, 470),
    'h9': Offset(510, 520),
    'hT': Offset(845, 640),
    'h6': Offset(540, 640),
    'hK1': Offset(465, 640),
    'hW': Offset(330, 640),
    'w_coffee': Offset(322, 612),
    'hK2': Offset(788, 640),
    'hB1': Offset(890, 640),
    'hB': Offset(890, 395),
    // corridor 1 and bottom-left room (advisors)
    'k1a': Offset(465, 885),
    'k1b': Offset(451, 945),
    'l1d': Offset(449, 1100),
    'dC': Offset(436, 885),
    'c_n1': Offset(378, 795),
    'c_n2': Offset(110, 795),
    // corridor 2 and bottom-right room (advisors)
    'k2a': Offset(788, 885),
    'k2b': Offset(788, 945),
    'l2d': Offset(788, 1100),
    'dE': Offset(836, 885),
    'e2': Offset(890, 918),
    'e3': Offset(1000, 926),
    // bottom-middle room (management) and lobby
    'pm_w1': Offset(565, 905),
    'pm_w2': Offset(705, 905),
    'dD': Offset(617, 950),
    'd2': Offset(617, 1100),
    'l_chalk': Offset(225, 1168),
    'l1': Offset(450, 1168),
    'l3': Offset(617, 1168),
    'l2': Offset(788, 1168),
    'l_table': Offset(1030, 1168),
  };

  /// Walkable connections (undirected). Edges whose id starts with `st_` and
  /// ends in a seat are "sit" moves: the last few steps onto the chair.
  static final List<(String, String)> edges = [
    ...OfficeActivities.edges,
    // sit moves
    ('st_serve', 'seat_serve'), ('st_pm', 'seat_pm'), ('st_food', 'seat_food'),
    ('st_travel', 'seat_travel'), ('st_fortune', 'seat_fortune'),
    ('st_tcas', 'seat_tcas'), ('st_dev', 'seat_dev'),
    ('st_graphic', 'seat_graphic'), ('st_video', 'seat_video'),
    ('st_qa', 'seat_qa'),
    // top-left room
    ('st_dev', 'st_graphic'), ('st_graphic', 'a3'), ('a_w', 'st_dev'),
    ('w_board', 'a_w'), ('a3', 'dA'), ('dA', 'hA'),
    // top-right room
    ('st_qa', 'b3'), ('b3', 'dB'), ('dB', 'hB'),
    // hall
    ('hA', 'hA2'), ('hA2', 'h9'), ('h9', 'st_serve'),
    ('hA2', 'st_serve'), ('st_serve', 'h6'), ('h6', 'hK1'), ('hK1', 'hW'),
    ('hW', 'w_coffee'), ('h6', 'hK2'), ('hK2', 'hT'), ('hT', 'hB1'),
    ('hT', 'st_tcas'),
    // corridor 1, bottom-left room
    ('hK1', 'k1a'), ('k1a', 'k1b'), ('k1b', 'l1d'), ('l1d', 'l1'),
    ('k1a', 'dC'), ('dC', 'st_travel'), ('dC', 'c_n1'), ('c_n1', 'c_n2'),
    ('c_n2', 'st_food'),
    // corridor 2, bottom-right room
    ('hK2', 'k2a'), ('k2a', 'k2b'), ('k2b', 'l2d'), ('l2d', 'l2'),
    ('k2a', 'dE'), ('dE', 'e2'), ('e2', 'st_fortune'), ('st_fortune', 'e3'),
    ('e3', 'st_video'),
    // bottom-middle room and lobby
    ('st_pm', 'pm_w1'), ('st_pm', 'pm_w2'), ('st_pm', 'dD'), ('dD', 'd2'), ('d2', 'l3'),
    ('l1', 'l3'), ('l3', 'l2'), ('l2', 'l_table'),
  ];

  /// Places a character may stroll to when it has nothing to do (decoration).
  static const List<String> wanderSpots = [
    'w_coffee',
    'w_board',
    'l_chalk',
    'l_table',
    'l3',
  ];

  /// Things a walker must not cross: walls (with door gaps) and furniture,
  /// as picture-pixel rectangles (left, top, right, bottom).
  static final List<Rect> obstacles = [
    // walls around the hall and the rooms (gaps are the doors)
    const Rect.fromLTRB(85, 316, 528, 336),
    const Rect.fromLTRB(578, 316, 640, 336),
    const Rect.fromLTRB(612, 90, 640, 336),
    const Rect.fromLTRB(692, 90, 720, 212),
    const Rect.fromLTRB(692, 300, 720, 336),
    const Rect.fromLTRB(695, 316, 858, 336),
    const Rect.fromLTRB(925, 316, 1110, 336),
    const Rect.fromLTRB(40, 336, 110, 655),
    const Rect.fromLTRB(45, 652, 445, 684),
    const Rect.fromLTRB(497, 652, 778, 684),
    const Rect.fromLTRB(822, 652, 1195, 684),
    const Rect.fromLTRB(425, 684, 448, 838),
    const Rect.fromLTRB(497, 684, 512, 940),
    const Rect.fromLTRB(762, 684, 778, 940),
    const Rect.fromLTRB(822, 684, 850, 838),
    const Rect.fromLTRB(30, 936, 416, 1095),
    const Rect.fromLTRB(464, 936, 543, 1095),
    const Rect.fromLTRB(692, 936, 774, 1095),
    const Rect.fromLTRB(802, 936, 1200, 1095),
    // hall furniture
    const Rect.fromLTRB(225, 325, 378, 432),
    const Rect.fromLTRB(162, 395, 222, 458),
    const Rect.fromLTRB(395, 345, 452, 452),
    const Rect.fromLTRB(215, 420, 418, 522),
    const Rect.fromLTRB(458, 372, 500, 478),
    const Rect.fromLTRB(108, 355, 172, 462),
    const Rect.fromLTRB(135, 475, 192, 540),
    const Rect.fromLTRB(62, 598, 118, 655),
    const Rect.fromLTRB(268, 512, 375, 582),
    const Rect.fromLTRB(190, 518, 252, 572),
    const Rect.fromLTRB(395, 565, 455, 622),
    const Rect.fromLTRB(588, 462, 818, 607),
    const Rect.fromLTRB(658, 380, 757, 442),
    const Rect.fromLTRB(757, 360, 797, 420),
    const Rect.fromLTRB(797, 375, 845, 448),
    const Rect.fromLTRB(975, 390, 1032, 488),
    const Rect.fromLTRB(1035, 336, 1115, 660),
    const Rect.fromLTRB(1095, 415, 1142, 490),
    const Rect.fromLTRB(1095, 530, 1145, 632),
    // top-left room
    const Rect.fromLTRB(260, 180, 358, 278),
    const Rect.fromLTRB(285, 236, 330, 292),
    const Rect.fromLTRB(385, 180, 480, 278),
    const Rect.fromLTRB(410, 236, 455, 292),
    const Rect.fromLTRB(555, 170, 612, 245),
    const Rect.fromLTRB(505, 95, 592, 200),
    const Rect.fromLTRB(165, 125, 258, 242),
    const Rect.fromLTRB(128, 150, 165, 205),
    const Rect.fromLTRB(125, 100, 170, 165),
    const Rect.fromLTRB(185, 95, 235, 140),
    const Rect.fromLTRB(112, 195, 158, 305),
    // top-right room
    const Rect.fromLTRB(835, 178, 985, 278),
    const Rect.fromLTRB(885, 236, 930, 292),
    const Rect.fromLTRB(725, 95, 780, 205),
    const Rect.fromLTRB(1052, 160, 1100, 245),
    const Rect.fromLTRB(1095, 90, 1135, 230),
    const Rect.fromLTRB(1100, 255, 1140, 320),
    // bottom-left room
    const Rect.fromLTRB(142, 803, 318, 893),
    const Rect.fromLTRB(160, 888, 198, 928),
    const Rect.fromLTRB(225, 888, 265, 928),
    const Rect.fromLTRB(122, 690, 325, 785),
    const Rect.fromLTRB(320, 825, 362, 872),
    const Rect.fromLTRB(60, 860, 98, 935),
    const Rect.fromLTRB(65, 712, 110, 790),
    const Rect.fromLTRB(393, 740, 425, 800),
    // bottom-middle room
    const Rect.fromLTRB(568, 790, 698, 862),
    const Rect.fromLTRB(515, 785, 560, 850),
    const Rect.fromLTRB(708, 790, 748, 850),
    const Rect.fromLTRB(700, 715, 755, 810),
    const Rect.fromLTRB(608, 828, 658, 882),
    const Rect.fromLTRB(518, 750, 552, 790),
    // bottom-right room
    const Rect.fromLTRB(955, 815, 1085, 865),
    const Rect.fromLTRB(935, 843, 958, 888),
    const Rect.fromLTRB(998, 880, 1022, 908),
    const Rect.fromLTRB(1046, 880, 1070, 908),
    const Rect.fromLTRB(1090, 825, 1135, 888),
    const Rect.fromLTRB(1030, 700, 1112, 785),
    const Rect.fromLTRB(1120, 735, 1165, 820),
    const Rect.fromLTRB(925, 705, 1020, 785),
    const Rect.fromLTRB(850, 740, 890, 805),
    const Rect.fromLTRB(1145, 880, 1180, 935),
    // lobby
    const Rect.fromLTRB(185, 1040, 282, 1150),
    const Rect.fromLTRB(485, 1015, 535, 1105),
    const Rect.fromLTRB(718, 1030, 775, 1100),
    const Rect.fromLTRB(985, 1090, 1105, 1148),
  ];

  /// Position of a node in picture pixels (seat nodes from the seat table).
  static Offset? position(String id) {
    final n = nodes[id];
    if (n != null) return n;
    if (id.startsWith('seat_')) {
      final key = id.substring(5);
      for (final s in OfficeLayout.seats) {
        if (s.agent == key) {
          return Offset(s.anchor.dx * OfficeLayout.imageW, s.anchor.dy * OfficeLayout.imageH);
        }
      }
    }
    return null;
  }

  /// True for the short stand-up / sit-down move between a stand spot and
  /// its chair (it ends inside the chair, so it is not checked against
  /// obstacles).
  static bool isSitEdge((String, String) e) =>
      e.$2.startsWith('seat_') && e.$1 == 'st_${e.$2.substring(5)}';

  /// The last few steps onto an activity spot (sofa, pouf, chair at the
  /// table…). Like sit moves they end on furniture and are not checked
  /// against obstacles.
  static bool isSpotEdge((String, String) e) =>
      e.$1.startsWith('act_') || e.$2.startsWith('act_');

  static Map<String, List<(String, double)>>? _adj;

  static Map<String, List<(String, double)>> get _graph {
    final cached = _adj;
    if (cached != null) return cached;
    final adj = <String, List<(String, double)>>{};
    for (final e in edges) {
      final a = position(e.$1)!;
      final b = position(e.$2)!;
      final d = (a - b).distance;
      (adj[e.$1] ??= []).add((e.$2, d));
      (adj[e.$2] ??= []).add((e.$1, d));
    }
    return _adj = adj;
  }

  /// Shortest route between two nodes (Dijkstra) as node ids, or null when
  /// they are not connected.
  static List<String>? route(String from, String to) {
    final g = _graph;
    if (!g.containsKey(from) || !g.containsKey(to)) return null;
    final dist = <String, double>{from: 0};
    final prev = <String, String>{};
    final done = <String>{};
    final queue = SplayTreeSet<(double, String)>((a, b) {
      final c = a.$1.compareTo(b.$1);
      return c != 0 ? c : a.$2.compareTo(b.$2);
    })
      ..add((0, from));
    while (queue.isNotEmpty) {
      final (d, u) = queue.first;
      queue.remove(queue.first);
      if (!done.add(u)) continue;
      if (u == to) break;
      for (final (v, w) in g[u] ?? const <(String, double)>[]) {
        final nd = d + w;
        if (nd < (dist[v] ?? double.infinity)) {
          dist[v] = nd;
          prev[v] = u;
          queue.add((nd, v));
        }
      }
    }
    if (!dist.containsKey(to)) return null;
    final path = <String>[to];
    while (path.first != from) {
      path.insert(0, prev[path.first]!);
    }
    return path;
  }

  /// [route] as picture-pixel points.
  static List<Offset>? routePoints(String from, String to) =>
      route(from, to)?.map((id) => position(id)!).toList();

  /// Length of a polyline.
  static double length(List<Offset> pts) {
    var sum = 0.0;
    for (var i = 1; i < pts.length; i++) {
      sum += (pts[i] - pts[i - 1]).distance;
    }
    return sum;
  }

  /// Does the segment a–b cross or touch [r] (grown by [margin])?
  static bool segmentHitsRect(Offset a, Offset b, Rect r, {double margin = 0}) {
    final rect = r.inflate(margin);
    // Liang–Barsky clipping.
    var t0 = 0.0, t1 = 1.0;
    final dx = b.dx - a.dx, dy = b.dy - a.dy;
    bool clip(double p, double q) {
      if (p == 0) return q >= 0;
      final t = q / p;
      if (p < 0) {
        if (t > t1) return false;
        t0 = math.max(t0, t);
      } else {
        if (t < t0) return false;
        t1 = math.min(t1, t);
      }
      return true;
    }

    return clip(-dx, a.dx - rect.left) &&
        clip(dx, rect.right - a.dx) &&
        clip(-dy, a.dy - rect.top) &&
        clip(dy, rect.bottom - a.dy);
  }
}
