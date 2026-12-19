import 'package:flutter_test/flutter_test.dart';
import 'package:personal_agent_app/widgets/vendor_presets.dart';

void main() {
  test('free providers come first: Gemini then Ollama', () {
    expect(kVendorPresets[0].name, 'Gemini');
    expect(kVendorPresets[1].name, 'Ollama');
  });

  test(
    'Gemini uses the OpenAI-compatible endpoint and shows the data notice',
    () {
      final g = vendorPresetByName('Gemini')!;
      expect(
        g.baseUrl,
        'https://generativelanguage.googleapis.com/v1beta/openai',
      );
      expect(g.needsKey, isTrue);
      expect(g.freeTierDataNotice, isTrue);
      expect(g.model, isNotEmpty);
    },
  );

  test('Ollama needs no key and targets the host from the emulator', () {
    final o = vendorPresetByName('Ollama')!;
    expect(o.needsKey, isFalse);
    expect(o.baseUrl, startsWith('http://10.0.2.2:11434'));
  });

  test('every preset has a model (empty model sends no model)', () {
    for (final p in kVendorPresets) {
      expect(p.model, isNotEmpty, reason: p.name);
    }
  });
}
