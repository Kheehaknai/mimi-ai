import 'package:flutter/foundation.dart';

import '../widgets/agent_group/group_chat_coordinator.dart' show AgentStatus;

/// State of one delegated task. Mirrors what the controller really knows;
/// there is deliberately no progress percentage.
enum TaskState { queued, running, done, error, timeout, cancelled }

/// One `delegate_task` call from the coordinator to a sub-agent.
@immutable
class TaskRecord {
  final String id;
  final String groupId;
  final String agentId;
  final String agentName;
  final String brief;
  final TaskState state;
  final DateTime createdAt;
  final DateTime? startedAt;
  final DateTime? finishedAt;

  /// Shortened result text (at most [AgentActivityHub.previewLength] chars).
  final String? resultPreview;

  /// 1 = first attempt; 2+ = sent back for rework (e.g. after QA).
  final int attempt;

  const TaskRecord({
    required this.id,
    required this.groupId,
    required this.agentId,
    required this.agentName,
    required this.brief,
    required this.state,
    required this.createdAt,
    this.startedAt,
    this.finishedAt,
    this.resultPreview,
    this.attempt = 1,
  });

  TaskRecord copyWith({
    TaskState? state,
    DateTime? startedAt,
    DateTime? finishedAt,
    String? resultPreview,
  }) => TaskRecord(
    id: id,
    groupId: groupId,
    agentId: agentId,
    agentName: agentName,
    brief: brief,
    state: state ?? this.state,
    createdAt: createdAt,
    startedAt: startedAt ?? this.startedAt,
    finishedAt: finishedAt ?? this.finishedAt,
    resultPreview: resultPreview ?? this.resultPreview,
    attempt: attempt,
  );
}

/// App-wide, read-only view of real agent activity for the Task Monitor and
/// the Office screen (lane D).
///
/// Only `GroupChatController` (lane A) writes to it. Readers listen with
/// [addListener] / `ListenableBuilder`. Data lives in memory for the current
/// app session only.
class AgentActivityHub extends ChangeNotifier {
  static const int previewLength = 300;
  static const int maxTasks = 200;

  final List<TaskRecord> _tasks = [];
  final Map<String, AgentStatus> _agentStatus = {};
  String? _groupId;
  String? _coordinatorId;

  /// Tasks in creation order (newest last).
  List<TaskRecord> get tasks => List.unmodifiable(_tasks);

  /// agentId → current status, for the group that last reported.
  Map<String, AgentStatus> get agentStatus => Map.unmodifiable(_agentStatus);

  String? get groupId => _groupId;
  String? get coordinatorId => _coordinatorId;

  // ── Writers (GroupChatController only) ──

  void reportStatuses({
    required String groupId,
    required String? coordinatorId,
    required Map<String, AgentStatus> statuses,
  }) {
    final changed = _groupId != groupId ||
        _coordinatorId != coordinatorId ||
        !mapEquals(_agentStatus, statuses);
    if (!changed) return;
    _groupId = groupId;
    _coordinatorId = coordinatorId;
    _agentStatus
      ..clear()
      ..addAll(statuses);
    notifyListeners();
  }

  /// Records a new task and returns its id.
  String startTask({
    required String id,
    required String groupId,
    required String agentId,
    required String agentName,
    required String brief,
    int attempt = 1,
  }) {
    final now = DateTime.now();
    _tasks.add(
      TaskRecord(
        id: id,
        groupId: groupId,
        agentId: agentId,
        agentName: agentName,
        brief: brief,
        state: TaskState.running,
        createdAt: now,
        startedAt: now,
        attempt: attempt,
      ),
    );
    if (_tasks.length > maxTasks) _tasks.removeAt(0);
    notifyListeners();
    return id;
  }

  void finishTask(String id, {required TaskState state, String? result}) {
    final i = _tasks.indexWhere((t) => t.id == id);
    if (i < 0) return;
    final preview = result == null
        ? null
        : (result.length > previewLength
            ? '${result.substring(0, previewLength)}…'
            : result);
    _tasks[i] = _tasks[i].copyWith(
      state: state,
      finishedAt: DateTime.now(),
      resultPreview: preview,
    );
    notifyListeners();
  }

  @visibleForTesting
  void clear() {
    _tasks.clear();
    _agentStatus.clear();
    _groupId = null;
    _coordinatorId = null;
    notifyListeners();
  }
}
