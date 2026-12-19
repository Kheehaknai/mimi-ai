// 集中放 Agent 群相关的工具/解析函数，避免 widgets 互相 import
import '../../models/agent.dart';
import '../../l10n/app_localizations.dart';

/// 从一段消息文本中解析精确匹配的 @Agent 名字列表
/// 规则：扫描 @xxx，xxx 必须是 group 里的某个 Agent.name（精确匹配）
List<String> parseMentions(String text, List<Agent> groupAgents) {
  final reg = RegExp(r'@([\p{L}\p{N}_\-]+)', unicode: true);
  final names = groupAgents.map((a) => a.name).toSet();
  final result = <String>[];
  for (final m in reg.allMatches(text)) {
    final name = m.group(1) ?? '';
    if (names.contains(name) && !result.contains(name)) {
      result.add(name);
    }
  }
  return result;
}

/// 工具列表（建群/编辑 Agent 时勾选用）—— 与 chat_helpers 里的中文 label 对齐
class ToolOption {
  final String name;
  final String label;
  const ToolOption(this.name, this.label);
}

const List<ToolOption> kAgentToolOptions = [
  ToolOption('weather', 'Weather'),
  ToolOption('searxng_search', 'SearXNG search'),
  ToolOption('tavily_search', 'Tavily search'),
  ToolOption('web_fetch', 'Fetch web page'),
  ToolOption('tool_search', 'Discover tools'),
  ToolOption('defer_execute_tool', 'Run deferred tool'),
  ToolOption('generate_image', 'Generate image'),
  ToolOption('generate_video', 'Generate video'),
];

/// 方案 A 严格隔离：会修改用户状态的工具黑名单
/// Agent 编辑页不让勾选这些；旧数据迁移时也用这个过滤
const Set<String> kAgentWriteStateTools = {
  'save_note',
  'reminder',
  'file_manager',
  'clipboard',
  'calendar_add',
  'calendar_delete',
};

/// 已下线的工具：旧 Agent 数据迁移时自动剔除
const Set<String> kDeprecatedTools = {
  'get_current_time',
  'web_search',
  'save_memory',
  'manage_memory',
};

/// Localized label for a tool id (falls back to the raw name for unknown tools).
String toolOptionLabel(AppLocalizations l, String name) {
  switch (name) {
    case 'weather': return l.toolWeather;
    case 'searxng_search': return l.toolSearxng;
    case 'tavily_search': return l.toolTavily;
    case 'web_fetch': return l.toolWebFetch;
    case 'tool_search': return l.toolToolSearch;
    case 'defer_execute_tool': return l.toolDeferExecute;
    case 'generate_image': return l.toolGenerateImage;
    case 'generate_video': return l.toolGenerateVideo;
    default: return name;
  }
}

/// Joined localized labels for the selected tools, for display on cards.
String toolOptionsLabel(AppLocalizations l, List<String> names) {
  if (names.isEmpty) return l.toolNone;
  return names.map((n) => toolOptionLabel(l, n)).join(' · ');
}

/// 从工具列表中剔除写操作类及已下线工具（数据迁移/历史 Agent 清理用）
List<String> filterAgentTools(List<String> tools) {
  return tools
      .where(
        (n) =>
            !kAgentWriteStateTools.contains(n) && !kDeprecatedTools.contains(n),
      )
      .toList();
}
