import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:personal_agent_app/office/office_flair.dart';

void main() {
  test('flair switch exists and the per-frame budget is small', () {
    expect(kOfficeFlair, isA<bool>());
    final b = FlairBudget();
    var drawn = 0;
    for (var i = 0; i < 100; i++) {
      if (b.take()) drawn++;
    }
    expect(drawn, kOfficeFlairMaxPerFrame);
    expect(kOfficeFlairMaxPerFrame, lessThanOrEqualTo(10));
  });

  test('exactly one of a chatting pair speaks in every slot, and they take turns', () {
    for (var slot = 0; slot < 20; slot++) {
      final a = flairIsSpeaker('dev', 'graphic', slot);
      final b = flairIsSpeaker('graphic', 'dev', slot);
      expect(a != b, isTrue);
      if (slot > 0) expect(a != flairIsSpeaker('dev', 'graphic', slot - 1), isTrue);
    }
  });

  test('chat lines are deterministic, in range and change over time', () {
    final seen = <int>{};
    for (var slot = 0; slot < 12; slot++) {
      final i = flairChatLine('devgraphic', slot);
      expect(i, inInclusiveRange(0, kFlairChatLineCount - 1));
      expect(i, flairChatLine('devgraphic', slot));
      seen.add(i);
    }
    expect(seen.length, kFlairChatLineCount);
  });

  testWidgets('golden: sleeping Z, coffee bubble and steam shapes', (tester) async {
    tester.view.physicalSize = const Size(480, 200);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      RepaintBoundary(
        child: CustomPaint(size: const Size(480, 200), painter: _FlairSheet()),
      ),
    );
    await expectLater(
      find.byType(RepaintBoundary).first,
      matchesGoldenFile('goldens/office_flair_shapes.png'),
    );
  });
}

class _FlairSheet extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRect(Offset.zero & size, Paint()..color = const Color(0xFF8DAA6A));
    for (var i = 0; i < 3; i++) {
      paintSleepZ(canvas, Offset(30.0 + i * 60, 180), 0.5 + 1.1 * i, 6);
    }
    paintCoffeeBubble(canvas, const Offset(220, 90), 6);
    for (var i = 0; i < 2; i++) {
      paintMusicNote(canvas, Offset(150.0 + i * 40, 170), 0.8 * i, 6);
    }
    for (var i = 0; i < 3; i++) {
      paintSteam(canvas, Offset(340.0 + i * 50, 180), 0.8 * i, 4);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter old) => false;
}
