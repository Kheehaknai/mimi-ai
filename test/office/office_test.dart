import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:personal_agent_app/core/studio_roster.dart';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:personal_agent_app/office/office_characters.dart';
import 'package:personal_agent_app/office/office_activities.dart';
import 'package:personal_agent_app/office/office_crowd.dart';
import 'package:personal_agent_app/office/office_flair.dart';
import 'package:personal_agent_app/office/office_game.dart';
import 'package:personal_agent_app/office/office_strings.dart';
import 'package:personal_agent_app/office/office_layout.dart';
import 'package:personal_agent_app/office/office_paths.dart';
import 'package:personal_agent_app/office/office_screen.dart';
import 'package:personal_agent_app/office/office_snapshot.dart';
import 'package:personal_agent_app/services/agent_activity_hub.dart';
import 'package:personal_agent_app/widgets/agent_group/group_chat_coordinator.dart';

import 'test_support.dart';

/// Six statuses on six seats, one running task, no mock flag. dev, graphic,
/// video have no known status.
OfficeSnapshot _allStatuses() => OfficeSnapshot(
      tasks: [
        TaskRecord(
          id: 'r1',
          groupId: 'g',
          agentId: 'u-qa',
          agentName: StudioRoster.qa.name,
          brief: 'ตรวจโปสเตอร์และแผนทริป',
          state: TaskState.running,
          createdAt: DateTime(2026, 12, 19, 10),
          startedAt: DateTime(2026, 12, 19, 10),
        ),
      ],
      statusByKey: {
        'serve': AgentStatus.idle,
        'pm': AgentStatus.thinking,
        'food': AgentStatus.replied,
        'travel': AgentStatus.error,
        'fortune': AgentStatus.timeout,
        'tcas': AgentStatus.cancelled,
        'qa': AgentStatus.thinking,
      },
    );

