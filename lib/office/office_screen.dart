import 'dart:async';
import 'dart:ui' as ui;

import 'package:flame/game.dart';
import 'package:flutter/gestures.dart' show PointerScrollEvent;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show rootBundle;

import '../core/service_locator.dart';
import '../core/studio_roster.dart';
import '../services/agent_activity_hub.dart';
import 'office_characters.dart';
import 'office_crowd.dart';
import 'office_game.dart';
import 'office_layout.dart';
import 'office_palette.dart';
import 'office_snapshot.dart';
import 'office_strings.dart';

/// The office: the team sits in the rooms of the office picture and each
/// status bubble follows the real agent status from [AgentActivityHub]
/// (read-only). Pinch / wheel / buttons zoom and pan. Shows labelled sample
/// data while the hub is empty. Tap an agent for its latest task.
class OfficeScreen extends StatefulWidget {
  final AgentActivityHub? hub;
  final bool showMockWhenEmpty;

  /// "Command the team" button. The owner of the navigation (app shell) passes
  /// a callback that opens the MIMI Studio group chat with its quick-start
  /// card. Without a callback the button is not shown (no dead button).
  final VoidCallback? onCommandTeam;

  const OfficeScreen({
    super.key,
    this.hub,
    this.showMockWhenEmpty = true,
    this.onCommandTeam,
  });

  @override
  State<OfficeScreen> createState() => _OfficeScreenState();
}

class _OfficeScreenState extends State<OfficeScreen> {
  ui.Image? _background;
  OfficeCharacterPainter? _characters;

  @override
  void initState() {
    super.initState();
    loadOfficeBackground(rootBundle).then((img) {
      if (mounted && img != null) setState(() => _background = img);
    });
    ImageCharacterPainter.load(rootBundle).then((images) {
      if (mounted && images != null) {
        setState(() => _characters = ImageCharacterPainter(images));
      }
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
      // AppBar colors come from the app theme (lane C) so all tabs match.
      appBar: AppBar(title: Text(s.officeTitle)),
      // Left side: the zoom buttons sit in the bottom-right corner.
      floatingActionButtonLocation: FloatingActionButtonLocation.startFloat,
      floatingActionButton: widget.onCommandTeam == null
          ? null
          : FloatingActionButton.extended(
              key: const Key('office-command-team'),
              onPressed: widget.onCommandTeam,
              icon: const Icon(Icons.forum_outlined),
              label: Text(s.commandTeam),
            ),
      body: ListenableBuilder(
        listenable: h,
        builder: (context, _) {
          var snap = OfficeSnapshot.fromHub(h);
          if (showMockWhenEmpty &&
              snap.tasks.isEmpty &&
              h.agentStatus.isEmpty) {
            snap = OfficeSnapshot.mock();
          }
          return OfficeView(
            snapshot: snap,
            background: _background,
            characters: _characters,
          );
        },
      ),
    );
  }
}

/// Loads `office_bg.webp`. Returns null if the asset is not registered in
/// pubspec yet or cannot be decoded, so the office still opens (without the
/// picture).
Future<ui.Image?> loadOfficeBackground(AssetBundle bundle) async {
  try {
    final data = await bundle.load(OfficeLayout.backgroundAsset);
    final codec = await ui.instantiateImageCodec(data.buffer.asUint8List());
    return (await codec.getNextFrame()).image;
  } catch (_) {
    return null;
  }
}

/// Office drawing, zoom/pan gestures and tap handling for one
/// [OfficeSnapshot].
class OfficeView extends StatefulWidget {
  final OfficeSnapshot snapshot;
  final String? fontFamily;
  final List<String>? fontFamilyFallback;

  /// Tests set this to false for a fixed frame.
  final bool animate;

  /// Decoded office picture (null = plain background).
  final ui.Image? background;

  /// Character artwork; null = the code-drawn fallback.
  final OfficeCharacterPainter? characters;

  /// Tests only: draw seat anchors / clip lines / tap areas.
  final bool debugSeats;

  /// Tests only: draw obstacles, walkways and nodes.
  final bool debugPaths;

  /// Tests only: a seeded crowd advanced by hand.
  final OfficeCrowd? crowd;

  /// Zoom buttons on screen (tests turn them off for clean pictures).
  final bool showControls;

  /// Space under the zoom buttons (the screen raises it above the
  /// "command the team" button so the two never overlap).
  final double controlsBottom;

  /// Starting zoom (1 = whole picture) and picture point at the view center.
  final double initialZoom;
  final Offset? initialCenter;

