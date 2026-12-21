import 'dart:async';
import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'base_tool.dart';
import 'task_plan_state_machine.dart';
import '../core/service_locator.dart';
import '../services/log_service.dart';
import 'plan_create_tool.g.dart';
import 'plan_update_tool.g.dart';
import 'plan_advance_tool.g.dart';
import 'plan_status_tool.g.dart';
import 'plan_clear_tool.g.dart';
import 'plan_verify_tool.g.dart';
import '../services/virtual_fs.dart';

/// 任务计划工具的共享状态与串行锁。
///
/// 原 `task_plan`（带 action 参数）已拆分为 6 个独立工具
/// （[PlanCreateTool] / [PlanUpdateTool] / [PlanAdvanceTool] / [PlanStatusTool] /
/// [PlanClearTool] / [PlanVerifyTool]），它们共享同一个 [TaskPlanStore] 实例，
/// 因此计划状态在会话内保持一致，且各自独占调用配额。
///
/// 串行锁保证所有计划操作（create/update/advance/...）排队执行，避免竞态。
class TaskPlanStore {
  TaskPlan? _currentPlan;
  TaskPlan? get currentPlan => _currentPlan;

  String? lastStatusText;

  /// 串行锁：所有计划操作必须串行执行，保护 _currentPlan / lastStatusText / plan.json
  Future<void> _queue = Future.value();

  /// 入队一个计划操作，保证串行执行（防止并发竞态）。
  Future<String> enqueue(Future<String> Function() task) {
    final prev = _queue;
    final completer = Completer<String>();
    _queue = prev.then((_) async {
      // Prevent unhandled exceptions from deadlocking the queue
      try {
        final result = await task();
        if (!completer.isCompleted) completer.complete(result);
      } catch (e) {
        if (!completer.isCompleted) completer.complete('Execution failed: $e');
      }
    });
    return completer.future;
  }

  Future<String> create(Map<String, dynamic> args) async {
    if (_currentPlan == null) await _loadPlan();
    final result = await _create(args);
    lastStatusText = result;
    return result;
  }

  Future<String> update(Map<String, dynamic> args) async {
    if (_currentPlan == null) await _loadPlan();
    final result = await _update(args);
    lastStatusText = result;
    return result;
  }

  Future<String> advance() async {
    if (_currentPlan == null) await _loadPlan();
    final result = await _advance();
    lastStatusText = result;
    return result;
  }

  Future<String> status() async {
    if (_currentPlan == null) await _loadPlan();
    final result = _status();
    lastStatusText = result;
    return result;
  }

  Future<String> clear() async {
    if (_currentPlan == null) await _loadPlan();
    final result = await _clear();
    lastStatusText = result;
    return result;
  }

  Future<String> verify() async {
    if (_currentPlan == null) await _loadPlan();
    final result = await _verify();
    lastStatusText = result;
    return result;
  }

  Future<String> _create(Map<String, dynamic> args) async {
    final title = (args['title'] as String?)?.trim();
    if (title == null || title.isEmpty) return 'Error: creating a plan requires a title';

    final rawTasks = (args['tasks'] as List?) ?? [];
    if (rawTasks.isEmpty) return 'Error: creating a plan requires a tasks list';

    final tasks = <TaskNode>[];
    for (final raw in rawTasks) {
      if (raw is! Map) continue;
      final id = raw['id'] as String? ?? '';
      final taskTitle = raw['title'] as String? ?? '';
      final parent = raw['parent'] as String?;
      final deps = (raw['dependsOn'] as List?)?.cast<String>() ?? const <String>[];
      if (id.isEmpty || taskTitle.isEmpty) continue;
      if (tasks.any((t) => t.id == id)) {
        return 'Error: task ID $id is duplicated, use unique IDs';
      }
      tasks.add(TaskNode(id: id, title: taskTitle, parentId: parent, dependsOn: deps));
    }

    if (tasks.isEmpty) return 'Error: there are no valid task items';

    _currentPlan = TaskPlan(title: title, tasks: tasks, verified: false);

    // 通过状态机校验创建合法性
    final sm = TaskPlanStateMachine(_currentPlan!);
    final validationErr = sm.validateCreate();
    if (validationErr != null) {
      _currentPlan = null;
      return '❌ Failed to create plan: $validationErr';
    }

    // 自动将第一个可执行叶子任务设为 in_progress
    final first = sm.firstExecutableLeaf();
    if (first != null) {
      first.status = TaskStatus.inProgress;
    } else {
      // 无可执行叶子 → 返回阻塞原因
      _currentPlan = null;
      return '❌ Failed to create plan: no task can be executed. Check that the dependencies are correct.';
    }

    await _savePlan();
    return _formatProgressWithRemaining('Plan created');
  }

