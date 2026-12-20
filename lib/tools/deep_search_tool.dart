import 'dart:convert';

import '../core/service_locator.dart';
import '../l10n/locale_controller.dart';
import '../services/ai_service.dart';
import '../widgets/ai_settings.dart';
import 'base_tool.dart';
import 'searxng_search_tool.dart';
import 'tavily_search_tool.dart';
import 'web_fetch_tool.dart';
import 'tool_progress_bus.dart';
import 'deep_search_tool.g.dart';

/// 深度搜索工具（方案②：工具内 LLM 综合）。
///
/// 复用现有 [SearxngSearchTool] / [TavilySearchTool] / [WebFetchTool] 做多轮检索 + 精读，
/// 并调用当前厂商的 LLM（[AIService.complete]）做子问题拆解与最终综合。
/// 全程通过 [ToolProgressBus] 播整体进度，不触碰 delegate_task 阻塞内核。
class DeepSearchTool extends AgentTool {
  /// Needs at least one web search backend.
  @override
  bool get isConfigured =>
      SearxngSearchTool().isConfigured || TavilySearchTool().isConfigured;

  @override
  String get name => 'deep_search';

  @override
  String get description => deepSearchToolDescription;

  @override
  Map<String, dynamic> get parameters => {
        'type': 'object',
        'properties': {
          'query': {
            'type': 'string',
            'description': 'The question or topic to research in depth',
          },
          'max_rounds': {
            'type': 'integer',
            'description': 'Number of search-and-read iterations, 1-4, default 3',
          },
          'max_results_per_query': {
            'type': 'integer',
            'description': 'Search results per sub-query per round, 1-8, default 5',
          },
          'fetch_top_n': {
            'type': 'integer',
            'description': 'Top N results to select and read in full each round, 1-5, default 3',
          },
        },
        'required': ['query'],
      };

  final SearxngSearchTool _searxng = SearxngSearchTool();
  final TavilySearchTool _tavily = TavilySearchTool();
  final WebFetchTool _webFetch = WebFetchTool();

  @override
  Future<String> execute(Map<String, dynamic> args) async {
    final query = (args['query'] as String?)?.trim();
    if (query == null || query.isEmpty) return 'Error: please provide the question to research';
    final maxRounds = ((args['max_rounds'] as num?)?.toInt() ?? 3).clamp(1, 4);
    final perQuery =
        ((args['max_results_per_query'] as num?)?.toInt() ?? 5).clamp(1, 8);
    final fetchTopN = ((args['fetch_top_n'] as num?)?.toInt() ?? 3).clamp(1, 5);

    final bus = ToolProgressBus.instance;
    bus.updateDetailed(
      ToolProgressBus.summaryToolName,
      0.0,
      message: currentL10n().toolDeepSearchStart(query),
    );

    // 1) 拆解子问题
    final subQueries = await _planSubQueries(query);
    if (subQueries.isEmpty) {
      return 'Unable to break the research question into sub-questions; please rephrase and try again.';
    }

    // 2) 多轮搜索 + 精读
    final materials = <String, String>{}; // url -> 正文
    final titles = <String, String>{}; // url -> 标题
    final total = subQueries.length * maxRounds;
    var done = 0;
    for (var round = 0; round < maxRounds; round++) {
      for (final sq in subQueries) {
        done++;
        bus.updateDetailed(
          ToolProgressBus.summaryToolName,
          done / total,
          message: currentL10n().toolDeepSearchRound(round + 1, sq),
        );
        final results = await _search(sq, perQuery);
        var fetched = 0;
        for (final r in results) {
          if (fetched >= fetchTopN) {
            break;
          }
          final url = r['url'];
          if (url == null || url.isEmpty || materials.containsKey(url)) {
            continue;
          }
          final content =
              await _webFetch.execute({'url': url, 'max_length': 4000});
          if (content.startsWith('Error') ||
              content.startsWith('Webpage') ||
              content.startsWith('Unable')) {
            continue;
          }
          materials[url] = content;
          titles[url] = r['title'] ?? '';
          fetched++;
        }
      }
      // 早停：两轮后且材料已较充分则不再迭代
      if (round >= 1 && materials.length >= subQueries.length * 2) {
        break;
      }
    }

    if (materials.isEmpty) {
      return 'Deep search found no usable material. Check that SearXNG (SEARXNG_BASE_URL) or '
          'Tavily (TAVILY_API_KEY) is configured as a search source.';
    }

    bus.updateDetailed(
      ToolProgressBus.summaryToolName,
      0.95,
      message: currentL10n().toolDeepSearchSynthesizing,
    );
    final answer = await _synthesize(query, materials, titles);
    bus.updateDetailed(
      ToolProgressBus.summaryToolName,
      1.0,
      message: currentL10n().toolDeepSearchDone,
    );
    return answer;
  }

  /// 用 LLM 把问题拆成若干子问题；无配置或解析失败时退化为原问题。
  Future<List<String>> _planSubQueries(String query) async {
    final ai = _makeAi();
    if (ai == null) return [query];
    const sys = 'You are a research planning assistant. Split the user\'s question into 3-5 specific sub-questions, '
        'covering different angles for thorough searching. Output only a JSON array (list of strings), no other text. '
        'Example: ["sub-question 1","sub-question 2"].';
    final text = await ai.complete([
      {'role': 'system', 'content': sys},
      {'role': 'user', 'content': 'Question: $query'},
    ]);
    return _parseStringList(text) ?? [query];
  }