  const OfficeView({
    super.key,
    required this.snapshot,
    this.fontFamily,
    this.fontFamilyFallback,
    this.animate = true,
    this.background,
    this.characters,
    this.debugSeats = false,
    this.debugPaths = false,
    this.crowd,
    this.showControls = true,
    this.controlsBottom = 8,
    this.initialZoom = 1,
    this.initialCenter,
  });

  @override
  State<OfficeView> createState() => _OfficeViewState();
}

class _OfficeViewState extends State<OfficeView> {
  OfficeGame? _game;
  late double _zoom = widget.initialZoom;
  late Offset _center =
      widget.initialCenter ??
      const Offset(OfficeLayout.imageW / 2, OfficeLayout.imageH / 2);
  Size _size = Size.zero;
  OfficeViewport? _gestureStart;
  Offset _gestureFocal = Offset.zero;
  Timer? _tipTimer;
  final Set<int> _pointers = {};

  /// Nearest agent (by where its body is right now) to a screen point, or
  /// null. Walking agents are found where they are, not at their desk.
  String? _agentAt(Offset screen) {
    final g = _game;
    if (g == null) return null;
    final p = _viewport.toImage(screen);
    String? best;
    var bestD = double.infinity;
    for (final seat in OfficeLayout.seats) {
      final a = g.crowd.actor(seat.agent);
      final w = seat.sizePx;
      final body = (a.sitting && !seat.stands)
          ? seat.sitFeet.translate(0, -w * 0.5)
          : a.pos.translate(0, -w * 0.5);
      final d = (body - p).distance;
      if (d < w * 0.7 && d < bestD) {
        best = seat.agent;
        bestD = d;
      }
    }
    if (best != null) return best;
    final hit = OfficeLayout.hitTest(
      Offset(p.dx / OfficeLayout.imageW, p.dy / OfficeLayout.imageH),
    );
    return hit?.key;
  }

  /// Shows the tip for the agent at [screen] (one at a time); null hides it
  /// after a short while.
  void _tipAt(Offset? screen) {
    final key = screen == null ? null : _agentAt(screen);
    _tipTimer?.cancel();
    if (key != null) {
      _game?.tipKey = key;
    } else {
      _tipTimer = Timer(
        const Duration(milliseconds: 2500),
        () => _game?.tipKey = null,
      );
    }
  }

  void _holdTip() {
    _tipTimer?.cancel();
    _tipTimer = Timer(
      const Duration(milliseconds: 2500),
      () => _game?.tipKey = null,
    );
  }

