import '../core/service_locator.dart';
import '../services/context_doc_service.dart';
import 'base_tool.dart';
import 'context_doc_read_tool.g.dart';
import 'context_doc_update_tool.g.dart';

/// 读取或更新 Markdown 上下文文档。
///
/// 原 `context_doc`（带 action 参数）已拆分为 2 个独立工具，各自独占调用配额：
/// - [ContextDocReadTool]   读取 SOUL/USER/AGENT/MEMORY/knowledge 文档
/// - [ContextDocUpdateTool] 覆盖写入上述文档
///
/// 文档类型：soul=人格与说话风格；user=用户信息/喜好/习惯；
/// agent=任务中积累的经验与技巧（写入前需 review 确认，避免覆盖 SOUL 人格）；
/// memory=跨场景长期记忆；knowledge=知识库（需 filename）。
abstract class _ContextDocBase extends AgentTool {
  ContextDoc _parseDoc(String value) {
    return ContextDoc.values.firstWhere(
      (e) => e.name == value,
      orElse: () => throw ArgumentError('Unknown document type: $value'),
    );
  }

  @override
  bool get readOnly => false;

  Future<String> read(Map<String, dynamic> args) async {
    final docRaw = (args['doc'] as String?)?.trim();
    if (docRaw == null || docRaw.isEmpty) {
      return 'Error: the doc parameter is required.';
    }
    final doc = _parseDoc(docRaw);
    final service = getIt<ContextDocService>();

    if (doc == ContextDoc.knowledge) {
      final filename = (args['filename'] as String?)?.trim();
      if (filename == null || filename.isEmpty) {
        return 'Error: reading a knowledge document needs the "filename" parameter. '
            'Available file: 00_tcas_overview.md';
      }
      try {
        final content = await service.readKnowledge(filename);
        if (content.trim().isEmpty) return '$filename is currently empty.';
        return '【$filename】\n$content';
      } on ArgumentError catch (e) {
        return e.message.toString();
      }
    }
    final content = await service.read(doc);
    if (content.trim().isEmpty) {
      return '${doc.fileName} is currently empty.';
    }
    return '【${doc.fileName}】\n$content';
  }

  Future<String> update(Map<String, dynamic> args) async {
    final docRaw = (args['doc'] as String?)?.trim();
    if (docRaw == null || docRaw.isEmpty) {
      return 'Error: the doc parameter is required.';
    }
    final doc = _parseDoc(docRaw);
    final content = args['content'] as String?;
    if (content == null) {
      return 'Error: the update action requires the content parameter.';
    }
    final reviewed = (args['reviewed'] as bool?) ?? false;

    final service = getIt<ContextDocService>();
    try {
      await service.write(doc, content, reviewed: reviewed);
    } on ContextDocReviewRequiredException catch (e) {
      return '$e';
    }

    final label = switch (doc) {
      ContextDoc.soul => 'persona',
      ContextDoc.user => 'user profile',
      ContextDoc.agent => 'task experience',
      ContextDoc.memory => 'long-term memory',
      ContextDoc.knowledge => 'knowledge base',
    };
    return 'The $label document (${doc.fileName}) was updated.';
  }
}

/// 标记 USER.md 首次见面流程已完成。
/// 调用后 `state: completed`，不再触发首次见面引导。
class ContextDocCompleteTool extends AgentTool {
  @override
  String get name => 'context_doc_complete';
  @override
  String get description => 'Mark the USER.md first-meeting onboarding as completed. '
      'After the call, state becomes completed and the onboarding no longer appears. '
      'Call it only at the end of the first-meeting conversation (after the user has told you how to address them, your style, and your name).';
  @override
  bool get readOnly => false;

  @override
  Map<String, dynamic> get parameters => {
    'type': 'object',
    'properties': {
      'doc': {
        'type': 'string',
        'enum': ['user'],
        'description': 'Always pass "user" to mark USER.md as completed',
      },
    },
    'required': ['doc'],
  };

  @override
  Future<String> execute(Map<String, dynamic> args) async {
    final docRaw = (args['doc'] as String?)?.trim() ?? 'user';
    if (docRaw != 'user') return 'Error: context_doc_complete only supports doc="user"';
    try {
      await getIt<ContextDocService>().markProfileComplete();
      return 'First meeting completed! USER.md is marked completed and later conversations will not trigger the first-meeting onboarding.';
    } on Exception catch (e) {
      return 'Failed to mark as completed: $e';
    }
  }
}

/// 读取上下文文档（SOUL/USER/AGENT/MEMORY/knowledge）。
class ContextDocReadTool extends _ContextDocBase {
  @override
  String get name => 'context_doc_read';
  @override
  String get description => contextDocReadToolDescription;
  @override
  Map<String, dynamic> get parameters => {
    'type': 'object',
    'properties': {
      'doc': {
        'type': 'string',
        'enum': ['soul', 'user', 'agent', 'memory', 'knowledge'],
        'description': 'Document type: soul / user / agent / memory / knowledge',
      },
      'filename': {
        'type': 'string',
        'description': 'Only for the knowledge type: knowledge file name, e.g. 00_tcas_overview.md',
      },
    },
    'required': ['doc'],
  };

  @override
  Future<String> execute(Map<String, dynamic> args) async {
    try {
      return await read(args);
    } catch (e) {
      return 'Error: $e';
    }
  }
}

/// 覆盖写入上下文文档。
class ContextDocUpdateTool extends _ContextDocBase {
  @override
  String get name => 'context_doc_update';
  @override
  String get description => contextDocUpdateToolDescription;
  @override
  Map<String, dynamic> get parameters => {
    'type': 'object',
    'properties': {
      'doc': {
        'type': 'string',
        'enum': ['soul', 'user', 'agent', 'memory', 'knowledge'],
        'description': 'Document type: soul / user / agent / memory / knowledge',
      },
      'filename': {
        'type': 'string',
        'description': 'Only for the knowledge type: knowledge file name, e.g. 00_tcas_overview.md',
      },
      'content': {
        'type': 'string',
        'description': 'Markdown content to write',
      },
      'reviewed': {'type': 'boolean', 'description': 'Only valid for the agent document'},
    },
    'required': ['doc', 'content'],
  };

  @override
  Future<String> execute(Map<String, dynamic> args) async {
    try {
      return await update(args);
    } catch (e) {
      return 'Error: $e';
    }
  }
}
