import 'package:flutter/material.dart';

import '../../core/service_locator.dart';
import '../../core/studio_roster.dart';
import '../../services/agent_activity_hub.dart';
import '../../widgets/agent_group/group_chat_coordinator.dart' show AgentStatus;
import '../../widgets/agent_group/qa_flow.dart' show QaVerdict;
import '../../core/agent_colors.dart';
import '../office_palette.dart';
import '../office_snapshot.dart';
import '../office_strings.dart';

/// List-style Task Monitor: current status of every team member plus the real
/// delegated tasks, read from [AgentActivityHub] (read-only).
///
/// While the hub is empty it shows an empty state (sample data only when
/// [showMockWhenEmpty] is set, always labelled MOCK).
class TaskMonitorScreen extends StatelessWidget {
  /// Injected in tests; defaults to the app-wide hub.
  final AgentActivityHub? hub;
  final bool showMockWhenEmpty;

  const TaskMonitorScreen({
    super.key,
    this.hub,
    this.showMockWhenEmpty = false,
  });

  @override
  Widget build(BuildContext context) {
    final h = hub ?? getIt<AgentActivityHub>();
    final s = OfficeStrings.of(context);
    return Scaffold(
      backgroundColor: _TmColors.of(context).page,
      // AppBar colors come from the app theme (lane C) so all tabs match.
      appBar: AppBar(title: Text(s.taskMonitorTitle)),
      body: ListenableBuilder(
        listenable: h,
        builder: (context, _) {
          var snap = OfficeSnapshot.fromHub(h);
          if (showMockWhenEmpty && snap.tasks.isEmpty && h.agentStatus.isEmpty) {
            snap = OfficeSnapshot.mock();
          }
          return TaskMonitorView(snapshot: snap);
        },
      ),
    );
  }
}

/// Result previews are short Markdown from the model; the monitor shows plain
/// text, so drop the markers (bold, headings, backticks, bullets).
String plainText(String md) {
  var s = md
      .replaceAll(RegExp(r'\*\*|__|`'), '')
      .replaceAllMapped(RegExp(r'^\s{0,3}#{1,6}\s*', multiLine: true), (_) => '')
      .replaceAllMapped(RegExp(r'^\s*[-*]\s+', multiLine: true), (_) => '• ')
      .replaceAllMapped(RegExp(r'\[([^\]]+)\]\([^)]*\)'), (m) => m[1]!);
  return s.trim();
}

/// Pure view of an [OfficeSnapshot] (no hub), used by the screen and tests.
class TaskMonitorView extends StatelessWidget {
  final OfficeSnapshot snapshot;
  const TaskMonitorView({super.key, required this.snapshot});

  @override
  Widget build(BuildContext context) {
    final s = OfficeStrings.of(context);
    final tasks = snapshot.tasks.reversed.toList();
    return ColoredBox(
      color: _TmColors.of(context).page,
      child: DefaultTextStyle.merge(
        style: TextStyle(color: _TmColors.of(context).text),
        child: ListView(
      padding: const EdgeInsets.all(12),
      children: [
        if (snapshot.isMock) _MockBanner(text: s.mockBanner),
        _Header(s.agentsHeader),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final spec in StudioRoster.all)
              _AgentChip(
                spec: spec,
                status: snapshot.statusByKey[spec.key],
                s: s,
                waiting: spec.key == StudioRoster.serve.key && snapshot.coordinatorWaiting,
              ),
          ],
        ),
        const SizedBox(height: 16),
        _Header(s.tasksHeader),
        if (tasks.isEmpty)
          Padding(
            padding: const EdgeInsets.all(24),
            child: Center(child: Text(s.noTasks)),
          )
        else
          for (final t in tasks) _TaskCard(task: t, s: s, mock: snapshot.isMock),
      ],
        ),
      ),
    );
  }
}

class _MockBanner extends StatelessWidget {
  final String text;
  const _MockBanner({required this.text});

  @override
  Widget build(BuildContext context) => Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: OfficePalette.mockFill,
          border: Border.all(color: OfficePalette.mockBorder),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Row(
          children: [
            const Icon(Icons.science_outlined, color: OfficePalette.mockBorder),
            const SizedBox(width: 8),
            Expanded(
              child: Text(text, style: const TextStyle(color: OfficePalette.mockText)),
            ),
          ],
        ),
      );
}

class _Header extends StatelessWidget {
  final String text;
  const _Header(this.text);

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(bottom: 8),
        child: Text(
          text,
          style: Theme.of(context)
              .textTheme
              .titleMedium
              ?.copyWith(color: _TmColors.of(context).header, fontWeight: FontWeight.w700),
        ),
      );
}

class _AgentChip extends StatelessWidget {
  final StudioAgentSpec spec;
  final AgentStatus? status;
  final OfficeStrings s;
  final bool waiting;
  const _AgentChip({
    required this.spec,
    required this.status,
    required this.s,
    this.waiting = false,
  });

