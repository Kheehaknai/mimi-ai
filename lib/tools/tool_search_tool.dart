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
        'description': 'What you want to do, or a keyword of the target tool name, e.g. "AI daily", "generate image", "enterprise ERP"',
      },
    },
    'required': ['query'],
  };

  @override
  Future<String> execute(Map<String, dynamic> args) async {
    final query = (args['query'] as String?)?.trim() ?? '';
    if (query.isEmpty) return 'Error: please provide query';

    // MIMI AI: a model that searches for a tool it already has wastes one
    // request per attempt, so name the direct call instead of "not found".
    final asked = query.toLowerCase();
    for (final tool in registry.all) {
      if (asked.contains(tool.name.toLowerCase())) {
        return '"${tool.name}" is already loaded. Do not search again; call ${tool.name} directly.';
      }
    }

    final matches = registry.searchDiscoverable(query);
    if (matches.isEmpty) {
      return 'No deferred tool matches "$query".';
    }
    return jsonEncode(matches);
  }
}
