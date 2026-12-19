/// MIMI Studio roster: the fixed agent ids and team names shared by every lane.
///
/// Owned by lane B (agents) after the bootstrap commit. Do not rename an agent
/// without telling lane A: `delegate_task` matches agents by exact team name.
library;

/// Department groups used for office desks, colors and icons.
enum StudioGroup { frontOffice, management, advisor, production, quality }

class StudioAgentSpec {
  /// Stable key: asset file `assets/agents/<key>.md`, color/icon lookup.
  final String key;

  /// Exact team name used by `delegate_task` and shown in the UI.
  final String name;
  final StudioGroup group;
  final bool isCoordinator;

  const StudioAgentSpec({
    required this.key,
    required this.name,
    required this.group,
    this.isCoordinator = false,
  });
}

class StudioRoster {
  StudioRoster._();

  static const String groupName = 'MIMI Studio';

  static const serve = StudioAgentSpec(
    key: 'serve',
    name: 'น้องเสิร์ฟใจ',
    group: StudioGroup.frontOffice,
    isCoordinator: true,
  );
  static const pm = StudioAgentSpec(
    key: 'pm',
    name: 'ผู้จัดการโปรเจกต์',
    group: StudioGroup.management,
  );
  static const food = StudioAgentSpec(
    key: 'food',
    name: 'ที่ปรึกษาอาหาร',
    group: StudioGroup.advisor,
  );
  static const travel = StudioAgentSpec(
    key: 'travel',
    name: 'ที่ปรึกษาท่องเที่ยว',
    group: StudioGroup.advisor,
  );
  static const fortune = StudioAgentSpec(
    key: 'fortune',
    name: 'หมอดู',
    group: StudioGroup.advisor,
  );
  static const tcas = StudioAgentSpec(
    key: 'tcas',
    name: 'ที่ปรึกษา TCAS',
    group: StudioGroup.advisor,
  );
  static const dev = StudioAgentSpec(
    key: 'dev',
    name: 'นักพัฒนา',
    group: StudioGroup.production,
  );
  static const graphic = StudioAgentSpec(
    key: 'graphic',
    name: 'นักออกแบบกราฟิก',
    group: StudioGroup.production,
  );
  static const video = StudioAgentSpec(
    key: 'video',
    name: 'นักตัดต่อวิดีโอ',
    group: StudioGroup.production,
  );
  static const qa = StudioAgentSpec(
    key: 'qa',
    name: 'หัวหน้า QA',
    group: StudioGroup.quality,
  );

  static const List<StudioAgentSpec> all = [
    serve,
    pm,
    food,
    travel,
    fortune,
    tcas,
    dev,
    graphic,
    video,
    qa,
  ];

  static StudioAgentSpec? byName(String name) {
    for (final a in all) {
      if (a.name == name) return a;
    }
    return null;
  }
}
