import 'dart:io';
import '../core/prompt_builder.dart';
import '../models/chat_message.dart';
import '../tools/tools.dart';
import '../tools/plugin_registry.dart';
import '../l10n/locale_controller.dart';

/// 注册所有工具到 ToolRegistry（内置 + Skill + MCP）。
///
/// 委托给 [PluginRegistry.registerCapabilities]，含 MCP 工具增量同步。
/// 应在每次发消息前调用，确保用户新连接的 MCP 服务器能被及时注册。
void registerAllTools(ToolRegistry registry) {
  PluginRegistry.instance.registerCapabilities(registry);
}

/// 工具名称 → 中文标签，支持通过 arguments 显示具体操作。
/// [detailed] 为 true 时显示更具体的信息（如文档名），用于时间线。
String toolLabel(String name, {Map<String, dynamic>? arguments, bool detailed = false}) {
  switch (name) {
    case 'context_doc_read':
      return '${currentL10n().toolLabelCtxRead}${detailed && arguments?['doc'] != null ? ' ${_docLabel(arguments?['doc'] as String?)}' : ''}';
    case 'context_doc_update':
      return '${currentL10n().toolLabelCtxWrite}${detailed && arguments?['doc'] != null ? ' ${_docLabel(arguments?['doc'] as String?)}' : ''}';
    case 'weather':
      return currentL10n().toolLabel62;
    case 'location':
      return currentL10n().toolLabel00;
    case 'searxng_search':
      return currentL10n().toolLabel01;
    case 'tavily_search':
      return currentL10n().toolLabel02;
    case 'deep_search':
      return currentL10n().toolLabel03;
    case 'web_fetch':
      return currentL10n().toolLabel04;
    case 'reminder':
      return currentL10n().toolLabel05;
    case 'generate_image':
      return currentL10n().toolLabel06;
    case 'generate_video':
      return currentL10n().toolLabel07;
    case 'save_note':
      return currentL10n().toolLabel08;
    case 'notes_list':  return currentL10n().toolLabel09;
    case 'notes_read':  return currentL10n().toolLabel10;
    case 'notes_update':  return currentL10n().toolLabel11;
    case 'notes_delete':  return currentL10n().toolLabel12;
    case 'create_rich_note':
      return currentL10n().toolLabel13;
    case 'calendar_query':  return currentL10n().toolLabel14;
    case 'calendar_add':    return currentL10n().toolLabel15;
    case 'calendar_delete': return currentL10n().toolLabel16;
    case 'ai_daily':
      return currentL10n().toolLabel17;
    case 'fs_ls':    return currentL10n().toolLabel18;
    case 'fs_read':  return currentL10n().toolLabel19;
    case 'fs_write': return currentL10n().toolLabel20;
    case 'fs_mkdir': return currentL10n().toolLabel21;
    case 'fs_rm':    return currentL10n().toolLabel22;
    case 'fs_walk':  return currentL10n().toolLabel23;
    case 'skill_list':          return currentL10n().toolLabel24;
    case 'skill_read':          return currentL10n().toolLabel25;
    case 'skill_read_cookbook': return currentL10n().toolLabel26;
    case 'skill_create':        return currentL10n().toolLabel27;
    case 'skill_match':         return currentL10n().toolLabel28;
    case 'plan_create':  return currentL10n().toolLabel29;
    case 'plan_update':  return currentL10n().toolLabel30;
    case 'plan_advance': return currentL10n().toolLabel31;
    case 'plan_status':  return currentL10n().toolLabel32;
    case 'plan_verify':  return currentL10n().toolLabel33;
    case 'plan_clear':   return currentL10n().toolLabel34;
    case 'tool_search':
      return currentL10n().toolLabel35;
    case 'defer_execute_tool':
      return currentL10n().toolLabel36;
    case 'get_current_time':
      return currentL10n().toolLabel37;
    case 'ask_user':
      return currentL10n().toolLabel38;
    case 'delegate_task':
      final agent = arguments?['agent'] as String?;
      return (agent != null && agent.isNotEmpty)
          ? currentL10n().toolLabelDelegateTo(agent)
          : currentL10n().toolLabelDelegate;
    // 浏览器工具 (23 个)
    case 'browser_goto': return currentL10n().toolLabel39;
    case 'browser_snapshot': return currentL10n().toolLabel40;
    case 'browser_click': return currentL10n().toolLabel41;
    case 'browser_type': return currentL10n().toolLabel42;
    case 'browser_fill_form': return currentL10n().toolLabel43;
    case 'browser_evaluate': return currentL10n().toolLabel44;
    case 'browser_back': return currentL10n().toolLabel45;
    case 'browser_close': return currentL10n().toolLabel46;
    case 'browser_screenshot': return currentL10n().toolLabel47;
    case 'browser_get_text': return currentL10n().toolLabel48;
    case 'browser_get_readable': return currentL10n().toolLabel49;
    case 'browser_get_page_info': return currentL10n().toolLabel50;
    case 'browser_find_elements': return currentL10n().toolLabel51;
    case 'browser_scroll': return currentL10n().toolLabel52;
    case 'browser_wait': return currentL10n().toolLabel53;
    case 'browser_search': return currentL10n().toolLabel54;
    case 'browser_set_user_agent': return currentL10n().toolLabel55;
    case 'browser_set_viewport': return currentL10n().toolLabel56;
    case 'browser_get_cookies': return currentL10n().toolLabel57;
    case 'browser_set_cookies': return currentL10n().toolLabel58;
    case 'browser_hover': return currentL10n().toolLabel59;
    case 'browser_get_backbone': return currentL10n().toolLabel60;
    case 'browser_scroll_and_collect': return currentL10n().toolLabel61;
    default:
      return name;
  }
}