  Future<String> _update(Map<String, dynamic> args) async {
    if (_currentPlan == null) return 'There is no active plan. Create one with plan_create first';

    final taskId = args['task_id'] as String?;
    if (taskId == null || taskId.isEmpty) return 'Error: update requires task_id';

    final newStatusStr = args['status'] as String?;
    if (newStatusStr == null) return 'Error: update requires status';

    final newStatus = _parseStatus(newStatusStr);
    if (newStatus == null) {
      return 'Error: status must be one of pending / in_progress / done / failed / blocked';
    }

    final note = args['note'] as String?;
    final blockedReason = args['blockedReason'] as String?;

    final sm = TaskPlanStateMachine(_currentPlan!);
    final result = sm.transition(
      taskId,
      newStatus,
      note: note,
      blockedReason: blockedReason,
    );

    if (!result.ok) {
      final warn = result.warning != null ? '\n⚠️ ${result.warning}' : '';
      return '❌ ${result.error}$warn';
    }

    _currentPlan!.verified = false;
    await _savePlan();

    final warn = result.warning != null ? '\n⚠️ ${result.warning}' : '';
    final msg = StringBuffer()
      ..write('Task $taskId updated to $newStatusStr$warn');
    return _formatProgressWithRemaining(msg.toString());
  }

  TaskStatus? _parseStatus(String s) => switch (s) {
    'pending' => TaskStatus.pending,
    'in_progress' => TaskStatus.inProgress,
    'done' => TaskStatus.done,
    'failed' => TaskStatus.failed,
    'blocked' => TaskStatus.blocked,
    _ => null,
  };

  Future<String> _advance() async {
    if (_currentPlan == null) {
      return 'Error: there is no active plan. Create one with plan_create first';
    }

    final sm = TaskPlanStateMachine(_currentPlan!);
    final result = sm.advance();

    _currentPlan!.verified = false;
    await _savePlan();

    if (!result.ok) {
      return result.message;
    }

    return _formatProgressWithRemaining(result.message);
  }

  String _status() {
    if (_currentPlan == null) return 'There is no active plan';
    return _formatProgressWithRemaining('Current progress');
  }

  Future<String> _clear() async {
    if (_currentPlan == null) return 'There is no active plan';

    if (!_currentPlan!.verified) {
      return 'Error: the plan has not passed plan_verify and cannot be cleared.\n'
          'Call plan_verify first, give the final answer, then clear.';
    }

    _currentPlan = null;
    await _savePlan();
    return 'Plan cleared.';
  }

  Future<String> _verify() async {
    if (_currentPlan == null) return 'Error: there is no active plan';

    final sm = TaskPlanStateMachine(_currentPlan!);
    final result = sm.verify();

    await _savePlan(); // 持久化 verified 状态
    return result.message;
  }

  String _formatProgressWithRemaining(String prefix) {
    if (_currentPlan == null) return 'There is no active plan';
    final plan = _currentPlan!;
    final allTasks = plan.tasks;
    final done = allTasks.where((t) => t.status == TaskStatus.done).length;
    final total = allTasks.length;

    final buf = StringBuffer()
      ..writeln('$prefix ($done/$total done)')
      ..writeln();

    // 剩余步骤信息
    final remaining = allTasks
        .where(
          (t) => t.status != TaskStatus.done && t.status != TaskStatus.failed,
        )
        .toList();

    if (remaining.isEmpty) {
      if (_currentPlan!.verified) {
        buf.writeln('✅ All steps are done and verified. You can now give the final answer.');
      } else {
        buf.writeln('⚠️ All steps are done. Call plan_verify and pass it before giving the final answer.');
      }
      return buf.toString();
    }

    buf.writeln('📋 Remaining steps (${remaining.length}):');
    for (final task in remaining) {
      final icon = task.status == TaskStatus.inProgress ? '🔄' : '⬜';
      buf.writeln('  $icon ${task.id} ${task.title}');
    }

    final nextInProgress = remaining
        .where((t) => t.status == TaskStatus.inProgress)
        .firstOrNull;
    if (nextInProgress != null) {
      buf.writeln('\n→ Next: ${nextInProgress.id} ${nextInProgress.title}');
    } else {
      buf.writeln('\n→ Next: call plan_advance to continue');
    }

    final failed = allTasks.where((t) => t.status == TaskStatus.failed).length;
    if (failed > 0) {
      buf.writeln('⚠️ $failed task(s) failed');
    }

    return buf.toString();
  }

  Future<void> _savePlan() async {
    if (_currentPlan == null) return;
    try {
      final fs = getIt<VirtualFileSystem>();
      final json = jsonEncode(_currentPlan!.toJson());
      await fs.mkdir('/scratch');
      await fs.write('/scratch/plan.json', json);
    } catch (e) {
      log.e('TaskPlanStore', 'Failed to save task plan: $e');
    }
  }

