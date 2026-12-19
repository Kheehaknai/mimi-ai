import 'package:flame/game.dart';
import 'package:flutter/material.dart';

import '../core/service_locator.dart';
import '../core/studio_roster.dart';
import '../services/agent_activity_hub.dart';
import 'office_game.dart';
import 'office_layout.dart';
import 'office_snapshot.dart';
import 'office_strings.dart';

/// Pixel-art office: one desk per team member, pose follows the real agent
/// status from [AgentActivityHub] (read-only). Shows labelled sample data
/// while the hub is empty. Tap a desk for that agent's latest task.
class OfficeScreen extends StatelessWidget {
  final AgentActivityHub? hub;
  final bool showMockWhenEmpty;

  const OfficeScreen({super.key, this.hub, this.showMockWhenEmpty = true});

  @override
  Widget build(BuildContext context) {
    final h = hub ?? getIt<AgentActivityHub>();
    final s = OfficeStrings.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(s.officeTitle)),
      body: ListenableBuilder(
        listenable: h,
        builder: (context, _) {
          var snap = OfficeSnapshot.fromHub(h);
          if (showMockWhenEmpty && snap.tasks.isEmpty && h.agentStatus.isEmpty) {
            snap = OfficeSnapshot.mock();
          }
          return OfficeView(snapshot: snap);
        },
      ),
    );
  }
}

/// Office drawing + tap handling for one [OfficeSnapshot].
class OfficeView extends StatefulWidget {
  final OfficeSnapshot snapshot;
  final String? fontFamily;
  final List<String>? fontFamilyFallback;

  /// Tests set this to false for a fixed frame.
  final bool animate;

  const OfficeView({
    super.key,
    required this.snapshot,
    this.fontFamily,
    this.fontFamilyFallback,
    this.animate = true,
  });

  @override
  State<OfficeView> createState() => _OfficeViewState();
}

class _OfficeViewState extends State<OfficeView> {
  OfficeGame? _game;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final s = OfficeStrings.of(context);
    final g = _game;
    if (g == null) {
      _game = OfficeGame(
        snapshot: widget.snapshot,
        strings: s,
        fontFamily: widget.fontFamily,
        fontFamilyFallback: widget.fontFamilyFallback,
        animate: widget.animate,
      );
    } else {
      g.setData(widget.snapshot, s);
    }
  }

  @override
  void didUpdateWidget(OfficeView old) {
    super.didUpdateWidget(old);
    _game?.setData(widget.snapshot, OfficeStrings.of(context));
  }

  void _openDetails(StudioAgentSpec spec) {
    final s = OfficeStrings.of(context);
    final snap = widget.snapshot;
    final status = snap.statusByKey[spec.key];
    final task = snap.latestTaskFor(spec);
    showModalBottomSheet<void>(
      context: context,
      builder: (_) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(children: [
                Expanded(
                  child: Text(spec.name, style: Theme.of(context).textTheme.titleMedium),
                ),
                if (snap.isMock)
                  Text(s.mockBadge,
                      style: const TextStyle(
                          color: Color(0xFFFFB300), fontWeight: FontWeight.w700)),
              ]),
              const SizedBox(height: 4),
              Text(s.groupName(spec.group)),
              const SizedBox(height: 8),
              Text(status == null ? s.statusUnknown : s.agentStatus(status),
                  style: TextStyle(
                      color: OfficeColors.agent(status), fontWeight: FontWeight.w600)),
              const SizedBox(height: 12),
              if (task == null)
                Text(s.nothingYet)
              else ...[
                Text(
                  task.state == TaskState.running ? s.currentTask : s.lastTask,
                  style: Theme.of(context).textTheme.labelLarge,
                ),
                Text('${s.taskState(task.state)} · ${task.brief}'),
                if (task.resultPreview != null)
                  Padding(
                    padding: const EdgeInsets.only(top: 6),
                    child: Text(
                      '${task.state == TaskState.error || task.state == TaskState.timeout ? s.errorLabel : s.result}: ${task.resultPreview}',
                      maxLines: 6,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final s = OfficeStrings.of(context);
    return Column(
      children: [
        if (widget.snapshot.isMock)
          Container(
            width: double.infinity,
            color: const Color(0xFFFFF3CD),
            padding: const EdgeInsets.all(10),
            child: Text(s.mockBanner, style: const TextStyle(color: Color(0xFF5F4B00))),
          ),
        Expanded(
          child: LayoutBuilder(
            builder: (context, c) => GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTapUp: (d) {
                final spec = OfficeLayout.hitTest(c.biggest, d.localPosition);
                if (spec != null) _openDetails(spec);
              },
              child: GameWidget(game: _game!),
            ),
          ),
        ),
      ],
    );
  }
}
