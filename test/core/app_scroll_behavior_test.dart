import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:personal_agent_app/core/app_scroll_behavior.dart';

void main() {
  testWidgets('no overscroll indicator and clamping physics', (tester) async {
    await tester.pumpWidget(MaterialApp(
      scrollBehavior: const NoGlowNoBounceScrollBehavior(),
      home: Scaffold(
        body: ListView(
          children: [for (var i = 0; i < 50; i++) SizedBox(height: 60, child: Text('$i'))],
        ),
      ),
    ));
    expect(find.byType(StretchingOverscrollIndicator), findsNothing);
    expect(find.byType(GlowingOverscrollIndicator), findsNothing);

    final ctx = tester.element(find.byType(ListView));
    expect(ScrollConfiguration.of(ctx).getScrollPhysics(ctx),
        isA<ClampingScrollPhysics>());

    // Drag past the top: offset must stay at 0 (no bounce / stretch).
    await tester.fling(find.byType(ListView), const Offset(0, 400), 2000);
    await tester.pump();
    final state = tester.state<ScrollableState>(find.byType(Scrollable));
    expect(state.position.pixels, 0);
  });

  testWidgets('text scale is clamped', (tester) async {
    double? seen;
    await tester.pumpWidget(MediaQuery(
      data: const MediaQueryData(textScaler: TextScaler.linear(2.0)),
      child: MaterialApp(
        builder: clampTextScale,
        home: Builder(builder: (c) {
          seen = MediaQuery.of(c).textScaler.scale(10);
          return const SizedBox();
        }),
      ),
    ));
    expect(seen, closeTo(10 * kMaxTextScale, 0.001));
  });

  test('no BouncingScrollPhysics or pinch zoom left in lib', () {
    final bad = <String>[];
    for (final e in Directory('lib').listSync(recursive: true)) {
      if (e is! File || !e.path.endsWith('.dart')) continue;
      final t = e.readAsStringSync();
      if (t.contains('BouncingScrollPhysics')) bad.add('${e.path} bounce');
      if (RegExp(r'InteractiveViewer\(').hasMatch(t) &&
          !t.contains('scaleEnabled: false')) {
        bad.add('${e.path} zoom');
      }
    }
    expect(bad, isEmpty);
  });
}
