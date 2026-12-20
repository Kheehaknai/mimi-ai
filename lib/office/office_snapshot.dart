import '../core/studio_roster.dart';
import '../services/agent_activity_hub.dart';
import '../widgets/agent_group/group_chat_coordinator.dart' show AgentStatus;

/// Immutable read-only view of what the Task Monitor and Office draw.
///
/// Built from the real [AgentActivityHub] ([OfficeSnapshot.fromHub]) or from
/// clearly flagged sample data ([OfficeSnapshot.mock], `isMock == true`).
class OfficeSnapshot {
  /// Oldest first, as in the hub.
  final List<TaskRecord> tasks;

  /// Roster key (`StudioAgentSpec.key`) → status. Absent = status unknown.
  final Map<String, AgentStatus> statusByKey;
  final bool isMock;

  /// True while the coordinator (น้องเสิร์ฟใจ) is waiting for the team: some
  /// other agent still has a running or queued task from the hub. Derived
  /// from real tasks only; the coordinator then counts as working, never idle.
  final bool coordinatorWaiting;

  /// While waiting: how many times the work was sent back so far (0 = none).
  /// From the real `attempt` numbers of the hub tasks.
  final int reworkRound;

  const OfficeSnapshot({
    required this.tasks,
    required this.statusByKey,
    this.isMock = false,
    this.coordinatorWaiting = false,
    this.reworkRound = 0,
  });

  /// The hub reports statuses by agent uuid. `hub.agentNames` maps every group
  /// member uuid to its team name; names seen in tasks and the coordinator id
  /// are kept as a fallback for hubs that did not report names.
  factory OfficeSnapshot.fromHub(AgentActivityHub hub) {
    final tasks = hub.tasks;
    final nameById = <String, String>{
      for (final t in tasks) t.agentId: t.agentName,
      ...hub.agentNames,
    };
    final coordinatorId = hub.coordinatorId;
    if (coordinatorId != null) {
      nameById.putIfAbsent(coordinatorId, () => StudioRoster.serve.name);
    }
    final byKey = <String, AgentStatus>{};
    hub.agentStatus.forEach((id, status) {
      final spec = StudioRoster.byName(nameById[id] ?? '');
      if (spec != null) byKey[spec.key] = status;
    });
    // The coordinator only reports "thinking" while its own request is in
    // flight. Whenever a delegated task is still running or queued it is in
    // fact waiting for the team: show that, not idle / replied.
    final open = tasks
        .where((t) =>
            (t.state == TaskState.running || t.state == TaskState.queued) &&
            t.agentName != StudioRoster.serve.name)
        .toList();
    var rework = 0;
    for (final r in open) {
      var round = r.attempt - 1;
      if (r.agentName == StudioRoster.qa.name) {
        // QA is reviewing: the round is that of the work it reviews.
        final work = tasks.where((t) =>
            t.groupId == r.groupId &&
            t.agentName != StudioRoster.qa.name &&
            t.agentName != StudioRoster.serve.name &&
            !t.createdAt.isAfter(r.createdAt));
        if (work.isNotEmpty) round = work.last.attempt - 1;
      }
      if (round > rework) rework = round;
    }
    final waiting = open.isNotEmpty;
    if (waiting) {
      final s = byKey[StudioRoster.serve.key];
      if (s == null || s == AgentStatus.idle || s == AgentStatus.replied) {
        byKey[StudioRoster.serve.key] = AgentStatus.thinking;
      }
    }
    return OfficeSnapshot(
      tasks: tasks,
      statusByKey: byKey,
      coordinatorWaiting: waiting,
      reworkRound: rework,
    );
  }

  /// Sample data for an empty hub. Always `isMock == true`; never written to
  /// the hub.
  factory OfficeSnapshot.mock({DateTime? now}) {
    final t = now ?? DateTime.now();
    TaskRecord task(
      String id,
      StudioAgentSpec who,
      String brief,
      TaskState state,
      int startedSecAgo,
      int? tookSec, {
      String? result,
    }) {
      final started = t.subtract(Duration(seconds: startedSecAgo));
      return TaskRecord(
        id: id,
        groupId: 'mock',
        agentId: 'mock-${who.key}',
        agentName: who.name,
        brief: brief,
        state: state,
        createdAt: started,
        startedAt: started,
        finishedAt: tookSec == null ? null : started.add(Duration(seconds: tookSec)),
        resultPreview: result,
      );
    }

    return OfficeSnapshot(
      isMock: true,
      tasks: [
        task('m1', StudioRoster.travel, 'วางแผนทริปเชียงใหม่ 3 วัน 2 คืน', TaskState.done, 240, 38,
            result: 'วันที่ 1 ดอยสุเทพ · วันที่ 2 ปาย · วันที่ 3 ตลาดวโรรส'),
        task('m2', StudioRoster.graphic, 'ออกแบบโปสเตอร์ทริปเชียงใหม่', TaskState.error, 190, 21,
            result: 'สร้างภาพไม่สำเร็จ: เครื่องมือไม่พร้อมใช้งาน'),
        task('m3', StudioRoster.qa, 'ตรวจโปสเตอร์และแผนทริป', TaskState.done, 90, 25,
            result: 'ตัวอย่างผลตรวจ (ข้อมูลจำลอง)'),
      ],
      statusByKey: {
        StudioRoster.serve.key: AgentStatus.idle,
        StudioRoster.travel.key: AgentStatus.replied,
        StudioRoster.graphic.key: AgentStatus.error,
        StudioRoster.qa.key: AgentStatus.replied,
        StudioRoster.pm.key: AgentStatus.idle,
        StudioRoster.fortune.key: AgentStatus.idle,
        StudioRoster.tcas.key: AgentStatus.idle,
        StudioRoster.food.key: AgentStatus.idle,
        StudioRoster.dev.key: AgentStatus.timeout,
        StudioRoster.video.key: AgentStatus.idle,
      },
    );
  }

  /// Latest task of an agent (by roster name), or null.
  TaskRecord? latestTaskFor(StudioAgentSpec spec) {
    for (var i = tasks.length - 1; i >= 0; i--) {
      if (tasks[i].agentName == spec.name) return tasks[i];
    }
    return null;
  }
}
