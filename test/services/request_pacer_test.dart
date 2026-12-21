import 'package:flutter_test/flutter_test.dart';
import 'package:personal_agent_app/services/request_pacer.dart';

void main() {
  const gemini = 'https://generativelanguage.googleapis.com/v1beta/openai/x';
  late DateTime clock;
  late RequestPacer pacer;

  setUp(() {
    clock = DateTime(2026, 1, 1, 12);
    pacer = RequestPacer()..now = () => clock;
  });

  void advance(int seconds) => clock = clock.add(Duration(seconds: seconds));

  test('default limit is 12 per minute', () {
    expect(pacer.maxPerWindow, 12);
    expect(pacer.window, const Duration(minutes: 1));
  });

  test('12 pass at once, later ones wait for the oldest to expire', () {
    for (var i = 0; i < 12; i++) {
      expect(pacer.reserve(gemini), Duration.zero);
      advance(1);
    }
    // 12 s after the first request: it frees its slot at 60 s.
    expect(pacer.reserve(gemini), const Duration(seconds: 48));
    expect(pacer.reserve(gemini), const Duration(seconds: 49));
  });

  test('never more than 12 sends in any 60 s, even for a burst of 40', () {
    final sends = <DateTime>[
      for (var i = 0; i < 40; i++) clock.add(pacer.reserve(gemini)),
    ];
    for (final s in sends) {
      final end = s.add(const Duration(minutes: 1));
      expect(
        sends.where((x) => !x.isBefore(s) && x.isBefore(end)).length,
        lessThanOrEqualTo(12),
      );
    }
  });

  test('providers have separate limits', () {
    for (var i = 0; i < 12; i++) {
      pacer.reserve(gemini);
    }
    expect(pacer.reserve('https://api.openai.com/v1/x'), Duration.zero);
  });

  test('local Ollama is never queued', () {
    for (var i = 0; i < 30; i++) {
      expect(
        pacer.reserve('http://10.0.2.2:11434/v1/chat/completions'),
        Duration.zero,
      );
    }
  });

  test('slots free up after a minute', () {
    for (var i = 0; i < 12; i++) {
      pacer.reserve(gemini);
    }
    advance(60);
    expect(pacer.reserve(gemini), Duration.zero);
  });
}
