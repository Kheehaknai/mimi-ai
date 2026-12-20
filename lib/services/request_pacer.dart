import 'package:flutter/foundation.dart';

/// Spaces AI requests so each provider gets at most [maxPerWindow] per
/// [window] (sliding). Callers get their slot in call order (a queue).
class RequestPacer {
  RequestPacer({
    this.maxPerWindow = 12,
    this.window = const Duration(minutes: 1),
  });

  /// 12 leaves headroom below the 15 per minute of Gemini Flash Lite (free).
  final int maxPerWindow;
  final Duration window;

  /// Test hook: replaces the clock.
  @visibleForTesting
  DateTime Function() now = DateTime.now;

  final Map<String, List<DateTime>> _slots = {};

  /// Reserves the next free slot for the provider of [url] and returns how
  /// long to wait for it. Local servers (Ollama) have no quota: never wait.
  Duration reserve(String url) {
    final host = Uri.tryParse(url)?.host ?? '';
    if (isLocalHost(host)) return Duration.zero;
    final t = now();
    final slots = _slots.putIfAbsent(host, () => []);
    slots.removeWhere((s) => !s.add(window).isAfter(t));
    var slot = t;
    if (slots.length >= maxPerWindow) {
      final free = slots[slots.length - maxPerWindow].add(window);
      if (free.isAfter(slot)) slot = free;
    }
    slots.add(slot);
    return slot.difference(t);
  }

  @visibleForTesting
  void reset() {
    _slots.clear();
    now = DateTime.now;
  }

  static bool isLocalHost(String host) =>
      host == 'localhost' ||
      host == '::1' ||
      RegExp(
        r'^(127\.|10\.|192\.168\.|172\.(1[6-9]|2\d|3[01])\.)',
      ).hasMatch(host);
}
