import 'package:flutter/widgets.dart';

import '../core/studio_roster.dart' show StudioGroup;
import '../l10n/app_localizations.dart';
import '../services/agent_activity_hub.dart' show TaskState;
import '../widgets/agent_group/group_chat_coordinator.dart' show AgentStatus;

/// User-facing text of the Task Monitor and Office screens. The words live in
/// the ARB files (keys `office*`); this class keeps the short names the
/// screens use and the few pieces of logic (status/state/group lookups).
class OfficeStrings {
  final AppLocalizations l;
  const OfficeStrings(this.l);

  OfficeStrings.thai() : l = lookupAppLocalizations(const Locale('th'));
  OfficeStrings.english() : l = lookupAppLocalizations(const Locale('en'));

  factory OfficeStrings.of(BuildContext context) {
    final loc = Localizations.of<AppLocalizations>(context, AppLocalizations);
    if (loc != null) return OfficeStrings(loc);
    final code = Localizations.maybeLocaleOf(context)?.languageCode;
    return code == 'th' ? OfficeStrings.thai() : OfficeStrings.english();
  }

  bool get th => l.localeName == 'th';

  String get taskMonitorTitle => l.officeTaskMonitorTitle;
  String get officeTitle => l.officeTitle;
  String get mockBadge => l.officeMockBadge;
  String get mockBanner => l.officeMockBanner;
  String get agentsHeader => l.officeAgentsHeader;
  String get tasksHeader => l.officeTasksHeader;
  String get noTasks => l.officeNoTasks;
  String get statusUnknown => l.officeStatusUnknown;
  String get started => l.officeStarted;
  String get finished => l.officeFinished;
  String get duration => l.officeDuration;
  String get result => l.officeResult;
  String get errorLabel => l.officeError;
  String get running => l.officeRunning;
  String get requestsLabel => l.officeRequests;
  String get verdictPass => l.officeVerdictPass;
  String get verdictFail => l.officeVerdictFail;
  String reworkLabel(int attempt) => l.officeRework(attempt - 1);
  String get attempt => l.officeAttempt;
  String get currentTask => l.officeCurrentTask;
  String get lastTask => l.officeLastTask;
  String get nothingYet => l.officeNothingYet;
  String get commandTeam => l.officeCommandTeam;

  /// Light-hearted lines for the decorative chat bubbles (not real chat).
  List<String> get flairChatLines => [
        l.officeFlairChat1,
        l.officeFlairChat2,
        l.officeFlairChat3,
        l.officeFlairChat4,
        l.officeFlairChat5,
        l.officeFlairChat6,
      ];

  String agentStatus(AgentStatus s) => switch (s) {
        AgentStatus.idle => l.officeAgentIdle,
        AgentStatus.thinking => l.officeAgentThinking,
        AgentStatus.replied => l.officeAgentReplied,
        AgentStatus.error => l.officeAgentError,
        AgentStatus.timeout => l.officeAgentTimeout,
        AgentStatus.cancelled => l.officeAgentCancelled,
      };

  String taskState(TaskState s) => switch (s) {
        TaskState.queued => l.officeTaskQueued,
        TaskState.running => l.officeTaskRunning,
        TaskState.done => l.officeTaskDone,
        TaskState.error => l.officeTaskError,
        TaskState.timeout => l.officeTaskTimeout,
        TaskState.cancelled => l.officeTaskCancelled,
      };

  String get zoomIn => l.officeZoomIn;
  String get zoomOut => l.officeZoomOut;
  String get zoomFit => l.officeZoomFit;

  String groupName(StudioGroup g) => switch (g) {
        StudioGroup.frontOffice => l.officeGroupFront,
        StudioGroup.management => l.officeGroupManagement,
        StudioGroup.advisor => l.officeGroupAdvisor,
        StudioGroup.production => l.officeGroupProduction,
        StudioGroup.quality => l.officeGroupQuality,
      };

  String formatDuration(Duration d) {
    final s = d.inSeconds;
    if (s < 60) return l.officeDurationSeconds(s);
    return l.officeDurationMinutes(s ~/ 60, s % 60);
  }
}