  @override
  Widget build(BuildContext context) {
    final color = OfficePalette.agent(status);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        border: Border.all(color: color),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 10,
            height: 10,
            decoration: BoxDecoration(color: color, shape: BoxShape.circle),
          ),
          const SizedBox(width: 6),
          Flexible(
            child: Text(
              '${spec.name} · ${waiting ? s.l.officeWaitingTeam : (status == null ? s.statusUnknown : s.agentStatus(status!))}',
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }
}

class _TaskCard extends StatelessWidget {
  final TaskRecord task;
  final OfficeStrings s;
  final bool mock;
  const _TaskCard({required this.task, required this.s, required this.mock});

  static String _clock(DateTime t) {
    String two(int v) => v.toString().padLeft(2, '0');
    return '${two(t.hour)}:${two(t.minute)}:${two(t.second)}';
  }

  @override
  Widget build(BuildContext context) {
    final color = OfficePalette.task(task.state);
    final failed = task.state == TaskState.error || task.state == TaskState.timeout;
    final start = task.startedAt;
    final end = task.finishedAt;
    final took = (start != null && end != null) ? end.difference(start) : null;
    final theme = Theme.of(context);
    return Card(
      color: _TmColors.of(context).card,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(10),
        side: BorderSide(color: _TmColors.of(context).border),
      ),
      margin: const EdgeInsets.only(bottom: 10),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(task.agentName,
                      style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w600)),
                ),
                if (mock) ...[
                  _Pill(text: s.mockBadge, color: OfficePalette.mockBorder),
                  const SizedBox(width: 6),
                ],
                if (task.verdict != null) ...[
                  _Pill(
                    text: task.verdict == QaVerdict.pass ? s.verdictPass : s.verdictFail,
                    color: task.verdict == QaVerdict.pass
                        ? OfficePalette.verdictPass
                        : OfficePalette.verdictFail,
                  ),
                  const SizedBox(width: 6),
                ],
                _Pill(text: s.taskState(task.state), color: color),
              ],
            ),
            const SizedBox(height: 6),
            Text(task.displayBrief, maxLines: 3, overflow: TextOverflow.ellipsis),
            const SizedBox(height: 6),
            Wrap(
              spacing: 12,
              children: [
                if (start != null) Text('${s.started} ${_clock(start)}', style: theme.textTheme.bodySmall?.copyWith(color: _TmColors.of(context).textSecondary)),
                if (end != null) Text('${s.finished} ${_clock(end)}', style: theme.textTheme.bodySmall?.copyWith(color: _TmColors.of(context).textSecondary)),
                if (took != null)
                  Text('${s.duration} ${s.formatDuration(took)}', style: theme.textTheme.bodySmall?.copyWith(color: _TmColors.of(context).textSecondary)),
                if (end == null && task.state == TaskState.running)
                  Text(s.running, style: theme.textTheme.bodySmall?.copyWith(color: _TmColors.of(context).textSecondary)),
                if (task.requests != null)
                  Text('${s.requestsLabel} ${task.requests}', style: theme.textTheme.bodySmall?.copyWith(color: _TmColors.of(context).textSecondary)),
                if (task.attempt > 1)
                  Text(s.reworkLabel(task.attempt), style: theme.textTheme.bodySmall?.copyWith(color: _TmColors.of(context).textSecondary)),
              ],
            ),
            if (task.resultPreview != null) ...[
              const SizedBox(height: 6),
              Text(
                '${failed ? s.errorLabel : s.result}: ${plainText(task.resultPreview!)}',
                maxLines: 4,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(color: failed ? OfficePalette.failedText : _TmColors.of(context).text),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _Pill extends StatelessWidget {
  final String text;
  final Color color;
  const _Pill({required this.text, required this.color});

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.15),
          border: Border.all(color: color),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Text(text, style: TextStyle(fontSize: 12, color: color, fontWeight: FontWeight.w600)),
      );
}

/// Colours of this screen: the office cream palette in light mode (unchanged)
/// and the app's dark theme in dark mode, so the body no longer stays light.
class _TmColors {
  final Color page, card, border, text, textSecondary, header;
  const _TmColors(this.page, this.card, this.border, this.text, this.textSecondary, this.header);

  static const _light = _TmColors(
    OfficePalette.pageBackground,
    OfficePalette.cardBackground,
    OfficePalette.cardBorder,
    OfficePalette.textPrimary,
    OfficePalette.textSecondary,
    OfficePalette.sectionHeader,
  );

  static _TmColors of(BuildContext context) {
    if (Theme.of(context).brightness != Brightness.dark) return _light;
    final nc = AgentColors.of(context);
    return _TmColors(nc.background, nc.cardBackground, nc.divider, nc.textPrimary,
        nc.textSecondary, nc.primary);
  }
}
