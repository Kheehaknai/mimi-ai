import 'package:flutter/material.dart';
import '../l10n/locale_controller.dart';
import 'package:flutter_markdown/flutter_markdown.dart';
import '../core/agent_colors.dart';
import 'common_widgets.dart';
import '../core/service_locator.dart';
import '../services/context_doc_service.dart';

/// Markdown 身份文档查看页。
class ContextDocViewerPage extends StatefulWidget {
  final ContextDoc doc;

  const ContextDocViewerPage({super.key, required this.doc});

  @override
  State<ContextDocViewerPage> createState() => _ContextDocViewerPageState();

  static String titleFor(ContextDoc doc) {
    return switch (doc) {
      ContextDoc.soul => currentL10n().ctxDocSoul,
      ContextDoc.user => currentL10n().ctxDocUser,
      ContextDoc.agent => currentL10n().ctxDocAgent,
      ContextDoc.memory => currentL10n().ctxDocMemory,
      ContextDoc.knowledge => currentL10n().ctxDocKnowledge,
    };
  }

  static IconData iconFor(ContextDoc doc) {
    return switch (doc) {
      ContextDoc.soul => Icons.psychology,
      ContextDoc.user => Icons.person,
      ContextDoc.agent => Icons.lightbulb,
      ContextDoc.memory => Icons.bookmark_border,
      ContextDoc.knowledge => Icons.menu_book,
    };
  }

  static String subtitleFor(ContextDoc doc) {
    return switch (doc) {
      ContextDoc.soul => currentL10n().ctxDocSoulDesc,
      ContextDoc.user => currentL10n().ctxDocUserDesc,
      ContextDoc.agent => currentL10n().ctxDocAgentDesc,
      ContextDoc.memory => currentL10n().ctxDocMemoryDesc,
      ContextDoc.knowledge => currentL10n().ctxDocKnowledgeDesc,
    };
  }
}

class _ContextDocViewerPageState extends State<ContextDocViewerPage> {
  // future 只在 initState 创建一次，避免父级重建（含主题切换）时重复发起磁盘读取。
  late final Future<String> _future;

  @override
  void initState() {
    super.initState();
    _future = getIt<ContextDocService>().read(widget.doc);
  }

  @override
  Widget build(BuildContext context) {
    final colors = AgentColors.of(context);
    return Scaffold(
      backgroundColor: colors.background,
      appBar: AppTopBar(
        leading: IconButton(
          icon: Icon(Icons.arrow_back_ios_new, color: colors.textPrimary, size: 22),
          onPressed: () => Navigator.of(context).pop(),
          tooltip: currentL10n().commonBack,
        ),
        title: ContextDocViewerPage.titleFor(widget.doc),
      ),
      body: FutureBuilder<String>(
        future: _future,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return Center(
              child: CircularProgressIndicator(
                strokeWidth: 2,
                color: colors.textSecondary,
              ),
            );
          }
          final content = snapshot.data ?? '';
          return Markdown(
            data: content,
            selectable: true,
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
            styleSheet: MarkdownStyleSheet.fromTheme(Theme.of(context))
                .copyWith(
                  h1: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.w700,
                    color: colors.textPrimary,
                  ),
                  h2: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w600,
                    color: colors.textPrimary,
                  ),
                  h3: TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w600,
                    color: colors.textPrimary,
                  ),
                  p: TextStyle(
                    fontSize: 15,
                    height: 1.6,
                    color: colors.textPrimary,
                  ),
                  listBullet: TextStyle(
                    fontSize: 15,
                    color: colors.textPrimary,
                  ),
                  blockquote: TextStyle(
                    fontSize: 15,
                    color: colors.textSecondary,
                    fontStyle: FontStyle.italic,
                  ),
                  blockquoteDecoration: BoxDecoration(
                    border: Border(
                      left: BorderSide(color: colors.divider, width: 3),
                    ),
                  ),
                ),
          );
        },
      ),
    );
  }
}
