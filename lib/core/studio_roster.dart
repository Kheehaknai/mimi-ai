/// MIMI Studio roster: the fixed agent ids and team names shared by every lane.
///
/// Owned by lane B (agents) after the bootstrap commit. Do not rename an agent
/// without telling lane A: `delegate_task` matches agents by exact team name.
library;

import 'package:flutter/material.dart' show Color, IconData, Icons;

/// Department groups used for office desks, colors and icons.
///
/// [color] is the group accent color, [icon] its Material icon, [nameTh] /
/// [nameEn] the display label (UI should prefer localized ARB strings).
enum StudioGroup {
  frontOffice(
    color: Color(0xFFEC6B8E),
    icon: Icons.support_agent,
    nameTh: 'หน้าบ้าน',
    nameEn: 'Front office',
  ),
  management(
    color: Color(0xFF5C6BC0),
    icon: Icons.assignment,
    nameTh: 'บริหาร',
    nameEn: 'Management',
  ),
  advisor(
    color: Color(0xFF26A69A),
    icon: Icons.lightbulb,
    nameTh: 'ที่ปรึกษา',
    nameEn: 'Advisors',
  ),
  production(
    color: Color(0xFFFF8F3D),
    icon: Icons.palette,
    nameTh: 'ผลิต',
    nameEn: 'Production',
  ),
  quality(
    color: Color(0xFF43A047),
    icon: Icons.verified,
    nameTh: 'ตรวจสอบ',
    nameEn: 'Quality',
  );

  final Color color;
  final IconData icon;
  final String nameTh;
  final String nameEn;

  const StudioGroup({
    required this.color,
    required this.icon,
    required this.nameTh,
    required this.nameEn,
  });
}

class StudioAgentSpec {
  /// Stable key: asset file `assets/agents/<key>.md`, color/icon lookup.
  final String key;

  /// Exact team name used by `delegate_task` and shown in the UI.
  final String name;
  final StudioGroup group;
  final bool isCoordinator;

  /// Accent color / icon of this agent's group (convenience for UI and office).
  Color get color => group.color;
  IconData get icon => group.icon;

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