  @override
  void dispose() {
    _tipTimer?.cancel();
    super.dispose();
  }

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
        background: widget.background,
        characters: widget.characters ?? const CodeCharacterPainter(),
        debugSeats: widget.debugSeats,
        debugPaths: widget.debugPaths,
        crowd: widget.crowd,
      );
    } else {
      g.setData(widget.snapshot, s);
    }
  }

  @override
  void didUpdateWidget(OfficeView old) {
    super.didUpdateWidget(old);
    _game?.background = widget.background;
    _game?.characters = widget.characters ?? const CodeCharacterPainter();
    _game?.setData(widget.snapshot, OfficeStrings.of(context));
  }

  OfficeViewport get _viewport => OfficeViewport.restore(_size, _zoom, _center);

  void _apply(OfficeViewport v) {
    setState(() {
      _zoom = v.zoom;
      _center = v.center;
    });
  }

  void _zoomBy(double factor) => _apply(
    _viewport.zoomAround(
      Offset(_size.width / 2, _size.height / 2),
      _zoom * factor,
    ),
  );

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
              Row(
                children: [
                  Expanded(
                    child: Text(
                      spec.name,
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                  ),
                  if (snap.isMock)
                    Text(
                      s.mockBadge,
                      style: const TextStyle(
                        color: OfficePalette.mockBorder,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 4),
              Text(s.groupName(spec.group)),
              const SizedBox(height: 8),
              Text(
                status == null ? s.statusUnknown : s.agentStatus(status),
                style: TextStyle(
                  color: OfficePalette.agent(status),
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 12),
              if (task == null)
                Text(s.nothingYet)
              else ...[
                Text(
                  task.state == TaskState.running ? s.currentTask : s.lastTask,
                  style: Theme.of(context).textTheme.labelLarge,
                ),
                Text('${s.taskState(task.state)} · ${task.displayBrief}'),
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
            child: Text(
              s.mockBanner,
              style: const TextStyle(color: OfficePalette.mockText),
            ),
          ),
        Expanded(
          child: LayoutBuilder(
            builder: (context, c) {
              _size = c.biggest;
              _game!
                ..viewZoom = _viewport.zoom
                ..viewCenter = _viewport.center;
              return Stack(
                children: [
                  Positioned.fill(
                    child: Listener(
                      // The tip appears the moment a finger / mouse button goes
                      // down (emulators send no hover); a second finger (pinch)
                      // hides it. Does not take part in the gesture arena, so
                      // zoom, pan and tap behave as before.
                      onPointerDown: (e) {
                        _pointers.add(e.pointer);
                        if (_pointers.length == 1) {
                          _tipAt(e.localPosition);
                        } else {
                          _tipTimer?.cancel();
                          _game?.tipKey = null;
                        }
                      },
                      onPointerUp: (e) {
                        _pointers.remove(e.pointer);
                        if (_pointers.isEmpty) _holdTip();
                      },
                      onPointerCancel: (e) {
                        _pointers.remove(e.pointer);
                        if (_pointers.isEmpty) _holdTip();
                      },
                      onPointerSignal: (e) {
                        if (e is PointerScrollEvent) {
                          final f = e.scrollDelta.dy > 0 ? 0.88 : 1 / 0.88;
                          _apply(
                            _viewport.zoomAround(e.localPosition, _zoom * f),
                          );
                        }
                      },
                      child: MouseRegion(
                        // Hover only where the platform sends it (desktop /
                        // web). A touch screen uses press-and-hold below.
                        onHover: (e) => _tipAt(e.localPosition),
                        onExit: (_) => _holdTip(),
                        child: GestureDetector(
                          behavior: HitTestBehavior.opaque,
                          onLongPressStart: (d) => _tipAt(d.localPosition),
                          onLongPressMoveUpdate: (d) {
                            final k = _agentAt(d.localPosition);
                            if (k != null) {
                              _tipTimer?.cancel();
                              _game?.tipKey = k;
                            }
                          },
                          onLongPressEnd: (_) => _holdTip(),
                          onLongPressCancel: _holdTip,
                          onScaleStart: (d) {
                            _gestureStart = _viewport;
                            _gestureFocal = d.localFocalPoint;
                          },
                          onScaleUpdate: (d) {
                            final start = _gestureStart;
                            if (start == null) return;
                            _apply(
                              start
                                  .zoomAround(
                                    _gestureFocal,
                                    start.zoom * d.scale,
                                  )
                                  .panBy(d.localFocalPoint - _gestureFocal),
                            );
                          },
                          onTapUp: (d) {
                            final p = _viewport.toImage(d.localPosition);
                            final spec = OfficeLayout.hitTest(
                              Offset(
                                p.dx / OfficeLayout.imageW,
                                p.dy / OfficeLayout.imageH,
                              ),
                            );
                            if (spec != null) _openDetails(spec);
                          },
                          child: ClipRect(
                            child: RepaintBoundary(
                              child: GameWidget(game: _game!),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                  if (widget.showControls)
                    Positioned(
                      right: 8,
                      bottom: widget.controlsBottom,
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          _ZoomButton(
                            icon: Icons.add,
                            tooltip: s.zoomIn,
                            onPressed: () => _zoomBy(1.4),
                          ),
                          const SizedBox(height: 6),
                          _ZoomButton(
                            icon: Icons.remove,
                            tooltip: s.zoomOut,
                            onPressed: () => _zoomBy(1 / 1.4),
                          ),
                          const SizedBox(height: 6),
                          _ZoomButton(
                            icon: Icons.fit_screen,
                            tooltip: s.zoomFit,
                            onPressed: () => _apply(OfficeViewport.fit(_size)),
                          ),
                        ],
                      ),
                    ),
                ],
              );
            },
          ),
        ),
      ],
    );
  }
}

class _ZoomButton extends StatelessWidget {
  final IconData icon;
  final String tooltip;
  final VoidCallback onPressed;
  const _ZoomButton({
    required this.icon,
    required this.tooltip,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) => Material(
    color: OfficePalette.roomSignFill.withValues(alpha: 0.92),
    shape: const CircleBorder(
      side: BorderSide(color: OfficePalette.lightBrown2),
    ),
    child: IconButton(
      icon: Icon(icon, color: OfficePalette.darkGreen1),
      tooltip: tooltip,
      onPressed: onPressed,
    ),
  );
}