  /// 综合答案：带编号资料 + 引用 [n] + 来源列表。
  Future<String> _synthesize(
    String query,
    Map<String, String> materials,
    Map<String, String> titles,
  ) async {
    final ai = _makeAi();
    if (ai == null) return _fallbackSummary(query, materials, titles);

    final buf = StringBuffer();
    var idx = 0;
    materials.forEach((url, content) {
      idx++;
      buf.writeln('[$idx] (${titles[url] ?? url}) $url');
      final capped =
          content.length > 2500 ? '${content.substring(0, 2500)}…' : content;
      buf.writeln(capped);
      buf.writeln();
    });

    const sys = 'You are a research synthesis assistant. Using the numbered material below, write, in the same language as the user\'s question (Thai or English), '
        'a clearly structured, in-depth answer to the user\'s question, citing sources in the text as [n] (n is the material number). '
        'End with a "## Sources" section listing the title and URL for every [n]. Answer only from the material, '
        'and state honestly what the material does not cover.';
    final text = await ai.complete([
      {'role': 'system', 'content': sys},
      {
        'role': 'user',
        'content': 'Question: $query\n\nMaterial:\n${buf.toString()}',
      },
    ]);
    return text.isNotEmpty ? text : _fallbackSummary(query, materials, titles);
  }

  /// 无 LLM 配置时的退化输出：直接罗列整理后的资料。
  String _fallbackSummary(
    String query,
    Map<String, String> materials,
    Map<String, String> titles,
  ) {
    final buf = StringBuffer();
    buf.writeln('# $query (collected material, not synthesized)\n');
    var i = 0;
    materials.forEach((url, content) {
      i++;
      buf.writeln('## [$i] ${titles[url] ?? url}');
      final capped =
          content.length > 1500 ? '${content.substring(0, 1500)}…' : content;
      buf.writeln(capped);
      buf.writeln('Source: $url\n');
    });
    return buf.toString().trim();
  }

  /// 优先 SearXNG，未配置/失败时回退 Tavily；返回结构化结果列表。
  Future<List<Map<String, String>>> _search(String q, int n) async {
    final sx = await _searxng.execute({'query': q, 'max_results': n});
    if (!sx.startsWith('SearXNG') &&
        !sx.startsWith('Error') &&
        sx.trim().isNotEmpty) {
      final parsed = _parseResults(sx);
      if (parsed.isNotEmpty) return parsed;
    }
    final tv = await _tavily.execute({'query': q, 'max_results': n});
    if (!tv.startsWith('Tavily') &&
        !tv.startsWith('Error') &&
        tv.trim().isNotEmpty) {
      return _parseResults(tv);
    }
    return [];
  }

  /// 解析搜索工具返回的「1. 标题 / 摘要 / URL」文本为结构化列表。
  List<Map<String, String>> _parseResults(String text) {
    final lines = text.split('\n');
    final out = <Map<String, String>>[];
    for (var i = 0; i < lines.length; i++) {
      final m = RegExp(r'^\d+\.\s+(.+)$').firstMatch(lines[i]);
      if (m == null) {
        continue;
      }
      final title = m.group(1)!.trim();
      var content = '';
      var url = '';
      for (var j = i + 1; j < lines.length; j++) {
        final l = lines[j];
        if (RegExp(r'^\d+\.\s+').hasMatch(l)) {
          break;
        }
        final trimmed = l.trim();
        if (trimmed.startsWith('http://') || trimmed.startsWith('https://')) {
          url = trimmed;
        } else if (trimmed.isNotEmpty) {
          content = trimmed;
        }
      }
      if (url.isNotEmpty) {
        out.add({'title': title, 'content': content, 'url': url});
      }
    }
    return out;
  }

  /// 容错解析 LLM 返回的 JSON 字符串数组。
  List<String>? _parseStringList(String text) {
    var t = text.trim();
    if (t.startsWith('```')) {
      t = t.replaceFirst(RegExp(r'^```[a-zA-Z]*\n?'), '');
      t = t.replaceFirst(RegExp(r'\n?```$'), '');
      t = t.trim();
    }
    try {
      final decoded = jsonDecode(t);
      if (decoded is List) {
        return decoded
            .whereType<String>()
            .map((e) => e.trim())
            .where((e) => e.isNotEmpty)
            .toList();
      }
    } catch (_) {
      // 忽略，交给调用方退化处理
    }
    return null;
  }

  /// 按当前厂商配置构造一个用于内部子调用的 AIService；无配置返回 null。
  AIService? _makeAi() {
    try {
      final s = getIt<AISettings>();
      if (!s.hasVendor) return null;
      return AIService(
        baseUrl: s.baseUrl,
        apiKey: s.apiKey,
        model: s.effectiveModel,
        thinkingEffort: s.thinkingEffort,
        isAnthropic: s.selectedVendor?.isAnthropic ?? false,
        provider: s.selectedVendor?.name ?? '',
      );
    } catch (_) {
      return null;
    }
  }
}
