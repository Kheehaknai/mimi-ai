import 'package:flutter/widgets.dart';

import '../core/studio_roster.dart' show StudioGroup;
import '../services/agent_activity_hub.dart' show TaskState;
import '../widgets/agent_group/group_chat_coordinator.dart' show AgentStatus;

/// User-facing text of the Task Monitor and Office screens (Thai / English).
///
/// Lane D keeps its own table until lane C moves these into the ARB files.
class OfficeStrings {
  final bool th;
  const OfficeStrings.thai() : th = true;
  const OfficeStrings.english() : th = false;

  factory OfficeStrings.of(BuildContext context) {
    final code = Localizations.maybeLocaleOf(context)?.languageCode;
    return code == 'th' ? const OfficeStrings.thai() : const OfficeStrings.english();
  }

  String get taskMonitorTitle => th ? 'มอนิเตอร์งาน' : 'Task Monitor';
  String get officeTitle => th ? 'ออฟฟิศ' : 'Office';
  String get mockBadge => th ? 'จำลอง' : 'MOCK';
  String get mockBanner => th
      ? 'จำลอง — ข้อมูลตัวอย่าง ไม่ใช่งานจริง (ยังไม่มีงานจากทีม)'
      : 'MOCK — sample data, not real tasks (the team has no tasks yet)';
  String get agentsHeader => th ? 'สถานะทีม' : 'Team status';
  String get tasksHeader => th ? 'รายการงาน' : 'Tasks';
  String get noTasks => th ? 'ยังไม่มีงานที่มอบหมาย' : 'No tasks yet';
  String get statusUnknown => th ? 'ยังไม่ทราบ' : 'Unknown';
  String get started => th ? 'เริ่ม' : 'Started';
  String get finished => th ? 'จบ' : 'Finished';
  String get duration => th ? 'ใช้เวลา' : 'Took';
  String get result => th ? 'ผลลัพธ์' : 'Result';
  String get errorLabel => th ? 'ข้อผิดพลาด' : 'Error';
  String get running => th ? 'กำลังทำ' : 'running';
  String get requestsLabel => th ? 'คำขอ AI' : 'AI requests';
  String get verdictPass => th ? 'QA ผ่าน' : 'QA passed';
  String get verdictFail => th ? 'QA ไม่ผ่าน' : 'QA failed';
  String reworkLabel(int attempt) =>
      th ? 'ถูกตีกลับ แก้ครั้งที่ ${attempt - 1}' : 'Sent back — rework #${attempt - 1}';
  String get attempt => th ? 'ครั้งที่' : 'Attempt';
  String get currentTask => th ? 'งานปัจจุบัน' : 'Current task';
  String get lastTask => th ? 'งานล่าสุด' : 'Last task';
  String get nothingYet => th ? 'ยังไม่มีงาน' : 'No task yet';

  String agentStatus(AgentStatus s) => switch (s) {
        AgentStatus.idle => th ? 'ว่าง' : 'Idle',
        AgentStatus.thinking => th ? 'กำลังคิด' : 'Thinking',
        AgentStatus.replied => th ? 'ตอบแล้ว' : 'Replied',
        AgentStatus.error => th ? 'ผิดพลาด' : 'Error',
        AgentStatus.timeout => th ? 'หมดเวลา' : 'Timed out',
        AgentStatus.cancelled => th ? 'ถูกยกเลิก' : 'Cancelled',
      };

  String taskState(TaskState s) => switch (s) {
        TaskState.queued => th ? 'รอคิว' : 'Queued',
        TaskState.running => th ? 'กำลังทำ' : 'Running',
        TaskState.done => th ? 'เสร็จ' : 'Done',
        TaskState.error => th ? 'ผิดพลาด' : 'Error',
        TaskState.timeout => th ? 'หมดเวลา' : 'Timed out',
        TaskState.cancelled => th ? 'ถูกยกเลิก' : 'Cancelled',
      };

  String get zoomIn => th ? 'ขยาย' : 'Zoom in';
  String get zoomOut => th ? 'ย่อ' : 'Zoom out';
  String get zoomFit => th ? 'พอดีจอ' : 'Fit to screen';

  String groupName(StudioGroup g) => switch (g) {
        StudioGroup.frontOffice => th ? 'หน้าบ้าน' : 'Front office',
        StudioGroup.management => th ? 'บริหาร' : 'Management',
        StudioGroup.advisor => th ? 'ที่ปรึกษา' : 'Advisors',
        StudioGroup.production => th ? 'ผลิต' : 'Production',
        StudioGroup.quality => th ? 'ตรวจสอบ' : 'Quality',
      };

  String formatDuration(Duration d) {
    final s = d.inSeconds;
    if (s < 60) return th ? '$s วินาที' : '${s}s';
    final m = s ~/ 60;
    final r = s % 60;
    return th ? '$m นาที $r วินาที' : '${m}m ${r}s';
  }
}