String _docLabel(String? doc) => switch (doc) {
  'soul' => 'SOUL',
  'user' => 'USER',
  'agent' => 'AGENT',
  'memory' => 'MEMORY',
  'knowledge' => currentL10n().docLabelKnowledge,
  _ => doc ?? '',
};

/// 根据文件扩展名推断 MIME 类型
String _guessMimeType(String path) {
  final ext = path.split('.').last.toLowerCase();
  return switch (ext) {
    'png' => 'image/png',
    'jpg' || 'jpeg' => 'image/jpeg',
    'gif' => 'image/gif',
    'webp' => 'image/webp',
    'bmp' => 'image/bmp',
    'svg' => 'image/svg+xml',
    'pdf' => 'application/pdf',
    'json' => 'application/json',
    'csv' => 'text/csv',
    'xml' => 'application/xml',
    'yaml' || 'yml' => 'text/yaml',
    'txt' || 'md' || 'log' || 'ini' || 'cfg' || 'conf' => 'text/plain',
    'py' ||
    'js' ||
    'ts' ||
    'dart' ||
    'java' ||
    'c' ||
    'cpp' ||
    'h' ||
    'cs' ||
    'go' ||
    'rs' ||
    'rb' ||
    'php' ||
    'swift' ||
    'kt' ||
    'scala' ||
    'r' ||
    'm' ||
    'mm' ||
    'swift' => 'text/x-source',
    'html' || 'htm' => 'text/html',
    'css' => 'text/css',
    'sql' => 'application/sql',
    'sh' || 'bat' || 'cmd' || 'ps1' => 'text/x-shell',
    _ => 'application/octet-stream',
  };
}

/// 判断是否为文本类文件（可以直接读取内容发给 AI）
bool _isTextFile(String path) {
  final mime = _guessMimeType(path);
  return mime.startsWith('text/') ||
      mime == 'application/json' ||
      mime == 'application/xml' ||
      mime == 'application/sql' ||
      mime == 'application/javascript';
}

