import 'dart:io';

import 'package:flutter/services.dart';
import 'package:path_provider/path_provider.dart';

/// 上下文文档类型。
enum ContextDoc {
  soul('SOUL.md'),
  user('USER.md'),
  agent('AGENT.md'),
  memory('MEMORY.md'),
  knowledge(''); // 特殊类型，文件名通过参数传入

  final String fileName;
  const ContextDoc(this.fileName);
}

/// USER.md 首次见面流程状态。
enum DocState { notStarted, inProgress, completed }

/// Markdown 上下文文档服务。
///
/// 负责 SOUL.md / USER.md / AGENT.md / MEMORY.md 的读取、写入、缺省初始化。
/// - 不自动把 AGENT.md / MEMORY.md 注入系统提示，避免污染上下文。
/// - AGENT.md 写入需要 review 确认，防止覆盖人格设定。
class ContextDocService {
  ContextDocService();

  /// Placeholder used in the English USER.md template for fields not set yet.
  static const String _placeholder = '(not set yet)';

  final Map<ContextDoc, String> _cache = {};

  /// 记录每个文档最后一次被 read() 的时间戳，用于 write() 前置校验。
  /// 确保大模型在修改前必须先读过当前内容，避免盲目覆盖。
  final Map<ContextDoc, DateTime> _lastReadAt = {};

  /// 文档存储目录（应用文档目录下的 context 子目录）。
  Future<Directory> _dir() async {
    final base = await getApplicationDocumentsDirectory();
    final dir = Directory('${base.path}/context');
    if (!await dir.exists()) {
      await dir.create(recursive: true);
    }
    return dir;
  }

  Future<File> _file(ContextDoc doc) async {
    final dir = await _dir();
    return File('${dir.path}/${doc.fileName}');
  }

  /// 如果应用文档目录中不存在某文档，从 assets 复制默认模板；
  /// 若 assets 不可用，则写入代码内置的兜底内容。
  Future<void> ensureDefaults() async {
    for (final doc in ContextDoc.values) {
      if (doc == ContextDoc.knowledge) continue; // 知识库文件单独处理
      final file = await _file(doc);
      if (await file.exists()) continue;

      String content;
      try {
        content = await rootBundle.loadString('assets/context/${doc.fileName}');
      } catch (_) {
        content = _fallbackContent(doc);
      }
      await file.writeAsString(content);
      _cache[doc] = content;
      _lastReadAt[doc] = DateTime.now(); // 新建默认等同于已读
    }
  }

  /// 加载全部文档到内存缓存。
  Future<void> loadAll() async {
    for (final doc in ContextDoc.values) {
      if (doc == ContextDoc.knowledge) continue;
      await read(doc);
    }
  }

  /// 读取指定文档内容。优先读内存缓存，未缓存则从文件读取。
  Future<String> read(ContextDoc doc) async {
    // knowledge 不是单个文件，由 readKnowledge 按需读取
    if (doc == ContextDoc.knowledge) {
      return 'The knowledge base contains 8 files (00_ai_era_correction.md ~ 07_new_gaokao_subject_selection.md). '
          'Read them on demand with the context_doc_read tool, or see the assets/knowledge/ directory.';
    }
    final cached = _cache[doc];
    if (cached != null) return cached;

    final file = await _file(doc);
    if (!await file.exists()) {
      await ensureDefaults();
      return read(doc);
    }

    final content = await file.readAsString();
    _cache[doc] = content;
    _lastReadAt[doc] = DateTime.now();
    return content;
  }

  /// 获取已缓存的文档内容；未加载时返回空字符串。
  String cached(ContextDoc doc) => _cache[doc] ?? '';

  /// USER.md 是否已包含有效用户资料（首次见面已完成）。
  /// 基于 frontmatter `state: completed` 判定，不再依赖字符串哨兵。
  bool hasUserProfile() => _profileState() == DocState.completed;

  /// 当前是否为首次见面（profile 未完成）。
  bool get isFirstMeeting => _profileState() != DocState.completed;

  /// 标记首次见面进行中（发送首条消息时由 ChatController 调用）。
  Future<void> markProfileInProgress() async {
    if (_profileState() == DocState.notStarted) {
      await _writeProfileState(DocState.inProgress);
    }
  }

  /// 标记首次见面已完成（大模型引导完成后调用）。
  Future<void> markProfileComplete() async {
    await _writeProfileState(DocState.completed);
  }