  Future<void> _loadPlan() async {
    try {
      final fs = getIt<VirtualFileSystem>();
      if (await fs.exists('/scratch/plan.json')) {
        final raw = await fs.read('/scratch/plan.json');
        final data = jsonDecode(raw) as Map<String, dynamic>;
        _currentPlan = TaskPlan.fromJson(data);
        // Auto-save to upgrade old-format plans to the current schema version
        if ((data['schemaVersion'] as int? ?? 0) < taskPlanSchemaVersion) {
          await _savePlan();
        }
      }
    } catch (e) {
      // Log the error for debugging but don't crash — plan is non-critical
      debugPrint('[TaskPlan] Failed to load plan: $e');
    }
  }
}

/// 计划类工具共享的接口：用于从 [ToolRegistry] 取回共享的 [TaskPlanStore]。
abstract class PlanStoreHolder {
  TaskPlanStore get store;
}

/// 创建任务计划（含子任务树）。
class PlanCreateTool extends AgentTool implements PlanStoreHolder {
  final TaskPlanStore _store;
  PlanCreateTool(this._store);
  @override
  TaskPlanStore get store => _store;

  @override
  String get name => 'plan_create';
  @override
  bool get readOnly => false;
  @override
  String get description => planCreateToolDescription;
  @override
  Map<String, dynamic> get parameters => {
    'type': 'object',
    'properties': {
      'title': {'type': 'string', 'description': 'Plan title'},
      'tasks': {
        'type': 'array',
        'items': {
          'type': 'object',
          'properties': {
            'id': {'type': 'string', 'description': 'Task ID, e.g. T1, T2, T1.1'},
            'title': {'type': 'string', 'description': 'Task description'},
            'parent': {'type': 'string', 'description': 'Parent task ID (optional, for subtasks)'},
            'dependsOn': {
              'type': 'array',
              'items': {'type': 'string'},
              'description': 'IDs of tasks this one depends on (optional)',
            },
          },
          'required': ['id', 'title'],
        },
        'description': 'Task list. Use the parent field to build a subtask tree and dependsOn to set dependencies',
      },
    },
    'required': ['title', 'tasks'],
  };

  @override
  Future<String> execute(Map<String, dynamic> args) =>
      _store.enqueue(() => _store.create(args));
}

/// 更新任务状态（pending/in_progress/done/failed/blocked）。
class PlanUpdateTool extends AgentTool implements PlanStoreHolder {
  final TaskPlanStore _store;
  PlanUpdateTool(this._store);
  @override
  TaskPlanStore get store => _store;

  @override
  String get name => 'plan_update';
  @override
  bool get readOnly => false;
  @override
  String get description => planUpdateToolDescription;
  @override
  Map<String, dynamic> get parameters => {
    'type': 'object',
    'properties': {
      'task_id': {'type': 'string', 'description': 'Task ID, e.g. T1, T1.1'},
      'status': {
        'type': 'string',
        'enum': ['pending', 'in_progress', 'done', 'failed', 'blocked'],
        'description': 'New status',
      },
      'note': {'type': 'string', 'description': 'Status update note (optional)'},
      'blockedReason': {
        'type': 'string',
        'description': 'Reason for blocking (recommended only for blocked or failed status)',
      },
    },
    'required': ['task_id', 'status'],
  };

  @override
  Future<String> execute(Map<String, dynamic> args) =>
      _store.enqueue(() => _store.update(args));
}

/// 自动完成当前进行中任务并推进到下一步。
class PlanAdvanceTool extends AgentTool implements PlanStoreHolder {
  final TaskPlanStore _store;
  PlanAdvanceTool(this._store);
  @override
  TaskPlanStore get store => _store;

  @override
  String get name => 'plan_advance';
  @override
  bool get readOnly => false;
  @override
  String get description => planAdvanceToolDescription;
  @override
  Map<String, dynamic> get parameters => {
    'type': 'object',
    'properties': <String, dynamic>{},
    'required': <String>[],
  };

  @override
  Future<String> execute(Map<String, dynamic> args) =>
      _store.enqueue(() => _store.advance());
}

/// 查看当前进度摘要。
class PlanStatusTool extends AgentTool implements PlanStoreHolder {
  final TaskPlanStore _store;
  PlanStatusTool(this._store);
  @override
  TaskPlanStore get store => _store;

  @override
  String get name => 'plan_status';
  @override
  bool get readOnly => true;
  @override
  String get description => planStatusToolDescription;
  @override
  Map<String, dynamic> get parameters => {
    'type': 'object',
    'properties': <String, dynamic>{},
    'required': <String>[],
  };

  @override
  Future<String> execute(Map<String, dynamic> args) =>
      _store.enqueue(() => _store.status());
}