/// 构建 AI 消息历史（含系统提示词）
List<Map<String, dynamic>> buildMessageHistory({
  required String systemPrompt,
  required List<ChatMessage> messages,
  String? attachmentBase64,
  String? attachmentName,
  String? attachmentPath,
  String? pendingType,
  String? text,
  int? pendingFileSize,
    DateTime? now, // 当前时间注入到历史末尾（不进 system，保证 system 前缀稳定可缓存）
  }) {
  final history = <Map<String, dynamic>>[
    {'role': 'system', 'content': systemPrompt},
  ];

  for (var i = 0; i < messages.length; i++) {
    final m = messages[i];
    if (m.isStreaming) continue;

    // 如果 assistant 消息有工具交互记录，重建完整的工具调用链
    if (!m.isUser &&
        m.toolInteractions != null &&
        m.toolInteractions!.isNotEmpty) {
      for (final interaction in m.toolInteractions!) {
        final toolCalls = interaction['toolCalls'] as List?;
        final toolResults = interaction['toolResults'] as List?;
        // assistant 消息（带 tool_calls）
        history.add({
          'role': 'assistant',
          'content': '',
          if (toolCalls != null) 'tool_calls': toolCalls,
        });
        // tool 结果消息
        if (toolResults != null) {
          for (final tr in toolResults) {
            history.add({
              'role': 'tool',
              'tool_call_id': tr['id'],
              'content': tr['content'] ?? '',
            });
          }
        }
      }
      // 最终文本回复
      if (m.text.isNotEmpty) {
        history.add({'role': 'assistant', 'content': m.text});
      }
      continue;
    }

    final msg = <String, dynamic>{
      'role': m.isUser ? 'user' : 'assistant',
      'content': m.text,
    };
    if (i == messages.length - 2 && attachmentBase64 != null) {
      final userText = (text?.isEmpty ?? true) ? '' : text!;
      if (pendingType == 'image') {
        final mimeType = attachmentName != null
            ? _guessMimeType(attachmentName)
            : 'image/png';
        msg['content'] = [
          {
            'type': 'text',
            'text': userText.isEmpty ? 'Please generate an image or video based on this picture.' : userText,
          },
          {
            'type': 'image_url',
            'image_url': {'url': 'data:$mimeType;base64,$attachmentBase64'},
          },
        ];
      } else if (attachmentName != null &&
          _isTextFile(attachmentName) &&
          attachmentPath != null) {
        try {
          final fileContent = File(attachmentPath).readAsStringSync();
          final truncated = fileContent.length > 8000
              ? '${fileContent.substring(0, 8000)}\n\n...(content too long, truncated)'
              : fileContent;
          msg['content'] = [
            {
              'type': 'text',
              'text':
                  '${userText.isEmpty ? 'Please analyze this document.' : userText}\n\nFile name: $attachmentName\nFile size: $pendingFileSize bytes\n\n--- Document content ---\n$truncated',
            },
          ];
        } catch (_) {
          final mimeType = _guessMimeType(attachmentName);
          msg['content'] = [
            {
              'type': 'text',
              'text':
                  '${userText.isEmpty ? 'Please analyze this document.' : userText}\n\nFile name: $attachmentName\nFile size: $pendingFileSize bytes',
            },
            {
              'type': 'image_url',
              'image_url': {'url': 'data:$mimeType;base64,$attachmentBase64'},
            },
          ];
        }
      } else {
        final mimeType = attachmentName != null
            ? _guessMimeType(attachmentName)
            : 'application/octet-stream';
        msg['content'] = [
          {
            'type': 'text',
            'text':
                '${userText.isEmpty ? 'Please analyze this document.' : userText}\n\nFile name: $attachmentName\nFile size: $pendingFileSize bytes',
          },
          {
            'type': 'image_url',
            'image_url': {'url': 'data:$mimeType;base64,$attachmentBase64'},
          },
        ];
      }
    }
    history.add(msg);
  }

  history.removeWhere((m) {
    final role = m['role'];
    // 保留 tool_calls 和 tool 消息，即使 content 为空
    if (role == 'tool' || m.containsKey('tool_calls')) return false;
    return (m['content'] ?? '').isEmpty ||
        (m['content'] is List && (m['content'] as List).isEmpty);
  });

  // 当前时间不进 system，改为追加到历史末尾的一条 user 消息。
  // 这样 system 主体（role/persona/rules/skill catalog）保持恒定，
  // 两厂商的 prompt cache 才能稳定命中（前缀逐 token 一致）。
  if (now != null) {
    history.add({
      'role': 'system',
      'content': 'Current time: ${PromptBuilder.currentTimeContext(now)}',
    });
  }

  return history;
}

/// 标记所有 running 步骤为 done
void finishRunningSteps(List<TimelineStep> steps) {
  for (var i = 0; i < steps.length; i++) {
    if (steps[i].status == TimelineStepStatus.running) {
      steps[i].status = TimelineStepStatus.done;
    }
  }
}
