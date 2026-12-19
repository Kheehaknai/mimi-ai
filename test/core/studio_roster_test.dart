import 'package:flutter_test/flutter_test.dart';
import 'package:personal_agent_app/core/studio_roster.dart';

void main() {
  test('roster has 10 agents with unique keys and names', () {
    expect(StudioRoster.all, hasLength(10));
    expect(StudioRoster.all.map((a) => a.key).toSet(), hasLength(10));
    expect(StudioRoster.all.map((a) => a.name).toSet(), hasLength(10));
  });

  test('exactly one coordinator: น้องเสิร์ฟใจ', () {
    final coords = StudioRoster.all.where((a) => a.isCoordinator).toList();
    expect(coords, hasLength(1));
    expect(coords.single.key, 'serve');
    expect(StudioRoster.byName('น้องเสิร์ฟใจ'), same(StudioRoster.serve));
  });

  test('every group has color, icon and Thai/English names', () {
    for (final g in StudioGroup.values) {
      expect(g.nameTh, isNotEmpty);
      expect(g.nameEn, isNotEmpty);
    }
    expect(
      StudioGroup.values.map((g) => g.color).toSet(),
      hasLength(StudioGroup.values.length),
    );
    expect(StudioRoster.serve.color, StudioGroup.frontOffice.color);
    for (final a in StudioRoster.all) {
      expect(a.icon, a.group.icon);
    }
  });
}
