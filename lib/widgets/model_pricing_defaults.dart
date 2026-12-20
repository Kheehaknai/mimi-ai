import '../services/token_usage_tracker.dart';

/// Reference price type (per 1M tokens; per-request mode uses [pricePerRequest]).
///
/// 全部是 UI 层参考默认值，仅用于未手动配置单价时给出可参考的成本估算，
/// 全部可由用户在 Token 统计页编辑覆盖。服务层 [TokenUsageTracker] 对模型名无知。
/// 价格随厂商调整，仅供参考。
class DefaultModelPrice {
  const DefaultModelPrice({
    this.mode = BillingMode.token,
    this.inputPricePerMillion = 0.0,
    this.cachedInputPricePerMillion = 0.0,
    this.outputPricePerMillion = 0.0,
    this.pricePerRequest = 0.0,
  });

  final BillingMode mode;
  final double inputPricePerMillion;
  final double cachedInputPricePerMillion;
  final double outputPricePerMillion;
  final double pricePerRequest;

  PriceConfig toPriceConfig() => PriceConfig(
        mode: mode,
        inputPricePerMillion: inputPricePerMillion,
        cachedInputPricePerMillion: cachedInputPricePerMillion,
        outputPricePerMillion: outputPricePerMillion,
        pricePerRequest: pricePerRequest,
      );
}

/// No built-in reference prices: the former table held CNY prices that do not
/// match the app's currency-neutral display. Costs stay hidden until the user
/// enters a price for a model on the token usage page.
const Map<String, DefaultModelPrice> modelPricingDefaults = {};

/// 取模型参考单价：精确匹配 → 子串回落 → 全 0（需用户自配）。
DefaultModelPrice defaultPriceForModel(String model) {
  final exact = modelPricingDefaults[model];
  if (exact != null) return exact;
  final lower = model.toLowerCase();
  for (final e in modelPricingDefaults.entries) {
    if (lower.contains(e.key.toLowerCase())) return e.value;
  }
  return const DefaultModelPrice();
}

/// 取模型参考单价，封装为 [PriceConfig]（供 [TokenUsageTracker] 计算与 UI 编辑初值）。
PriceConfig defaultPriceConfig(String model) =>
    defaultPriceForModel(model).toPriceConfig();
