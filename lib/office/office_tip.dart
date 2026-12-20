import '../core/studio_roster.dart';
import '../services/agent_activity_hub.dart' show TaskState;
import '../widgets/agent_group/group_chat_coordinator.dart' show AgentStatus;
import 'office_crowd.dart';
import 'office_activities.dart';
import 'office_snapshot.dart';
import 'office_strings.dart';

/// Text of the floating status tip shown while an agent is pressed and held
/// (or hovered). Real work comes straight from the hub snapshot; with no work
/// it says "idle" plus what the decorative animation is doing right now
/// (never presented as real work).
String officeTipText({
  required OfficeStrings s,
  required OfficeSnapshot snapshot,
  required StudioAgentSpec spec,
  required OfficeActor actor,
}) {
  final status = snapshot.statusByKey[spec.key];
  final running = snapshot.tasks.where(
    (t) => t.state == TaskState.running && t.agentName == spec.name,
  );
  String text;
  if (spec.key == StudioRoster.serve.key && snapshot.coordinatorWaiting) {
    // Real: some delegated task of the team is still open.
    text = snapshot.reworkRound > 0
        ? s.l.officeTipWaitingRework(spec.name, snapshot.reworkRound)
        : s.l.officeTipWaiting(spec.name);
  } else if (running.isNotEmpty) {
    var brief = running.first.displayBrief.replaceAll('\n', ' ').trim();
    if (brief.length > 26) brief = '${brief.substring(0, 26)}…';
    text = s.l.officeTipWorking(spec.name, brief);
  } else if (status != null && status != AgentStatus.idle) {
    text = s.l.officeTipStatus(spec.name, s.agentStatus(status));
  } else {
    text = s.l.officeTipIdle(spec.name, officeActivityLabel(s, actor));
  }
  return snapshot.isMock ? s.l.officeTipSample(text) : text;
}

/// What the decorative life of [actor] looks like at this moment.
String officeActivityLabel(OfficeStrings s, OfficeActor actor) {
  switch (actor.mode) {
    case ActorMode.sitting:
      return s.l.officeDoSitting;
    case ActorMode.delivering:
    case ActorMode.handingOver:
    case ActorMode.returning:
      return s.l.officeDoCarrying;
    case ActorMode.atSpot:
      return switch (actor.activity) {
        ActivityKind.sofa => s.l.officeDoSofa,
        ActivityKind.stool => s.l.officeDoStool,
        ActivityKind.cafeOrder => s.l.officeDoCafeOrder,
        ActivityKind.cafeTable => s.l.officeDoCafeTable,
        ActivityKind.chat => s.l.officeDoChat,
        _ => s.l.officeDoWalking,
      };
    case ActorMode.toSpot:
    case ActorMode.toSeat:
      return s.l.officeDoWalking;
  }
}
