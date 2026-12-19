import 'dart:ui' as ui;

import 'package:flame/game.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show rootBundle;

import '../core/service_locator.dart';
import '../core/studio_roster.dart';
import '../services/agent_activity_hub.dart';
import 'office_decor.dart';
import 'office_game.dart';
import 'office_layout.dart';
import 'office_palette.dart';
import 'office_snapshot.dart';
import 'office_strings.dart';

/// Pixel-art office: one desk per team member, pose follows the real agent
/// status from [AgentActivityHub] (read-only). Shows labelled sample data
/// while the hub is empty. Tap a desk for that agent's latest task.
class OfficeScreen extends StatefulWidget {
  final AgentActivityHub? hub;
  final bool showMockWhenEmpty;

  const OfficeScreen({super.key, this.hub, this.showMockWhenEmpty = true});

  @override
  State<OfficeScreen> createState() => _OfficeScreenState();
}

class _OfficeScreenState extends State<OfficeScreen> {
  ui.Image? _sheet;

  @override
  void initState() {
    super.initState();
    OfficeDecor.load(rootBundle).then((img) {
      if (mounted && img != null) setState(() => _sheet = img);
    });
  }

  @override
  Widget build(BuildContext context) {
    final hub = widget.hub;
    final showMockWhenEmpty = widget.showMockWhenEmpty;
    final h = hub ?? getIt<AgentActivityHub>();
    final s = OfficeStrings.of(context);
    return Scaffold(
      backgroundColor: OfficePalette.pageBackground,
      appBar: AppBar(
        title: Text(s.officeTitle),
        backgroundColor: OfficePalette.appBarBackground,
        foregroundColor: OfficePalette.appBarForeground,
      ),
      body: ListenableBuilder(
        listenable: h,
        builder: (context, _) {
          var snap = OfficeSnapshot.fromHub(h);
          if (showMockWhenEmpty && snap.tasks.isEmpty && h.agentStatus.isEmpty) {
            snap = OfficeSnapshot.mock();
          }
          return OfficeView(snapshot: snap, sheet: _sheet);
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

  /// Decoration sheet (null = no decorations).
  final ui.Image? sheet;

  /// Tests only: freeze the delegation trip at this many seconds.
  final double? tripFreezeAt;

  const OfficeView({
    super.key,
    required this.snapshot,
    this.fontFamily,
    this.fontFamilyFallback,
    this.animate = true,
    this.sheet,
    this.tripFreezeAt,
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
        sheet: widget.sheet,
        tripFreezeAt: widget.tripFreezeAt,
      );
      _game!.setData(widget.snapshot, s);
    } else {
      g.setData(widget.snapshot, s);
    }
  }

  @override
  void didUpdateWidget(OfficeView old) {
    super.didUpdateWidget(old);
    _game?.sheet = widget.sheet;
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
                          color: OfficePalette.mockBorder, fontWeight: FontWeight.w700)),
              ]),
              const SizedBox(height: 4),
              Text(s.groupName(spec.group)),
              const SizedBox(height: 8),
              Text(status == null ? s.statusUnknown : s.agentStatus(status),
                  style: TextStyle(
                      color: OfficePalette.agent(status), fontWeight: FontWeight.w600)),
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
            color: OfficePalette.mockFill,
            padding: const EdgeInsets.all(10),
            child: Text(s.mockBanner, style: const TextStyle(color: OfficePalette.mockText)),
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
