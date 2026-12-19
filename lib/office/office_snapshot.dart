import 'dart:ui' show Color;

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

  const OfficeSnapshot({
    required this.tasks,
    required this.statusByKey,
    this.isMock = false,
  });

  /// The hub reports statuses by agent uuid and tasks carry the agent name, so
  /// a uuid is matched to the roster through the tasks (and the coordinator).
  factory OfficeSnapshot.fromHub(AgentActivityHub hub) {
    final tasks = hub.tasks;
    final nameById = <String, String>{
      for (final t in tasks) t.agentId: t.agentName,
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
    return OfficeSnapshot(tasks: tasks, statusByKey: byKey);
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
        task('m3', StudioRoster.qa, 'ตรวจโปสเตอร์และแผนทริป', TaskState.running, 25, null),
      ],
      statusByKey: {
        StudioRoster.serve.key: AgentStatus.idle,
        StudioRoster.travel.key: AgentStatus.replied,
        StudioRoster.graphic.key: AgentStatus.error,
        StudioRoster.qa.key: AgentStatus.thinking,
        StudioRoster.food.key: AgentStatus.idle,
        StudioRoster.dev.key: AgentStatus.timeout,
        StudioRoster.video.key: AgentStatus.cancelled,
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

/// Colors shared by both screens so the same state looks the same everywhere.
class OfficeColors {
  OfficeColors._();

  static Color agent(AgentStatus? s) => switch (s) {
        null => const Color(0xFF9E9E9E),
        AgentStatus.idle => const Color(0xFF78909C),
        AgentStatus.thinking => const Color(0xFF1E88E5),
        AgentStatus.replied => const Color(0xFF43A047),
        AgentStatus.error => const Color(0xFFE53935),
        AgentStatus.timeout => const Color(0xFFFB8C00),
        AgentStatus.cancelled => const Color(0xFF8E24AA),
      };

  static Color task(TaskState s) => switch (s) {
        TaskState.queued => const Color(0xFF78909C),
        TaskState.running => const Color(0xFF1E88E5),
        TaskState.done => const Color(0xFF43A047),
        TaskState.error => const Color(0xFFE53935),
        TaskState.timeout => const Color(0xFFFB8C00),
        TaskState.cancelled => const Color(0xFF8E24AA),
      };
}
