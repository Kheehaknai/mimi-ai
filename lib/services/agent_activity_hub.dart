import 'package:flutter/foundation.dart';

import '../widgets/agent_group/group_chat_coordinator.dart' show AgentStatus;
import '../widgets/agent_group/qa_flow.dart' show QaVerdict;
import 'ai_service_base.dart' show AiHttpClient;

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

  /// AI requests (retries included) made while this task ran. Delegations
  /// run one at a time, so this is the sub-agent's own cost. Null until done.
  final int? requests;

  /// Only on QA tasks: what QA decided. Null = no clear verdict.
  final QaVerdict? verdict;

  /// The user's own request that started this delegation (as typed). Used to
  /// show a short readable title when [brief] (written by the coordinator for
  /// the agent) is in a language the user did not use.
  final String? userRequest;

  /// Short title for lists: [brief], unless the brief has no Thai letters and
  /// the user's request is known — then the shortened user request, so a Thai
  /// user does not see an English instruction to the agent.
  String get displayBrief {
    final req = userRequest?.replaceAll(RegExp(r'\s+'), ' ').trim() ?? '';
    final hasThai = RegExp('[\u0E00-\u0E7F]').hasMatch(brief);
    if (hasThai || req.isEmpty) return brief;
    return req.length > 60 ? '${req.substring(0, 60)}…' : req;
  }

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
    this.requests,
    this.verdict,
    this.userRequest,
  });

  TaskRecord copyWith({
    TaskState? state,
    DateTime? startedAt,
    DateTime? finishedAt,
    String? resultPreview,
    int? requests,
    QaVerdict? verdict,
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
    requests: requests ?? this.requests,
    verdict: verdict ?? this.verdict,
    userRequest: userRequest,
  );
}

/// Real cost of one user message in a group chat (for smoke tests and the
/// Task Monitor): AI requests incl. retries, 429s, delegations, wall time.
@immutable
class RunMetrics {
  final String groupId;
  final int requests;
  final int rateLimited;
  final int delegations;
  final Duration duration;
  final DateTime finishedAt;

  RunMetrics({
    required this.groupId,
    required this.requests,
    required this.rateLimited,
    required this.delegations,
    required this.duration,
    DateTime? finishedAt,
  }) : finishedAt = finishedAt ?? DateTime.now();

  @override
  String toString() =>
      'run group=$groupId requests=$requests rateLimited=$rateLimited '
      'delegations=$delegations seconds=${duration.inMilliseconds / 1000}';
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
  final Map<String, String> _agentNames = {};
  final Map<String, int> _requestsAtStart = {};
  final List<RunMetrics> _runs = [];
  String? _groupId;
  String? _coordinatorId;

  /// Tasks in creation order (newest last).
  List<TaskRecord> get tasks => List.unmodifiable(_tasks);

  /// agentId → current status, for the group that last reported.
  Map<String, AgentStatus> get agentStatus => Map.unmodifiable(_agentStatus);

  /// agentId → team name for every member of the group that last reported
  /// (also agents that have not received a task yet).
  Map<String, String> get agentNames => Map.unmodifiable(_agentNames);

  /// Finished user-message runs, newest last (at most [maxTasks]).
  List<RunMetrics> get runs => List.unmodifiable(_runs);

  String? get groupId => _groupId;
  String? get coordinatorId => _coordinatorId;

  // ── Writers (GroupChatController only) ──

  void reportStatuses({
    required String groupId,
    required String? coordinatorId,
    required Map<String, AgentStatus> statuses,
    Map<String, String> agentNames = const {},
  }) {
    final changed =
        _groupId != groupId ||
        _coordinatorId != coordinatorId ||
        !mapEquals(_agentStatus, statuses) ||
        !mapEquals(_agentNames, agentNames);
    if (!changed) return;
    _groupId = groupId;
    _coordinatorId = coordinatorId;
    _agentStatus
      ..clear()
      ..addAll(statuses);
    _agentNames
      ..clear()
      ..addAll(agentNames);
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
    String? userRequest,
  }) {
    final now = DateTime.now();
    _requestsAtStart[id] = AiHttpClient.requestCount.value;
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
        userRequest: userRequest,
      ),
    );
    if (_tasks.length > maxTasks) _tasks.removeAt(0);
    notifyListeners();
    return id;
  }

  void finishTask(
    String id, {
    required TaskState state,
    String? result,
    QaVerdict? verdict,
  }) {
    final i = _tasks.indexWhere((t) => t.id == id);
    if (i < 0) return;
    final preview = result == null
        ? null
        : (result.length > previewLength
              ? '${result.substring(0, previewLength)}…'
              : result);
    final start = _requestsAtStart.remove(id);
    _tasks[i] = _tasks[i].copyWith(
      state: state,
      finishedAt: DateTime.now(),
      resultPreview: preview,
      verdict: verdict,
      requests: start == null ? null : AiHttpClient.requestCount.value - start,
    );
    notifyListeners();
  }

  void reportRun(RunMetrics metrics) {
    _runs.add(metrics);
    if (_runs.length > maxTasks) _runs.removeAt(0);
    notifyListeners();
  }

  @visibleForTesting
  void clear() {
    _tasks.clear();
    _agentStatus.clear();
    _agentNames.clear();
    _requestsAtStart.clear();
    _runs.clear();
    _groupId = null;
    _coordinatorId = null;
    notifyListeners();
  }
}