  /// 读取当前 profile state。解析失败回到 notStarted。
  DocState _profileState() {
    final raw = (_cache[ContextDoc.user] ?? '').trim();
    final match = RegExp(r'^state:\s*(\w+)', multiLine: true).firstMatch(raw);
    if (match == null) return DocState.notStarted;
    switch (match.group(1)) {
      case 'completed':
        return DocState.completed;
      case 'in_progress':
      case 'inProgress':
        return DocState.inProgress;
      default:
        return DocState.notStarted;
    }
  }

  /// 写入 frontmatter state 字段（保留文档其余内容不变）。
  Future<void> _writeProfileState(DocState state) async {
    final userDoc = _cache[ContextDoc.user] ?? '';
    final trimmed = userDoc.trim();
    final hasFrontmatter = trimmed.startsWith('---');
    final nameStr = state == DocState.completed
        ? 'completed'
        : state == DocState.inProgress
            ? 'in_progress'
            : 'not_started';
    final newContent = hasFrontmatter
        ? trimmed.replaceFirst(
            RegExp(r'^state:\s*\w+', multiLine: true),
            'state: $nameStr',
          )
        : '---\nstate: $nameStr\n---\n\n$trimmed';
    final file = await _file(ContextDoc.user);
    await file.writeAsString(newContent);
    _cache[ContextDoc.user] = newContent;
  }

  /// [DEPRECATED] 保留兼容旧哨兵判定（仅用于测试迁移期）。
  static bool isProfileContentComplete(String? content) {
    if (content == null || content.trim().isEmpty) return false;
    // 新逻辑优先：有 frontmatter completed 即通过
    if (content.contains('state: completed')) return true;
    // 旧哨兵兜底（迁移期保留）
    if (content.contains('（待用户首次指定）') || content.contains(_placeholder)) {
      return false;
    }
    final fallback = _fallbackContent(ContextDoc.user);
    if (content.trim() == fallback.trim()) return false;
    final nameFilled = RegExp(
      r'(?:怎么称呼：|Call the user\s*:)\s*(?!（待用户首次指定）|\(not set yet\))\S',
    ).hasMatch(content);
    return nameFilled;
  }

  /// 读取指定知识库文件。返回完整 Markdown 内容。
  Future<String> readKnowledge(String filename) async {
    // 清理文件名防注入
    final safe = filename.replaceAll(RegExp(r'[^a-zA-Z0-9_\-\.]'), '');
    if (safe.isEmpty) throw ArgumentError('Invalid file name: $filename');

    try {
      return await rootBundle.loadString('assets/knowledge/$safe');
    } catch (_) {
      throw ArgumentError('Knowledge file not found: $safe. See the prompt for the available list.');
    }
  }

  /// 写入文档内容。
  ///
  /// [reviewed] 仅在写入 [ContextDoc.agent] 时有效。
  ///
  /// ⚠️ 硬约束：必须先通过 [read] 读取当前内容，才能调用本方法。
  /// 若未读过，抛出 [ContextDocNotReadException]，强制大模型执行 context_doc_read 后再写。
  Future<void> write(
    ContextDoc doc,
    String content, {
    bool reviewed = false,
  }) async {
    _requireRead(doc);
    if (doc == ContextDoc.agent && !reviewed) {
      throw ContextDocReviewRequiredException(
        'Confirmation required before changing AGENT.md: check that this write does not override the persona in SOUL.md. '
        'After checking, call again with reviewed=true.',
      );
    }

    final file = await _file(doc);
    await file.writeAsString(content);
    _cache[doc] = content;
  }

  /// 追加文档内容。
  ///
  /// 用于新增记忆/偏好/经验，避免模型为了保留旧内容而 read → update 整篇文档。
  Future<void> append(
    ContextDoc doc,
    String content, {
    bool reviewed = false,
  }) async {
    if (doc == ContextDoc.knowledge) {
      throw ArgumentError('The knowledge documents are read-only; append is not supported.');
    }
    if (doc == ContextDoc.soul) {
      throw ArgumentError('SOUL.md does not support append; let the user edit it or overwrite it with update.');
    }
    if (doc == ContextDoc.agent && !reviewed) {
      throw ContextDocReviewRequiredException(
        'Confirmation required before changing AGENT.md: check that this append does not override the persona in SOUL.md. '
        'After checking, call again with reviewed=true.',
      );
    }

    final current = await read(doc);
    final trimmed = content.trim();
    if (trimmed.isEmpty) return;

    final next = current.trimRight().isEmpty
        ? '$trimmed\n'
        : '${current.trimRight()}\n\n$trimmed\n';
    final file = await _file(doc);
    await file.writeAsString(next);
    _cache[doc] = next;
  }