void main() {
  seatedMotionTests();
  flairTests();
  setUpAll(loadGoldenFonts);
  characterCloseUps();

  void phone(WidgetTester tester) {
    tester.view.physicalSize = const Size(400, 480);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
  }

  group('OfficeLayout seats', () {
    test('every roster member has exactly one seat', () {
      final keys = OfficeLayout.seats.map((s) => s.agent).toList();
      expect(keys.length, 10);
      expect(keys.toSet(), StudioRoster.all.map((a) => a.key).toSet());
    });

    test('seats are inside the picture, clip line is not below the anchor', () {
      for (final s in OfficeLayout.seats) {
        expect(s.anchor.dx, inInclusiveRange(0, 1), reason: s.agent);
        expect(s.anchor.dy, inInclusiveRange(0, 1), reason: s.agent);
        expect(s.clipY, lessThanOrEqualTo(s.sit.dy), reason: s.agent);
        expect(s.sit.dy, lessThanOrEqualTo(s.anchor.dy + 0.001), reason: '${s.agent} sits behind/above its chair');
        expect(s.tap.contains(s.anchor), isTrue, reason: '${s.agent} tap holds anchor');
        expect(s.tap.left, greaterThanOrEqualTo(0), reason: s.agent);
        expect(s.tap.right, lessThanOrEqualTo(1), reason: s.agent);
        expect(s.tap.bottom, lessThanOrEqualTo(1), reason: s.agent);
        final headTop = (s.sitFeet.dy - s.sizePx) / OfficeLayout.imageH;
        expect(headTop, greaterThan(0), reason: '${s.agent} head inside picture');
        expect(s.sizePx, closeTo(OfficeLayout.figureSize * OfficeLayout.imageW, 1e-9), reason: s.agent);
      }
    });

    test('tap areas do not overlap each other', () {
      final seats = OfficeLayout.seats;
      for (var i = 0; i < seats.length; i++) {
        for (var j = i + 1; j < seats.length; j++) {
          expect(
            seats[i].tap.overlaps(seats[j].tap),
            isFalse,
            reason: '${seats[i].agent} / ${seats[j].agent}',
          );
        }
      }
    });

    test('hitTest returns the agent whose area holds the point', () {
      final travel = OfficeLayout.seatOf('travel');
      expect(OfficeLayout.hitTest(travel.anchor)?.key, 'travel');
      expect(OfficeLayout.hitTest(const Offset(0.01, 0.01)), isNull);
    });
  });

  group('OfficeViewport', () {
    const view = Size(400, 480);

    test('fit shows the whole picture centered', () {
      final v = OfficeViewport.fit(view);
      expect(v.zoom, 1);
      final tl = v.toScreen(Offset.zero);
      final br = v.toScreen(const Offset(OfficeLayout.imageW, OfficeLayout.imageH));
      expect(br.dx - tl.dx, lessThanOrEqualTo(view.width + 0.01));
      expect(br.dy - tl.dy, lessThanOrEqualTo(view.height + 0.01));
      expect((tl.dx + br.dx) / 2, closeTo(view.width / 2, 0.01));
      expect((tl.dy + br.dy) / 2, closeTo(view.height / 2, 0.01));
    });

    test('toImage inverts toScreen', () {
      final v = OfficeViewport.fit(view).zoomAround(const Offset(100, 100), 3);
      const p = Offset(500, 700);
      expect(v.toImage(v.toScreen(p)).dx, closeTo(p.dx, 1e-6));
      expect(v.toImage(v.toScreen(p)).dy, closeTo(p.dy, 1e-6));
    });

    test('zoomAround keeps the point under the finger', () {
      final v0 = OfficeViewport.fit(view).zoomAround(const Offset(200, 240), 2);
      const focal = Offset(120, 150);
      final before = v0.toImage(focal);
      final v1 = v0.zoomAround(focal, 3);
      expect(v1.toImage(focal).dx, closeTo(before.dx, 1e-6));
      expect(v1.toImage(focal).dy, closeTo(before.dy, 1e-6));
    });

    test('zoom is limited and panning never leaves the picture', () {
      var v = OfficeViewport.fit(view).zoomAround(const Offset(200, 240), 99);
      expect(v.zoom, OfficeViewport.maxZoom);
      v = v.panBy(const Offset(100000, 100000));
      final tl = v.toScreen(Offset.zero);
      expect(tl.dx, lessThanOrEqualTo(0.001));
      expect(tl.dy, lessThanOrEqualTo(0.001));
      v = v.panBy(const Offset(-100000, -100000));
      final br = v.toScreen(const Offset(OfficeLayout.imageW, OfficeLayout.imageH));
      expect(br.dx, greaterThanOrEqualTo(view.width - 0.001));
      expect(br.dy, greaterThanOrEqualTo(view.height - 0.001));
      expect(OfficeViewport.fit(view).zoomAround(Offset.zero, 0.1).zoom, 1);
    });
  });

  group('OfficeScreen', () {
    testWidgets('command-team button only exists when wired, and calls back', (tester) async {
      phone(tester);
      await tester.pumpWidget(testApp(OfficeScreen(hub: AgentActivityHub())));
      await tester.pump();
      expect(find.byKey(const Key('office-command-team')), findsNothing);
      var taps = 0;
      await tester.pumpWidget(testApp(
        OfficeScreen(hub: AgentActivityHub(), onCommandTeam: () => taps++),
        locale: const Locale('th'),
      ));
      await tester.pump(const Duration(seconds: 1));
      expect(find.text('สั่งงานทีม'), findsOneWidget);
      await tester.tap(find.byKey(const Key('office-command-team')));
      expect(taps, 1);
    });

    testWidgets('empty hub shows the MOCK banner', (tester) async {
      phone(tester);
      await tester.pumpWidget(testApp(OfficeScreen(hub: AgentActivityHub())));
      await tester.pump();
      expect(find.textContaining('MOCK — sample data'), findsOneWidget);
    });

    testWidgets('real hub: no mock banner; tapping a seat opens that agent', (tester) async {
      phone(tester);
      final hub = AgentActivityHub()
        ..startTask(
          id: 't1',
          groupId: 'g',
          agentId: 'u-travel',
          agentName: StudioRoster.travel.name,
          brief: 'plan a 3 day trip',
        );
      hub.reportStatuses(
        groupId: 'g',
        coordinatorId: null,
        statuses: {'u-travel': AgentStatus.thinking},
        agentNames: {'u-travel': StudioRoster.travel.name},
      );
      await tester.pumpWidget(testApp(OfficeScreen(hub: hub), fonts: true));
      await tester.pump();
      await tester.pump();
      expect(find.textContaining('MOCK'), findsNothing);

      final box = tester.getRect(find.byType(OfficeView));
      final vp = OfficeViewport.fit(box.size);
      final seat = OfficeLayout.seatOf('travel');
      final at = vp.toScreen(Offset(
        seat.anchor.dx * OfficeLayout.imageW,
        (seat.anchor.dy - 0.03) * OfficeLayout.imageH,
      ));
      await tester.tapAt(box.topLeft + at);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
      expect(find.text(StudioRoster.travel.name), findsOneWidget);
      expect(find.text('Running · plan a 3 day trip'), findsOneWidget);
      expect(find.text('Current task'), findsOneWidget);
    });

    testWidgets('zoom buttons change the view without errors', (tester) async {
      phone(tester);
      await tester.pumpWidget(testApp(OfficeScreen(hub: AgentActivityHub())));
      await tester.pump();
      await tester.tap(find.byTooltip('Zoom in'));
      await tester.pump();
      await tester.tap(find.byTooltip('Fit to screen'));
      await tester.pump();
      expect(tester.takeException(), isNull);
    });
  });

  group('performance', () {
    // Rough CPU-side frame cost (update + layout + paint recording) with the
    // real picture, ten characters and animations on. It does not include GPU
    // rasterization, so it is a sanity check, not a phone benchmark.
    testWidgets('300 animated frames stay far below a 60 fps budget', (tester) async {
      phone(tester);
      final bg = await tester.runAsync(loadOfficeBg);
      final characters = await tester.runAsync(loadCharacterPainter);
      final calm = OfficeSnapshot(
        tasks: const [],
        statusByKey: {
          for (final a in StudioRoster.all) a.key: AgentStatus.idle,
          'pm': AgentStatus.thinking,
          'qa': AgentStatus.error,
          'dev': AgentStatus.cancelled,
        },
      );
      await tester.pumpWidget(testApp(
        Scaffold(
          body: OfficeView(
            snapshot: calm,
            background: bg,
            characters: characters,
            crowd: OfficeCrowd(random: math.Random(2), minCalm: 1, maxCalm: 2),
          ),
        ),
      ));
      await tester.pump();
      final sw = Stopwatch()..start();
      const frames = 300;
      for (var i = 0; i < frames; i++) {
        await tester.pump(const Duration(milliseconds: 16));
      }
      sw.stop();
      final ms = sw.elapsedMicroseconds / 1000 / frames;
      // ignore: avoid_print
      print('office frame cost: ${ms.toStringAsFixed(2)} ms/frame (CPU, no GPU raster)');
      expect(ms, lessThan(16));
    });
  });

  group('golden', () {
    Future<void> pumpOffice(
      WidgetTester tester,
      OfficeSnapshot snap, {
      Locale locale = const Locale('en'),
      bool debug = false,
      bool paths = false,
      double zoom = 1,
      Offset? center,
      Size size = const Size(400, 480),
      OfficeCrowd? crowd,
    }) async {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final bg = await tester.runAsync(loadOfficeBg);
      final characters = await tester.runAsync(loadCharacterPainter);
      await tester.pumpWidget(testApp(
        Scaffold(
          body: OfficeView(
            characters: characters,
            snapshot: snap,
            animate: false,
            background: bg,
            debugSeats: debug,
            debugPaths: paths,
            crowd: crowd,
            initialZoom: zoom,
            initialCenter: center,
            fontFamily: 'TestLatin',
            fontFamilyFallback: const ['TestThai'],
          ),
        ),
        locale: locale,
        fonts: true,
      ));
      await tester.pump();
      await tester.pump();
    }

    testWidgets('seat check: anchors, clip lines, tap areas, numbers', (tester) async {
      // Picture-sized view so one screen pixel = one picture pixel.
      await pumpOffice(
        tester,
        _allStatuses(),
        debug: true,
        size: const Size(OfficeLayout.imageW, OfficeLayout.imageH),
      );
      await expectLater(
        find.byType(OfficeView),
        matchesGoldenFile('goldens/office_seats_debug.png'),
      );
    }, skip: !goldenFontsAvailable);

    testWidgets('walkways: obstacles, edges and nodes over the picture', (tester) async {
      await pumpOffice(
        tester,
        OfficeSnapshot(tasks: const [], statusByKey: const {}),
        paths: true,
        size: const Size(OfficeLayout.imageW, OfficeLayout.imageH),
      );
      await expectLater(
        find.byType(OfficeView),
        matchesGoldenFile('goldens/office_paths_debug.png'),
      );
    }, skip: !goldenFontsAvailable);

    testWidgets('office, all statuses, Thai, whole picture', (tester) async {
      await pumpOffice(tester, _allStatuses(),
          locale: const Locale('th'), size: const Size(800, 960));
      await expectLater(
        find.byType(OfficeView),
        matchesGoldenFile('goldens/office_all_statuses_th.png'),
      );
    }, skip: !goldenFontsAvailable);

    testWidgets('office, zoomed on the bottom rooms, name tags visible', (tester) async {
      await pumpOffice(
        tester,
        _allStatuses(),
        locale: const Locale('th'),
        zoom: 2.2,
        center: const Offset(620, 880),
      );
      await expectLater(
        find.byType(OfficeView),
        matchesGoldenFile('goldens/office_zoomed_th.png'),
      );
    }, skip: !goldenFontsAvailable);

    testWidgets('office, a real task: one delivering, the strollers were called back, zoomed', (tester) async {
      // Seeded crowd advanced by hand so the frame is always the same:
      // 30 s of calm (people start strolling), then a real task for QA.
      final calm = OfficeSnapshot(
        tasks: const [],
        statusByKey: {for (final a in StudioRoster.all) a.key: AgentStatus.idle},
      );
      final snap = OfficeSnapshot(
        tasks: [
          TaskRecord(
            id: 't1',
            groupId: 'g',
            agentId: 'u-qa',
            agentName: StudioRoster.qa.name,
            brief: 'ตรวจโปสเตอร์และแผนทริป',
            state: TaskState.running,
            createdAt: DateTime(2026, 12, 19, 10),
            startedAt: DateTime(2026, 12, 19, 10),
          ),
        ],
        statusByKey: {...calm.statusByKey, 'qa': AgentStatus.thinking},
      );
      final crowd = OfficeCrowd(random: math.Random(5))..sync(calm);
      for (var i = 0; i < 20 * 34; i++) {
        crowd.update(0.05);
      }
      crowd.sync(snap);
      for (var i = 0; i < 20 * 40 && crowd.actor('serve').mode != ActorMode.handingOver; i++) {
        crowd.update(0.05);
      }
      // ignore: avoid_print
      print([for (final a in crowd.actors) '${a.key}:${a.mode.name}'].join(' '));
      expect(crowd.actor('serve').mode, ActorMode.handingOver);
      await pumpOffice(
        tester,
        snap,
        locale: const Locale('th'),
        crowd: crowd,
        size: const Size(720, 760),
      );
      await expectLater(
        find.byType(OfficeView),
        matchesGoldenFile('goldens/office_walkers_th.png'),
      );
    }, skip: !goldenFontsAvailable);

    testWidgets('office, no task has ever run: no "?" anywhere, everyone rests', (tester) async {
      await pumpOffice(tester, const OfficeSnapshot(tasks: [], statusByKey: {}));
      await expectLater(
        find.byType(OfficeView),
        matchesGoldenFile('goldens/office_no_tasks_en.png'),
      );
    }, skip: !goldenFontsAvailable);

    testWidgets('office, wide window (tablet/desktop): picture fits, not stretched', (tester) async {
      await pumpOffice(
        tester,
        OfficeSnapshot.mock(now: DateTime(2026, 12, 19, 10)),
        size: const Size(1000, 640),
      );
      await expectLater(
        find.byType(OfficeView),
        matchesGoldenFile('goldens/office_wide_en.png'),
      );
    }, skip: !goldenFontsAvailable);

    testWidgets('office, mock data, English', (tester) async {
      await pumpOffice(tester, OfficeSnapshot.mock(now: DateTime(2026, 12, 19, 10)));
      await expectLater(
        find.byType(OfficeView),
        matchesGoldenFile('goldens/office_mock_en.png'),
      );
    }, skip: !goldenFontsAvailable);
  });
}

