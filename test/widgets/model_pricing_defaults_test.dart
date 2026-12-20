import 'package:flutter_test/flutter_test.dart';
import 'package:personal_agent_app/services/token_usage_tracker.dart';
import 'package:personal_agent_app/widgets/model_pricing_defaults.dart';

void main() {
  test('no built-in prices: every model defaults to zero until user sets one', () {
    expect(modelPricingDefaults, isEmpty);
    for (final m in ['deepseek-chat', 'gpt-4o', 'gemini-3.5-flash-lite', 'x']) {
      final p = defaultPriceConfig(m);
      expect(p.inputPricePerMillion, 0);
      expect(p.outputPricePerMillion, 0);
      expect(p.pricePerRequest, 0);
    }
    final rec = TokenUsageRecord(inputTokens: 1000, outputTokens: 500, requestCount: 3);
    expect(computeCost(rec, defaultPriceConfig('gpt-4o')), 0);
  });
}
