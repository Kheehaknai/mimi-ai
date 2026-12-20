import 'dart:convert';

import '../tools/base_tool.dart';
import 'tool_registry.dart';
import 'tool_search_tool.g.dart';

/// 按需发现低频/场景化工具。
///
/// 返回匹配的工具列表（含名称、描述、参数），供后续通过 [defer_execute_tool] 调用。
class ToolSearchTool extends AgentTool {
  ToolSearchTool({required this.registry});

  final ToolRegistry registry;

  @override
  String get name => 'tool_search';

  @override
  String get description => toolSearchToolDescription;

  @override
  Map<String, dynamic> get parameters => {
    'type': 'object',
    'properties': {
      'query': {
        'type': 'string',
        'description': '你想做的事或目标工具名称关键字，如"AI日报"、"生成图片"、"企业ERP"',
      },
    },
    'required': ['query'],
  };

  @override
  Future<String> execute(Map<String, dynamic> args) async {
    final query = (args['query'] as String?)?.trim() ?? '';
    if (query.isEmpty) return '错误: 请提供 query';

    // MIMI AI: a model that searches for a tool it already has wastes one
    // request per attempt, so name the direct call instead of "not found".
    final asked = query.toLowerCase();
    for (final tool in registry.all) {
      if (asked.contains(tool.name.toLowerCase())) {
        return '"${tool.name}" is already loaded. Do not search again; call ${tool.name} directly.';
      }
    }

    final matches = registry.searchDiscoverable(query);
    if (matches.isEmpty && registry.has('delegate_task')) {
      return 'No deferred tool matches "$query". Do not search again: if a team member can do this, call delegate_task directly.';
    }
    if (matches.isEmpty) {
      return '未找到与 "$query" 匹配的延迟工具。';
    }
    return jsonEncode(matches);
  }
}