/// 清除计划（需先通过 verify 校验）。
class PlanClearTool extends AgentTool implements PlanStoreHolder {
  final TaskPlanStore _store;
  PlanClearTool(this._store);
  @override
  TaskPlanStore get store => _store;

  @override
  String get name => 'plan_clear';
  @override
  bool get readOnly => false;
  @override
  String get description => planClearToolDescription;
  @override
  Map<String, dynamic> get parameters => {
    'type': 'object',
    'properties': <String, dynamic>{},
    'required': <String>[],
  };

  @override
  Future<String> execute(Map<String, dynamic> args) =>
      _store.enqueue(() => _store.clear());
}

/// 校验所有任务是否已完成/失败。
class PlanVerifyTool extends AgentTool implements PlanStoreHolder {
  final TaskPlanStore _store;
  PlanVerifyTool(this._store);
  @override
  TaskPlanStore get store => _store;

  @override
  String get name => 'plan_verify';
  @override
  bool get readOnly => false;
  @override
  String get description => planVerifyToolDescription;
  @override
  Map<String, dynamic> get parameters => {
    'type': 'object',
    'properties': <String, dynamic>{},
    'required': <String>[],
  };

  @override
  Future<String> execute(Map<String, dynamic> args) =>
      _store.enqueue(() => _store.verify());
}

enum TaskStatus { pending, inProgress, done, failed, blocked }

class TaskNode {
  final String id;
  final String title;
  final String? parentId;
  final List<String> dependsOn;
  TaskStatus status;
  String? note;
  String? blockedReason;

  TaskNode({
    required this.id,
    required this.title,
    this.parentId,
    this.dependsOn = const [],
    this.status = TaskStatus.pending,
    this.note,
    this.blockedReason,
  });

  /// Whether this is a leaf task (no child depends on it as a parent).
  bool isLeaf(List<TaskNode> allTasks) =>
      allTasks.every((t) => t.parentId != id);

  Map<String, dynamic> toJson() => {
    'id': id,
    'title': title,
    if (parentId != null) 'parentId': parentId,
    if (dependsOn.isNotEmpty) 'dependsOn': dependsOn,
    'status': status.name,
    if (note != null) 'note': note,
    if (blockedReason != null) 'blockedReason': blockedReason,
  };

  factory TaskNode.fromJson(Map<String, dynamic> json) {
    final deps = json['dependsOn'];
    return TaskNode(
      id: json['id'] as String,
      title: json['title'] as String,
      parentId: json['parentId'] as String?,
      dependsOn: deps is List ? deps.cast<String>() : const [],
      status: TaskStatus.values.byName(json['status'] as String? ?? 'pending'),
      note: json['note'] as String?,
      blockedReason: json['blockedReason'] as String?,
    );
  }
}

/// Current schema version of the TaskPlan JSON format.
/// Bump this when making breaking changes to the plan JSON structure.
/// - v1 (0.8.0): Initial versioned format with dependsOn / blockedReason.
/// - v0 (pre-0.8.0): No schemaVersion field; no dependsOn / blockedReason.
const int taskPlanSchemaVersion = 1;

class TaskPlan {
  final String title;
  final List<TaskNode> tasks;
  bool verified;

  TaskPlan({required this.title, required this.tasks, this.verified = false});

  TaskNode? findTask(String id) {
    try {
      return tasks.firstWhere((t) => t.id == id);
    } catch (_) {
      return null;
    }
  }

  Map<String, dynamic> toJson() => {
    'schemaVersion': taskPlanSchemaVersion,
    'title': title,
    'tasks': tasks.map((t) => t.toJson()).toList(),
    'verified': verified,
  };

  factory TaskPlan.fromJson(Map<String, dynamic> json) {
    final migrated = _migrateTaskPlan(json);
    return TaskPlan(
      title: migrated['title'] as String,
      tasks: (migrated['tasks'] as List)
          .map((t) => TaskNode.fromJson(t as Map<String, dynamic>))
          .toList(),
      verified: migrated['verified'] as bool? ?? false,
    );
  }

  /// Migrate raw JSON to the current schema version.
  static Map<String, dynamic> _migrateTaskPlan(Map<String, dynamic> json) {
    final version = json['schemaVersion'] as int? ?? 0;
    if (version >= taskPlanSchemaVersion) return json;

    // v0 → v1: ensure each task has dependsOn and blockedReason
    if (version < 1) {
      final rawTasks = json['tasks'] as List?;
      if (rawTasks != null) {
        final migrated = rawTasks.map((t) {
          if (t is! Map<String, dynamic>) return t;
          final m = Map<String, dynamic>.from(t);
          if (!m.containsKey('dependsOn')) m['dependsOn'] = <String>[];
          if (!m.containsKey('blockedReason')) m['blockedReason'] = null;
          return m;
        }).toList();
        json['tasks'] = migrated;
      }
      json['schemaVersion'] = 1;
    }

    return json;
  }
}
