import 'package:flutter/material.dart';
import '../l10n/locale_controller.dart';
import '../core/agent_colors.dart';
import 'package:personal_agent_app/core/design_tokens.dart';
import 'common_widgets.dart';
import '../services/chat_storage.dart';
import '../core/service_locator.dart';
import '../services/note_storage.dart';
import 'state_placeholder.dart';

class SearchPage extends StatefulWidget {
  const SearchPage({super.key});

  @override
  State<SearchPage> createState() => _SearchPageState();
}

class _SearchPageState extends State<SearchPage> {
  final _ctrl = TextEditingController();
  final _focus = FocusNode();
  List<_SearchResult> _results = [];
  bool _loaded = false;

  @override
  void initState() {
    super.initState();
    _focus.requestFocus();
  }

  @override
  void dispose() {
    _ctrl.dispose();
    _focus.dispose();
    super.dispose();
  }

  Future<void> _search(String query) async {
    if (query.trim().isEmpty) {
      setState(() => _results = []);
      return;
    }
    final q = query.toLowerCase();
    final results = <_SearchResult>[];

    final sessions = await getIt<ChatStorage>().loadAll();
    for (final s in sessions) {
      if (s.title.toLowerCase().contains(q)) {
        results.add(
          _SearchResult(
            type: currentL10n().searchTypeChat,
            title: s.title,
            subtitle: currentL10n().searchMessageCount(s.messageCount),
            icon: Icons.chat_bubble_outline,
          ),
        );
      }
    }

    final notes = await getIt<NoteStorage>().loadAll();
    for (final n in notes) {
      if (n.title.toLowerCase().contains(q) ||
          n.content.toLowerCase().contains(q)) {
        results.add(
          _SearchResult(
            type: currentL10n().searchTypeNote,
            title: n.title,
            subtitle: n.summary,
            icon: Icons.note,
          ),
        );
      }
    }

    setState(() {
      _results = results;
      _loaded = true;
    });
  }

  @override
  Widget build(BuildContext context) {
    final nc = AgentColors.of(context);

    return Scaffold(
      backgroundColor: nc.background,
      appBar: AppTopBar(
        leading: IconButton(
          icon: Icon(Icons.arrow_back_ios_new, color: nc.textPrimary, size: 22),
          onPressed: () => Navigator.pop(context),
          tooltip: currentL10n().commonBack,
        ),
        centerTitle: false,
        titleWidget: TextField(
          controller: _ctrl,
          focusNode: _focus,
          style: TextStyle(fontSize: 16, color: nc.textPrimary),
          decoration: InputDecoration(
            hintText: currentL10n().searchHint,
            hintStyle: TextStyle(
              color: nc.textSecondary.withValues(alpha: 0.5),
            ),
            border: InputBorder.none,
          ),
          onChanged: _search,
        ),
      ),
      body: _ctrl.text.isEmpty
          ? StatePlaceholder.empty(
              icon: Icons.search,
              title: currentL10n().searchEmptyTitle,
              subtitle: currentL10n().searchEmptySubtitle,
            )
          : _results.isEmpty
          ? StatePlaceholder(
              loading: !_loaded,
              icon: !_loaded ? null : const Icon(Icons.search, size: 48),
              title: _loaded ? currentL10n().searchNoResults : currentL10n().searchSearching,
            )
          : ListView.builder(
              physics: const ClampingScrollPhysics(),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              itemCount: _results.length,
              itemBuilder: (_, i) {
                final r = _results[i];
                return Container(
                  margin: const EdgeInsets.only(bottom: 8),
                  child: Material(
                    color: Colors.transparent,
                    child: PressableScale(
                      onTap: () => Navigator.pop(context, r),
                      child: Container(
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: nc.surface,
                          borderRadius: BorderRadius.circular(RadiusToken.md),
                        ),
                        child: Row(
                          children: [
                            Container(
                              width: 36,
                              height: 36,
                              decoration: BoxDecoration(
                                color: nc.primarySurface,
                                borderRadius: BorderRadius.circular(RadiusToken.md),
                              ),
                              child: Icon(
                                r.icon,
                                size: 18,
                                color: nc.textPrimary,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 6,
                                          vertical: 2,
                                        ),
                                        decoration: BoxDecoration(
                                          color: nc.primarySurface,
                                          borderRadius: BorderRadius.circular(
                                            RadiusToken.xxs,
                                          ),
                                        ),
                                        child: Text(
                                          r.type,
                                          style: TextStyle(
                                            fontSize: 10,
                                            color: nc.textSecondary,
                                          ),
                                        ),
                                      ),
                                      const SizedBox(width: 6),
                                      Expanded(
                                        child: Text(
                                          r.title,
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: TextStyle(
                                            fontSize: 15,
                                            fontWeight: FontWeight.w500,
                                            color: nc.textPrimary,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                  if (r.subtitle.isNotEmpty) ...[
                                    const SizedBox(height: 4),
                                    Text(
                                      r.subtitle,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(
                                        fontSize: 12,
                                        color: nc.textSecondary,
                                      ),
                                    ),
                                  ],
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
    );
  }
}

class _SearchResult {
  final String type;
  final String title;
  final String subtitle;
  final IconData icon;
  const _SearchResult({
    required this.type,
    required this.title,
    required this.subtitle,
    required this.icon,
  });
}