  static String _fallbackContent(ContextDoc doc) {
    // Same content as assets/context/*.md, used when the asset bundle is unavailable.
    switch (doc) {
      case ContextDoc.soul:
        return '# SOUL.md\n'
            'The personal speaking and working style of your assistant\n'
            '\n'
            '---\n'
            '\n'
            '## Your persona\n'
            'Complete this during conversations so it becomes your own identity.\n'
            '\n'
            '- Name: MIMI\n'
            '- Role: the user\'s personal AI assistant and coordinator of the MIMI agent team\n'
            '- Style: concise and direct, results-oriented\n'
            '- Tone: friendly and professional, happy to help\n'
            '- Special requirements: reply in the user\'s language (Thai or English)\n'
            '\n'
            '---\n'
            '\n'
            'This is not just a configuration file. It is where you start to figure out who you are.\n';
      case ContextDoc.user:
        return '# USER.md\n'
            'Information, preferences and habits of the user\n'
            '\n'
            '---\n'
            '\n'
            '## About the user\n'
            'Get to know the person you are helping. Update this as you learn more.\n'
            '\n'
            '- Name:\n'
            '- Call the user: (not set yet)\n'
            '- Call me: (not set yet)\n'
            '- Tone & style: (not set yet)\n'
            '- Role:\n'
            '- Location:\n'
            '- Notes:\n'
            '\n'
            '## More about them\n'
            '\n'
            '(What do they care about? What projects are they working on? What annoys them? What makes them laugh? Build this up over time.)\n'
            '\n'
            '---\n'
            '\n'
            'The more you know, the better you can help. But remember: you are getting to know a person, not filling in a file.\n';
      case ContextDoc.agent:
        return '# AGENT.md\n'
            'Experience and techniques gathered while doing tasks\n'
            '\n'
            '---\n'
            '\n'
            '## Scenario guidelines (rules for specific task scenarios)\n'
            '\n'
            '### {Scenario name}\n'
            '\n'
            '- {Verified method / pattern}\n'
            '  Note: a behaviour guideline for a specific scenario.\n'
            '\n'
            '## General guidelines (rules across scenarios)\n'
            '\n'
            '### General tool tips\n'
            '\n'
            '- {Tool usage tip that applies across scenarios}\n'
            '  Note: general practices not limited to one scenario.\n';
      case ContextDoc.memory:
        return '# MEMORY\n'
            '\n'
            'Long-term memory across sessions.\n'
            '\n'
            '> Writing principle: only record facts the user explicitly stated. Do not infer or invent, and do not record analysis or suggestions the user has not confirmed.\n'
            '> Everything below is an empty template. The assistant fills it in gradually during conversations; do not pre-fill default values.\n'
            '\n'
            '## Long-term stable section\n'
            '\n'
            'Rarely changes, stays valid; keep these first.\n'
            '\n'
            '### Important conclusions and decisions\n'
            '\n'
            '- [{date}] {conclusion and reason}\n'
            '- Note: major decisions and final conclusions made by the user. Rarely changes unless the user overturns it.\n'
            '\n'
            '## Time-sensitive section\n'
            '\n'
            'Changes over time; update or remove regularly, delete these first when space runs out.\n'
            '\n'
            '### Ongoing projects\n'
            '\n'
            '- {project name} ({date})\n'
            '  - Goal: {value}\n'
            '  - Progress: {value}\n'
            '  - To do: {value}\n'
            '- Note: current status of active projects. Archive or delete when a project is finished or inactive for a long time.\n';
      case ContextDoc.knowledge:
        return ''; // knowledge files have no fallback
    }
  }

  void _requireRead(ContextDoc doc) {
    if (!_lastReadAt.containsKey(doc)) {
      throw ContextDocNotReadException(doc);
    }
  }
}

/// write() 未前置 read() 时抛出的硬约束异常。
/// 大模型收到此异常后应自动补调 context_doc_read，再重试写入。
class ContextDocNotReadException implements Exception {
  final ContextDoc doc;
  ContextDocNotReadException(this.doc);

  @override
  String toString() =>
      'Hard rule: call context_doc_read to read the current content before changing ${doc.fileName}. '
      'Read first, then write, so existing data is not overwritten blindly.';
}

/// AGENT.md 写入前的审核拦截异常。
class ContextDocReviewRequiredException implements Exception {
  final String message;
  ContextDocReviewRequiredException(this.message);

  @override
  String toString() => message;
}
