import 'package:flutter/material.dart';

import '../core/agent_colors.dart';

/// Width classes (dp). Below [compactMax] the app looks exactly as on a phone.
class ScreenBreakpoints {
  ScreenBreakpoints._();

  /// Phones: width < 600 → bottom bar (unchanged layout).
  static const double compactMax = 600;

  /// Small tablets / unfolded foldables: 600 ≤ width ≤ 840 → side rail.
  static const double mediumMax = 840;

  /// Reading width for chat / team tasks on wide screens.
  static const double contentMaxWidth = 720;
}

enum ScreenClass { compact, medium, expanded }

ScreenClass screenClassOf(double width) {
  if (width < ScreenBreakpoints.compactMax) return ScreenClass.compact;
  if (width <= ScreenBreakpoints.mediumMax) return ScreenClass.medium;
  return ScreenClass.expanded;
}

/// One navigation target (same icons and labels as the bottom bar).
class ResponsiveDestination {
  final Key? key;
  final IconData icon;
  final IconData selectedIcon;
  final String label;
  const ResponsiveDestination({
    this.key,
    required this.icon,
    required this.selectedIcon,
    required this.label,
  });
}

/// Page frame that switches its navigation by width:
///  * < 600 dp  → [compactBottomBar] under the body (identical to before)
///  * ≥ 600 dp  → a [NavigationRail] on the side instead of the bottom bar
///
/// The body is kept in the same widget position (a GlobalKey) when the width
/// crosses a breakpoint (rotation, folding / unfolding), so tab state such as
/// an open chat is not lost.
class ResponsiveScaffold extends StatefulWidget {
  final Color? backgroundColor;
  final Widget body;
  final List<ResponsiveDestination> destinations;
  final int selectedIndex;
  final ValueChanged<int> onSelected;

  /// The existing bottom bar for phones; null hides it (e.g. while typing).
  final Widget? compactBottomBar;

  const ResponsiveScaffold({
    super.key,
    this.backgroundColor,
    required this.body,
    required this.destinations,
    required this.selectedIndex,
    required this.onSelected,
    required this.compactBottomBar,
  });

  @override
  State<ResponsiveScaffold> createState() => _ResponsiveScaffoldState();
}

class _ResponsiveScaffoldState extends State<ResponsiveScaffold> {
  final GlobalKey _bodyKey = GlobalKey(debugLabel: 'responsive-body');

  @override
  Widget build(BuildContext context) {
    final body = KeyedSubtree(key: _bodyKey, child: widget.body);
    return LayoutBuilder(
      builder: (context, c) {
        if (screenClassOf(c.maxWidth) == ScreenClass.compact) {
          return Scaffold(
            backgroundColor: widget.backgroundColor,
            // Inner screens (chat) resize for the keyboard themselves.
            resizeToAvoidBottomInset: false,
            body: body,
            bottomNavigationBar: widget.compactBottomBar,
          );
        }
        final nc = AgentColors.of(context);
        return Scaffold(
          backgroundColor: widget.backgroundColor,
          resizeToAvoidBottomInset: false,
          body: SafeArea(
            bottom: false,
            child: Row(
              children: [
                NavigationRail(
                  key: const ValueKey('responsive_rail'),
                  backgroundColor: nc.surface,
                  selectedIndex: widget.selectedIndex,
                  onDestinationSelected: widget.onSelected,
                  labelType: NavigationRailLabelType.all,
                  indicatorColor: nc.primary.withValues(alpha: 0.14),
                  selectedIconTheme: IconThemeData(color: nc.primary),
                  unselectedIconTheme: IconThemeData(color: nc.textSecondary),
                  selectedLabelTextStyle: TextStyle(
                    color: nc.primary,
                    fontWeight: FontWeight.w700,
                  ),
                  unselectedLabelTextStyle: TextStyle(color: nc.textSecondary),
                  destinations: [
                    for (final d in widget.destinations)
                      NavigationRailDestination(
                        icon: KeyedSubtree(key: d.key, child: Icon(d.icon)),
                        selectedIcon: Icon(d.selectedIcon),
                        label: Text(d.label),
                      ),
                  ],
                ),
                VerticalDivider(width: 1, thickness: 0.5, color: nc.divider),
                Expanded(child: body),
              ],
            ),
          ),
        );
      },
    );
  }
}

/// Centers [child] and limits its reading width on wide screens (> 840 dp).
/// The structure is the same at every width, so the child keeps its state when
/// the window is resized or a foldable opens.
class ResponsiveContent extends StatelessWidget {
  final Widget child;

  /// False for pages that should fill the frame (the Office).
  final bool limit;

  const ResponsiveContent({super.key, required this.child, this.limit = true});

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, c) {
        final wide = limit && c.maxWidth > ScreenBreakpoints.mediumMax;
        // Same structure at every width. Explicit sizes keep the child's
        // constraints tight, exactly as without this wrapper on a phone.
        return Align(
          alignment: Alignment.topCenter,
          child: SizedBox(
            width: wide ? ScreenBreakpoints.contentMaxWidth : c.maxWidth,
            height: c.hasBoundedHeight ? c.maxHeight : null,
            child: child,
          ),
        );
      },
    );
  }
}
