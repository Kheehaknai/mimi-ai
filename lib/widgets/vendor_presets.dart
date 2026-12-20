/// Ready-made AI vendor settings shown in onboarding and in "Add vendor".
///
/// MIMI AI targets free providers first: Gemini (Google AI Studio, free tier)
/// and a local Ollama server for development. No API key is stored here; the
/// user types their own key in the app (it goes to secure storage).
class VendorPreset {
  final String name;
  final String baseUrl;
  final String model;

  /// False for local servers that ignore the key (Ollama).
  final bool needsKey;

  /// Free tier whose prompts may be used by the provider to improve services.
  final bool freeTierDataNotice;

  const VendorPreset({
    required this.name,
    required this.baseUrl,
    required this.model,
    this.needsKey = true,
    this.freeTierDataNotice = false,
  });

  /// Sent as the bearer token when the server needs none (Ollama ignores it).
  /// Not a secret; needed because the app treats an empty key as "no vendor".
  static const String placeholderKey = 'ollama';
}

const List<VendorPreset> kVendorPresets = [
  VendorPreset(
    name: 'Gemini',
    baseUrl: 'https://generativelanguage.googleapis.com/v1beta/openai',
    // Starting value only, editable in Settings > Model. Flash Lite has the
    // highest free RPM (15). Id from Google's docs; confirm with GET /models.
    model: 'gemini-3.5-flash-lite',
    freeTierDataNotice: true,
  ),
  VendorPreset(
    name: 'Ollama',
    // 10.0.2.2 = the host PC as seen from the Android emulator.
    baseUrl: 'http://10.0.2.2:11434/v1',
    model: 'qwen3:4b',
    needsKey: false,
  ),
  VendorPreset(
    name: 'DeepSeek',
    baseUrl: 'https://api.deepseek.com/v1',
    model: 'deepseek-chat',
  ),
  VendorPreset(
    name: 'OpenAI',
    baseUrl: 'https://api.openai.com/v1',
    model: 'gpt-4o',
  ),
  VendorPreset(
    name: 'Agnes',
    baseUrl: 'https://apihub.agnes-ai.com/v1',
    model: 'agnes-2.0-flash',
  ),
];

VendorPreset? vendorPresetByName(String name) {
  for (final p in kVendorPresets) {
    if (p.name == name) return p;
  }
  return null;
}
