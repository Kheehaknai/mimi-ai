import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:personal_agent_app/core/studio_roster.dart';
import 'package:personal_agent_app/office/office_layout.dart';
import 'package:personal_agent_app/office/office_paths.dart';

void main() {
  /// Safety distance kept from every obstacle, in picture pixels.
  const margin = 2.0;

  test('every node of every edge exists', () {
    for (final e in OfficePaths.edges) {
      expect(OfficePaths.position(e.$1), isNotNull, reason: e.$1);
      expect(OfficePaths.position(e.$2), isNotNull, reason: e.$2);
    }
  });

  test('no walking node sits inside an obstacle or outside the picture', () {
    OfficePaths.nodes.forEach((id, p) {
      if (id.startsWith('act_')) return; // spots sit on furniture by design
      expect(p.dx, inInclusiveRange(0, OfficeLayout.imageW), reason: id);
      expect(p.dy, inInclusiveRange(0, OfficeLayout.imageH), reason: id);
      for (final r in OfficePaths.obstacles) {
        expect(r.inflate(margin).contains(p), isFalse, reason: '$id inside $r');
      }
    });
  });

  test('no walking edge crosses an obstacle', () {
    for (final e in OfficePaths.edges) {
      if (OfficePaths.isSitEdge(e) || OfficePaths.isSpotEdge(e)) continue;
      final a = OfficePaths.position(e.$1)!;
      final b = OfficePaths.position(e.$2)!;
      for (final r in OfficePaths.obstacles) {
        expect(
          OfficePaths.segmentHitsRect(a, b, r, margin: margin),
          isFalse,
          reason: '${e.$1} → ${e.$2} crosses $r',
        );
      }
    }
  });

  test('feet clearance: the walker\'s feet band never touches an obstacle', () {
    // A figure is drawn on top of the (flat) picture, so it only looks right
    // while its feet stay clear of every obstacle: furniture north of the
    // feet is behind the figure, furniture south of them never overlaps it.
    const halfFoot = 9.0, band = 3.0;
    final bad = <String>[];
    for (final e in OfficePaths.edges) {
      if (OfficePaths.isSitEdge(e) || OfficePaths.isSpotEdge(e)) continue;
      final a = OfficePaths.position(e.$1)!;
      final b = OfficePaths.position(e.$2)!;
      for (final r in OfficePaths.obstacles) {
        final grown = Rect.fromLTRB(
            r.left - halfFoot, r.top - band, r.right + halfFoot, r.bottom + band);
        if (OfficePaths.segmentHitsRect(a, b, grown)) {
          bad.add('${e.$1}→${e.$2} vs $r');
        }
      }
    }
    expect(bad, isEmpty, reason: bad.join('\n'));
  });

  test('sit moves are short and start at the matching stand spot', () {
    var sit = 0;
    for (final e in OfficePaths.edges) {
      if (!e.$2.startsWith('seat_')) continue;
      sit++;
      expect(OfficePaths.isSitEdge(e), isTrue, reason: '${e.$1} → ${e.$2}');
      final d = (OfficePaths.position(e.$1)! - OfficePaths.position(e.$2)!).distance;
      expect(d, lessThanOrEqualTo(100), reason: '${e.$1} → ${e.$2}');
    }
    expect(sit, 10);
  });

  test('the checker itself detects a crossing', () {
    const wall = Rect.fromLTRB(100, 100, 120, 200);
    expect(OfficePaths.segmentHitsRect(const Offset(50, 150), const Offset(200, 150), wall), isTrue);
    expect(OfficePaths.segmentHitsRect(const Offset(50, 50), const Offset(200, 50), wall), isFalse);
    expect(OfficePaths.segmentHitsRect(const Offset(50, 50), const Offset(110, 120), wall), isTrue);
    expect(OfficePaths.segmentHitsRect(const Offset(10, 150), const Offset(99, 150), wall), isFalse);
    expect(
      OfficePaths.segmentHitsRect(const Offset(10, 150), const Offset(99, 150), wall, margin: 2),
      isTrue,
    );
  });

  group('routes', () {
    test('every seat is reachable from every other seat', () {
      final keys = StudioRoster.all.map((a) => a.key).toList();
      for (final a in keys) {
        for (final b in keys) {
          expect(
            OfficePaths.route(OfficePaths.seatNode(a), OfficePaths.seatNode(b)),
            isNotNull,
            reason: '$a → $b',
          );
        }
      }
    });

    test('every wander spot is reachable from the front desk', () {
      for (final w in OfficePaths.wanderSpots) {
        expect(OfficePaths.route('seat_serve', w), isNotNull, reason: w);
      }
    });

    test('route is shortest and symmetric', () {
      final ab = OfficePaths.routePoints('seat_serve', 'seat_pm')!;
      final ba = OfficePaths.routePoints('seat_pm', 'seat_serve')!;
      expect(OfficePaths.length(ab), closeTo(OfficePaths.length(ba), 1e-6));
      // The long way through the lobby is the only way into the management room.
      final ids = OfficePaths.route('seat_serve', 'seat_pm')!;
      expect(ids, containsAll(['k1a', 'l1', 'l3', 'dD']));
      // Going from the front desk to the production desks stays in the hall + room.
      final dev = OfficePaths.route('seat_serve', 'seat_dev')!;
      expect(dev, containsAll(['hA', 'dA']));
      expect(dev, isNot(contains('l1')));
    });

    test('no route is longer than a detour that goes through the lobby twice', () {
      final keys = StudioRoster.all.map((a) => a.key).toList();
      for (final a in keys) {
        for (final b in keys) {
          final r = OfficePaths.routePoints(OfficePaths.seatNode(a), OfficePaths.seatNode(b))!;
          expect(OfficePaths.length(r), lessThan(4500), reason: '$a → $b');
        }
      }
    });

    test('unknown nodes give no route', () {
      expect(OfficePaths.route('seat_serve', 'nowhere'), isNull);
    });
  });
}