/// Close-up frames of the character artwork (seat, statuses, walking, doors).
/// Kept in its own file section so the goldens are easy to find.
void characterCloseUps() {
  const cellW = 240.0, cellH = 300.0;

  Widget cell(
    OfficeSnapshot snap, {
    required OfficeCharacterPainter? characters,
    required ui.Image? bg,
    required Offset center,
    double zoom = 5,
    OfficeCrowd? crowd,
  }) =>
      SizedBox(
        width: cellW,
        height: cellH,
        child: OfficeView(
          snapshot: snap,
          animate: false,
          background: bg,
          characters: characters,
          crowd: crowd,
          showControls: false,
          initialZoom: zoom,
          initialCenter: center,
          fontFamily: 'TestLatin',
          fontFamilyFallback: const ['TestThai'],
        ),
      );

  group('character close-ups', () {
    testWidgets('one seat, six statuses (dev) + unknown', (tester) async {
      tester.view.physicalSize = const Size(cellW * 4, cellH * 2);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final bg = await tester.runAsync(loadOfficeBg);
      final characters = await tester.runAsync(loadCharacterPainter);
      final statuses = <AgentStatus?>[
        AgentStatus.idle,
        AgentStatus.thinking,
        AgentStatus.replied,
        AgentStatus.error,
        AgentStatus.timeout,
        AgentStatus.cancelled,
        null,
      ];
      await tester.pumpWidget(testApp(
        Scaffold(
          body: Wrap(
            children: [
              for (final s in statuses)
                cell(
                  OfficeSnapshot(
                    tasks: const [],
                    statusByKey: {if (s != null) 'dev': s},
                  ),
                  characters: characters,
                  bg: bg,
                  center: const Offset(307, 235),
                ),
            ],
          ),
        ),
        locale: const Locale('th'),
        fonts: true,
      ));
      await tester.pump();
      await tester.pump();
      await expectLater(
        find.byType(Scaffold),
        matchesGoldenFile('goldens/characters_statuses.png'),
      );
    }, skip: !goldenFontsAvailable);

    testWidgets('walking in four beats (feet alternate), hall', (tester) async {
      tester.view.physicalSize = const Size(cellW * 4, cellH);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final bg = await tester.runAsync(loadOfficeBg);
      final characters = await tester.runAsync(loadCharacterPainter);
      final snap = OfficeSnapshot(
        tasks: [
          TaskRecord(
            id: 't',
            groupId: 'g',
            agentId: 'u-qa',
            agentName: StudioRoster.qa.name,
            brief: 'b',
            state: TaskState.running,
            createdAt: DateTime(2026),
          ),
        ],
        statusByKey: {'serve': AgentStatus.replied, 'qa': AgentStatus.thinking},
      );
      OfficeCrowd walker(double phase) {
        final c = OfficeCrowd(random: math.Random(1))..sync(snap);
        for (var i = 0; i < 24; i++) {
          c.update(0.05); // 1.2 s of walking
        }
        c.actor('serve').walkPhase = phase;
        return c;
      }

      final crowds = [0.0, math.pi / 2, math.pi, 3 * math.pi / 2].map(walker).toList();
      final at = crowds.first.actor('serve').pos;
      expect(crowds.first.actor('serve').mode, ActorMode.delivering);
      await tester.pumpWidget(testApp(
        Scaffold(
          body: Row(
            children: [
              for (final c in crowds)
                cell(snap,
                    characters: characters,
                    bg: bg,
                    crowd: c,
                    center: at.translate(0, -25)),
            ],
          ),
        ),
        locale: const Locale('th'),
        fonts: true,
      ));
      await tester.pump();
      await tester.pump();
      await expectLater(
        find.byType(Scaffold),
        matchesGoldenFile('goldens/characters_walk_4beats.png'),
      );
    }, skip: !goldenFontsAvailable);

    testWidgets('standing next to a door and a chair (scale check)', (tester) async {
      tester.view.physicalSize = const Size(cellW * 2, cellH);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final bg = await tester.runAsync(loadOfficeBg);
      final characters = await tester.runAsync(loadCharacterPainter);
      final snap = OfficeSnapshot(
        tasks: [
          TaskRecord(
            id: 't',
            groupId: 'g',
            agentId: 'u-dev',
            agentName: StudioRoster.dev.name,
            brief: 'b',
            state: TaskState.running,
            createdAt: DateTime(2026),
          ),
        ],
        statusByKey: {'serve': AgentStatus.replied, 'dev': AgentStatus.thinking},
      );
      final c = OfficeCrowd(random: math.Random(1))..sync(snap);
      // walk the coordinator until she is at the door of the production room
      for (var i = 0; i < 20 * 3; i++) {
        c.update(0.05);
      }
      await tester.pumpWidget(testApp(
        Scaffold(
          body: Row(
            children: [
              cell(snap,
                  characters: characters,
                  bg: bg,
                  crowd: c,
                  zoom: 4,
                  center: c.actor('serve').pos.translate(0, -40)),
              cell(snap,
                  characters: characters,
                  bg: bg,
                  zoom: 4,
                  center: const Offset(370, 255)),
            ],
          ),
        ),
        locale: const Locale('th'),
        fonts: true,
      ));
      await tester.pump();
      await tester.pump();
      await expectLater(
        find.byType(Scaffold),
        matchesGoldenFile('goldens/characters_scale_check.png'),
      );
    }, skip: !goldenFontsAvailable);

    testWidgets('every seat: each agent shows its own full figure (zoomed)', (tester) async {
      // Centered on each seat so the right sprite, its position behind the
      // desk and the clip line can be checked by eye. Idle, no bubbles.
      tester.view.physicalSize = const Size(cellW * 5, cellH * 2);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final bg = await tester.runAsync(loadOfficeBg);
      final characters = await tester.runAsync(loadCharacterPainter);
      final idle = OfficeSnapshot(
        tasks: const [],
        statusByKey: {for (final a in StudioRoster.all) a.key: AgentStatus.idle},
      );
      await tester.pumpWidget(testApp(
        Scaffold(
          body: Wrap(
            children: [
              for (final s in OfficeLayout.seats)
                cell(
                  idle,
                  characters: characters,
                  bg: bg,
                  zoom: 4,
                  center: s.sitFeet.translate(0, 8),
                ),
            ],
          ),
        ),
        locale: const Locale('th'),
        fonts: true,
      ));
      await tester.pump();
      await tester.pump();
      await expectLater(
        find.byType(Scaffold),
        matchesGoldenFile('goldens/characters_every_seat.png'),
      );
    }, skip: !goldenFontsAvailable);

    testWidgets('idle life: sofa, pouf, cafe and a chat with "..." (seeded)', (tester) async {
      tester.view.physicalSize = const Size(cellW * 4, cellH);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final bg = await tester.runAsync(loadOfficeBg);
      final characters = await tester.runAsync(loadCharacterPainter);
      final idle = OfficeSnapshot(
        tasks: const [],
        statusByKey: {for (final a in StudioRoster.all) a.key: AgentStatus.idle},
      );

      // The first seed that reaches the wanted scene (deterministic).
      OfficeCrowd scene(bool Function(OfficeCrowd c) wanted) {
        for (var seed = 1; seed < 40; seed++) {
          final c = OfficeCrowd(
            random: math.Random(seed),
            minCalm: 1,
            maxCalm: 3,
            maxWanderers: 6,
          )..sync(idle);
          for (var t = 0.0; t < 900; t += 0.05) {
            c.update(0.05);
            if (wanted(c)) return c;
          }
        }
        fail('no seed produced the scene');
      }

      bool at(OfficeCrowd c, bool Function(OfficeActor a) f) =>
          c.actors.any((a) => a.mode == ActorMode.atSpot && f(a));
      final sofa = scene((c) => at(c, (a) => a.activity == ActivityKind.sofa));
      final stools = scene((c) =>
          c.actors.where((a) => a.mode == ActorMode.atSpot && a.activity == ActivityKind.stool).length == 2);
      final cafe = scene((c) => at(c, (a) => a.activity == ActivityKind.cafeTable));
      final chat = scene((c) => c.actors.where((a) => c.isChatting(a.key)).length == 2 &&
          c.actors.any((a) => a.activity == ActivityKind.chat));

      OfficeActor who(OfficeCrowd c, bool Function(OfficeActor a) f) =>
          c.actors.firstWhere((a) => a.mode == ActorMode.atSpot && f(a));
      final sofaAt = OfficePaths.position(who(sofa, (a) => a.activity == ActivityKind.sofa).spotNode!)!;
      final cafeAt = OfficePaths.position(who(cafe, (a) => a.activity == ActivityKind.cafeTable).spotNode!)!;
      final chatAt = OfficePaths.position(who(chat, (a) => a.activity == ActivityKind.chat).spotNode!)!;

      await tester.pumpWidget(testApp(
        Scaffold(
          body: Row(
            children: [
              cell(idle, characters: characters, bg: bg, zoom: 3.5, crowd: sofa, center: sofaAt.translate(0, 40)),
              cell(idle, characters: characters, bg: bg, zoom: 3.5, crowd: stools, center: const Offset(322, 560)),
              cell(idle, characters: characters, bg: bg, zoom: 3.5, crowd: cafe, center: cafeAt.translate(0, -10)),
              cell(idle, characters: characters, bg: bg, zoom: 3.5, crowd: chat, center: chatAt.translate(30, 0)),
            ],
          ),
        ),
        locale: const Locale('th'),
        fonts: true,
      ));
      await tester.pump();
      await tester.pump();
      await expectLater(
        find.byType(Scaffold),
        matchesGoldenFile('goldens/characters_idle_life.png'),
      );
    }, skip: !goldenFontsAvailable);

    testWidgets('food and TCAS walking out through the corridors to the front yard', (tester) async {
      tester.view.physicalSize = const Size(cellW * 4, cellH);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final bg = await tester.runAsync(loadOfficeBg);
      final characters = await tester.runAsync(loadCharacterPainter);
      final idle = OfficeSnapshot(
        tasks: const [],
        statusByKey: {for (final a in StudioRoster.all) a.key: AgentStatus.idle},
      );
      // Walkers placed on the real route nodes (feet on the walkway).
      OfficeCrowd walkers(String who, String node, double phase) {
        final c = OfficeCrowd(random: math.Random(1))..sync(idle);
        c.actor(who)
          ..mode = ActorMode.toSpot
          ..pos = OfficePaths.position(node)!
          ..walkPhase = phase;
        return c;
      }

      Widget at(OfficeCrowd c, String node) => cell(idle,
          characters: characters, bg: bg, zoom: 4, crowd: c, center: OfficePaths.position(node)!.translate(0, -20));
      await tester.pumpWidget(testApp(
        Scaffold(
          body: Row(
            children: [
              at(walkers('food', 'k1b', 0.9), 'k1b'),
              at(walkers('food', 'l1d', 2.4), 'l1d'),
              at(walkers('tcas', 'k2b', 0.9), 'k2b'),
              at(walkers('tcas', 'l2d', 2.4), 'l2d'),
            ],
          ),
        ),
        locale: const Locale('th'),
        fonts: true,
      ));
      await tester.pump();
      await tester.pump();
      await expectLater(
        find.byType(Scaffold),
        matchesGoldenFile('goldens/characters_corridor_trips.png'),
      );
    }, skip: !goldenFontsAvailable);

    testWidgets('video desk: 09 behind the desk in normal colour; front desk pair does not overlap',
        (tester) async {
      tester.view.physicalSize = const Size(cellW * 5, cellH * 2);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final bg = await tester.runAsync(loadOfficeBg);
      final characters = await tester.runAsync(loadCharacterPainter);
      OfficeSnapshot snap(AgentStatus s) => OfficeSnapshot(
            tasks: const [],
            statusByKey: {for (final a in StudioRoster.all) a.key: s},
          );
      final video = OfficeLayout.seatOf('video').sitFeet.translate(-20, 20);
      final front = OfficeLayout.seatOf('serve').sitFeet.translate(40, 30);
      await tester.pumpWidget(testApp(
        Scaffold(
          body: Wrap(
            children: [
              // row 1: the picture alone, idle, working, cancelled (grey by design)
              cell(snap(AgentStatus.idle), characters: const _NoCharacters(), bg: bg, zoom: 4, center: video),
              cell(snap(AgentStatus.idle), characters: characters, bg: bg, zoom: 4, center: video),
              cell(snap(AgentStatus.thinking), characters: characters, bg: bg, zoom: 4, center: video),
              cell(snap(AgentStatus.replied), characters: characters, bg: bg, zoom: 4, center: video),
              cell(snap(AgentStatus.cancelled), characters: characters, bg: bg, zoom: 4, center: video),
              // row 2: the reception desk, serve + TCAS side by side
              cell(snap(AgentStatus.idle), characters: characters, bg: bg, zoom: 4, center: front),
              cell(snap(AgentStatus.thinking), characters: characters, bg: bg, zoom: 4, center: front),
              cell(snap(AgentStatus.error), characters: characters, bg: bg, zoom: 4, center: front),
            ],
          ),
        ),
        locale: const Locale('th'),
        fonts: true,
      ));
      await tester.pump();
      await tester.pump();
      await expectLater(
        find.byType(Scaffold),
        matchesGoldenFile('goldens/characters_video_desk.png'),
      );
    }, skip: !goldenFontsAvailable);
  });
}

