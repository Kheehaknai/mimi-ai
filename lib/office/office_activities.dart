import 'dart:ui';

/// What an idle agent can do away from its desk (decoration only: it never
/// changes any status and never claims that anything real is happening).
enum ActivityKind {
  /// Walk to a place and look around (the old "stroll").
  stroll,

  /// Lie on the lounge sofa.
  sofa,

  /// Sit on a pouf by the round table in the lounge.
  stool,

  /// Stand at the chalkboard in front of the building "ordering a coffee".
  cafeOrder,

  /// Chill at the small table in front of the building.
  cafeTable,

  /// Stand facing a colleague (a pair); shows only a "..." bubble.
  chat,
}

/// One place where somebody can spend time. [node] is its path node id
/// (`act_…`, defined in [OfficeActivities.nodes]); one agent per spot.
class ActivitySpot {
  final String node;
  final ActivityKind kind;

  /// Spots in the same group "talk": while two of them are occupied both
  /// occupants show the "..." bubble. Null = alone.
  final String? group;

  /// Direction the figure looks: -1 left, 1 right, 0 front.
  final int facing;

  const ActivitySpot(this.node, this.kind, {this.group, this.facing = 0});
}

/// Every place and every number of the idle life, in one file.
///
/// Coordinates are picture pixels (1230 × 1278), measured on the owner's
/// sample pictures `research/office-idle-{1,2,3}-*.png|webp` against the
/// background. Positions are the figure's *feet*.
class OfficeActivities {
  OfficeActivities._();

  /// How likely each kind is when an idle agent leaves its desk.
  static const Map<ActivityKind, double> weights = {
    ActivityKind.stroll: 3,
    ActivityKind.sofa: 2,
    ActivityKind.stool: 2,
    ActivityKind.cafeOrder: 2, // order, then sit at the table
    ActivityKind.chat: 3,
  };

  /// Seconds spent at a spot (min, max).
  static const Map<ActivityKind, (double, double)> stay = {
    ActivityKind.stroll: (4, 8),
    ActivityKind.sofa: (12, 25),
    ActivityKind.stool: (10, 20),
    ActivityKind.cafeOrder: (4, 6),
    ActivityKind.cafeTable: (10, 18),
    ActivityKind.chat: (7, 12),
  };

  /// Give up waiting for the chat partner after this many seconds.
  static const double chatWaitLimit = 25;

  /// Kinds where the (non-mirrored) figure lies down instead of standing.
  static const double lieAngle = 1.5707963267948966; // exactly 90°, lying flat

  /// The sofa's seat cushion (picture pixels). A lying figure's whole body,
  /// turned flat, must lie inside it (checked by a test).
  static const Rect sofaCushion = Rect.fromLTRB(228, 452, 408, 516);

  /// Extra pixels the name tag hangs lower at a spot, so two neighbours' tags
  /// do not cover each other.
  static const Map<String, double> tagDy = {'act_sofa2': 24};

  /// Characters that hold something in one hand (crystal ball, magnifier,
  /// camera) are never mirrored, so the item stays in the same hand.
  static const Set<String> neverMirror = {'fortune', 'qa', 'video'};

  static const List<ActivitySpot> spots = [
    // Lounge sofa (two lying places) and the two poufs round the table.
    ActivitySpot('act_sofa1', ActivityKind.sofa),
    ActivitySpot('act_sofa2', ActivityKind.sofa),
    ActivitySpot('act_stoolL', ActivityKind.stool, group: 'lounge', facing: 1),
    ActivitySpot('act_stoolR', ActivityKind.stool, group: 'lounge', facing: -1),
    // In front of the building: chalkboard order point, small table.
    ActivitySpot('act_cafeOrder', ActivityKind.cafeOrder, facing: -1),
    ActivitySpot('act_tableA', ActivityKind.cafeTable, group: 'cafe', facing: 1),
    ActivitySpot('act_tableB', ActivityKind.cafeTable, group: 'cafe', facing: -1),
    // Chat pairs (two agents walk here together and face each other).
    ActivitySpot('act_chatE1', ActivityKind.chat, group: 'chatE', facing: 1),
    ActivitySpot('act_chatE2', ActivityKind.chat, group: 'chatE', facing: -1),
    ActivitySpot('act_chatL1', ActivityKind.chat, group: 'chatL', facing: 1),
    ActivitySpot('act_chatL2', ActivityKind.chat, group: 'chatL', facing: -1),
  ];

  /// Pairs of chat spots that belong together.
  static const List<(String, String)> chatPairs = [
    ('act_chatE1', 'act_chatE2'),
    ('act_chatL1', 'act_chatL2'),
  ];

  /// Where the spots are, plus the walkable approach nodes that lead to them.
  static const Map<String, Offset> nodes = {
    // approach nodes (must be clear of furniture; checked by the tests)
    'lg_e': Offset(440, 535),
    'lg_s1': Offset(395, 530),
    'lg_w': Offset(255, 612),
    'cf1': Offset(345, 1168),
    'hE': Offset(890, 548),
    // spots (feet; allowed to be on furniture: sofa, pouf, table)
    'act_sofa1': Offset(362, 514),
    'act_sofa2': Offset(278, 514),
    'act_stoolL': Offset(222, 552),
    'act_stoolR': Offset(425, 592),
    'act_cafeOrder': Offset(345, 1143),
    'act_tableA': Offset(975, 1130),
    'act_tableB': Offset(1085, 1132),
    'act_chatE1': Offset(915, 540),
    'act_chatE2': Offset(975, 552),
    'act_chatL1': Offset(505, 1140),
    'act_chatL2': Offset(570, 1142),
  };

  /// Connections added to the walkway graph (`cf1` and `hE` split the former
  /// edges l_chalk–l1 and hB1–hB, which are therefore gone from the base list). Any edge that ends in an
  /// `act_` node is the last few steps onto the spot and is not checked
  /// against obstacles (it ends on a sofa / pouf / chair).
  static const List<(String, String)> edges = [
    ('h9', 'lg_e'),
    ('lg_e', 'lg_s1'),
    ('lg_s1', 'act_sofa1'),
    ('lg_s1', 'act_sofa2'),
    ('lg_e', 'act_stoolR'),
    ('w_coffee', 'lg_w'),
    ('lg_w', 'act_stoolL'),
    ('l_chalk', 'cf1'),
    ('cf1', 'l1'),
    ('cf1', 'act_cafeOrder'),
    ('l_table', 'act_tableA'),
    ('l_table', 'act_tableB'),
    ('hB1', 'hE'),
    ('hE', 'hB'),
    ('hE', 'act_chatE1'),
    ('hE', 'act_chatE2'),
    ('l1', 'act_chatL1'),
    ('l3', 'act_chatL2'),
  ];

  static ActivitySpot spot(String node) => spots.firstWhere((s) => s.node == node);
}
