import 'package:flutter/material.dart';

import '../core/app_router.dart';
import '../core/agent_colors.dart';
import '../core/design_tokens.dart';
import '../l10n/app_localizations.dart';
import '../widgets/responsive_scaffold.dart';
import '../office/office_screen.dart';
import '../office/task_monitor/task_monitor_screen.dart';
import 'chat_screen.dart';

/// Tabs of the main shell, in bottom-bar order.
enum MainTab { office, teamTasks, chat }

/// Tab shown when the app opens. Change this one constant to switch the
/// start page (planned: [MainTab.office] in the final polish round).
const MainTab kDefaultMainTab = MainTab.office;

/// MIMI AI home: three bottom tabs — Office, Team tasks (Task Monitor), Chat.
///
/// The Office / Task Monitor screens belong to lane D and the Chat screen is
/// the original chat page (drawer and all existing features unchanged); this
/// widget only composes them. Tabs are built lazily on first visit and then
/// kept alive, so the chat keeps its state when switching tabs.
class MainShell extends StatefulWidget {
  final MainTab initialTab;

  /// Test hooks: replace a tab's content (defaults to the real screens).
  final WidgetBuilder? officeBuilder;
  final WidgetBuilder? teamTasksBuilder;
  final WidgetBuilder? chatBuilder;

  const MainShell({
    super.key,
    this.initialTab = kDefaultMainTab,
    this.officeBuilder,
    this.teamTasksBuilder,
    this.chatBuilder,
  });

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  late MainTab _tab = widget.initialTab;
  final Set<MainTab> _visited = {};

  @override
  void initState() {
    super.initState();
    _visited.add(_tab);
  }

  Widget _content(MainTab tab) {
    if (!_visited.contains(tab)) return const SizedBox.shrink();
    final page = switch (tab) {
      MainTab.office =>
        widget.officeBuilder?.call(context) ??
            OfficeScreen(
              onCommandTeam: () => AppRouter.toStudioGroupChat(context),
            ),
      MainTab.teamTasks =>
        widget.teamTasksBuilder?.call(context) ?? const TaskMonitorScreen(),
      MainTab.chat => widget.chatBuilder?.call(context) ?? const ChatScreen(),
    };
    // Wide screens: chat and team tasks keep a readable width; the Office
    // fills the frame (its picture fits it by itself).
    return ResponsiveContent(limit: tab != MainTab.office, child: page);
  }

  @override
  Widget build(BuildContext context) {
    final nc = AgentColors.of(context);
    final keyboardOpen = MediaQuery.viewInsetsOf(context).bottom > 0;
    final l = AppLocalizations.of(context);
    return ResponsiveScaffold(
      backgroundColor: nc.background,
      destinations: [
        for (final (tab, icon, active, label) in _navItems(l))
          ResponsiveDestination(
            key: ValueKey('tab_${tab.name}'),
            icon: icon,
            selectedIcon: active,
            label: label,
          ),
      ],
      selectedIndex: _tab.index,
      onSelected: _select,
      body: IndexedStack(
        index: _tab.index,
        children: [for (final t in MainTab.values) _content(t)],
      ),
      // Phones: the bar is hidden while typing so it never floats above the
      // keyboard.
      compactBottomBar: keyboardOpen
          ? null
          : MainShellNavBar(current: _tab, onSelected: (t) => _select(t.index)),
    );
  }

  void _select(int i) => setState(() {
    _tab = MainTab.values[i];
    _visited.add(_tab);
  });
}

List<(MainTab, IconData, IconData, String)> _navItems(AppLocalizations l) => [
  (MainTab.office, Icons.home_outlined, Icons.home, l.tabOffice),
  (
    MainTab.teamTasks,
    Icons.event_available_outlined,
    Icons.event_available,
    l.tabTeamTasks,
  ),
  (MainTab.chat, Icons.chat_bubble_outline, Icons.chat_bubble, l.tabChat),
];

/// Cream, rounded bottom bar with a green underline on the selected tab
/// (follows the project owner's mock-up).
class MainShellNavBar extends StatelessWidget {
  final MainTab current;
  final ValueChanged<MainTab> onSelected;

  const MainShellNavBar({
    super.key,
    required this.current,
    required this.onSelected,
  });

  @override
  Widget build(BuildContext context) {
    final nc = AgentColors.of(context);
    final l = AppLocalizations.of(context);
    final items = _navItems(l);
    return Material(
      color: nc.surface,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: const BorderRadius.vertical(
          top: Radius.circular(RadiusToken.lg),
        ),
        side: BorderSide(color: nc.divider, width: 0.5),
      ),
      child: SafeArea(
        top: false,
        child: SizedBox(
          height: 64,
          child: Row(
            children: [
              for (final (tab, icon, activeIcon, label) in items)
                Expanded(
                  child: _NavItem(
                    key: ValueKey('tab_${tab.name}'),
                    icon: tab == current ? activeIcon : icon,
                    label: label,
                    selected: tab == current,
                    onTap: () => onSelected(tab),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _NavItem({
    super.key,
    required this.icon,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final nc = AgentColors.of(context);
    final color = selected ? nc.primary : nc.textSecondary;
    return Semantics(
      button: true,
      selected: selected,
      label: label,
      child: InkWell(
        onTap: onTap,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 26, color: color),
            const SizedBox(height: 2),
            Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 13,
                fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                color: color,
              ),
            ),
            const SizedBox(height: 4),
            AnimatedContainer(
              duration: const Duration(milliseconds: 180),
              height: 3,
              width: selected ? 56 : 0,
              decoration: BoxDecoration(
                color: nc.primary,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