/// Draws nothing: shows the background picture on its own.
class _NoCharacters extends OfficeCharacterPainter {
  const _NoCharacters();
  @override
  void paint(Canvas canvas, String agentKey, AgentStatus? status, Rect box, CharacterPose pose,
      {double? walkPhase}) {}
}

void flairTests() {
  group('flair (decoration)', () {
    test('ARB has one Thai and one English line for every chat slot', () {
      for (final s in [OfficeStrings.thai(), OfficeStrings.english()]) {
        expect(s.flairChatLines.length, kFlairChatLineCount);
        expect(s.flairChatLines.toSet().length, kFlairChatLineCount);
        expect(s.flairChatLines.every((l) => l.trim().isNotEmpty), isTrue);
      }
    });
  });
}

void seatedMotionTests() {
  group('seatedMotion: six statuses move differently', () {
    ({double dx, double dy, double rot, double sy}) at(AgentStatus? s, double t) =>
        OfficeGame.seatedMotion(s, t: t, clock: t, w: 100, seed: 0);

    test('every status has its own signature over time', () {
      final sigs = <String>{};
      for (final s in AgentStatus.values) {
        final b = StringBuffer();
        for (var i = 0; i < 40; i++) {
          final m = at(s, i * 0.1);
          b.write('${m.dx.toStringAsFixed(3)},${m.dy.toStringAsFixed(3)},'
              '${m.rot.toStringAsFixed(3)};');
        }
        sigs.add(b.toString());
      }
      expect(sigs.length, AgentStatus.values.length);
    });

    test('unknown status moves exactly like idle (no "?" pose)', () {
      for (var i = 0; i < 40; i++) {
        expect(at(null, i * 0.1), at(AgentStatus.idle, i * 0.1));
      }
    });

    test('timeout slumps and cancelled droops without moving', () {
      for (final s in [AgentStatus.timeout, AgentStatus.cancelled]) {
        final a = at(s, 0.3), b = at(s, 2.9);
        expect(a.dy, b.dy);
        expect(a.rot, b.rot);
        expect(a.dy, greaterThan(0));
      }
      expect(at(AgentStatus.timeout, 1).rot, greaterThan(0.1));
    });

    test('thinking bobs up, error shakes sideways, replied nods', () {
      final up = [for (var i = 0; i < 30; i++) at(AgentStatus.thinking, i * 0.05).dy];
      expect(up.any((d) => d < -0.5), isTrue);
      final sh = [for (var i = 0; i < 30; i++) at(AgentStatus.error, i * 0.01).dx];
      expect(sh.reduce(math.max) - sh.reduce(math.min), greaterThan(0.5));
      final nod = [for (var i = 0; i < 40; i++) at(AgentStatus.replied, i * 0.1).dy];
      expect(nod.any((d) => d < -0.5), isTrue);
    });
  });
}
