import 'dart:convert';
import 'dart:io';
import 'package:flutter/services.dart';
import '../core/app_config.dart';
import 'package:path_provider/path_provider.dart';
import '../services/chat_storage.dart';
import '../models/chat_session.dart';
import '../core/service_locator.dart';
import '../services/note_storage.dart';
import 'log_service.dart';
import '../l10n/locale_controller.dart';

class ExportService {
  ExportService();

  /// 原生分享通道（与 NoteExportService 共用同一 MethodChannel）。
  static const MethodChannel _shareChannel =
      MethodChannel('com.example/share_file');

  /// 调起系统分享面板发送任意文件（日志 .md、文本等）。
  ///
  /// [mimeType] 用 'text/markdown' 分享日志报告，系统选择器可转发到微信/文件管理器等。
  Future<void> shareFileByPath(
      String path, String mimeType, String title) async {
    try {
      await _shareChannel.invokeMethod('shareFile', {
        'path': path,
        'mimeType': mimeType,
        'title': title,
      });
    } catch (e) {
      log.e('ExportService', 'Failed to share file: $e');
    }
  }

  Future<String> exportChatAsText(String sessionId) async {
    // 加载完整消息体（full: true 忽略内存窗口）
    final session =
        await getIt<ChatStorage>().loadSession(sessionId, full: true);
    if (session == null || session.messages.isEmpty) return '';

    final buf = StringBuffer();
    buf.writeln(currentL10n().exportChatTitle(AppConfig.appName));
    buf.writeln(currentL10n().exportSession(session.title));
    buf.writeln(currentL10n().exportTime('${session.updatedAt}'));
    buf.writeln('========================\n');

    for (final msg in session.messages) {
      final role = msg.isUser ? currentL10n().exportRoleUser : AppConfig.appName;
      buf.writeln('[$role]');
      buf.writeln(msg.text);
      buf.writeln('');
    }

    return buf.toString();
  }

  Future<String> exportAllChatsAsJson() async {
    final metas = await getIt<ChatStorage>().loadAll();
    final full = <ChatSession>[];
    for (final m in metas) {
      final s =
          await getIt<ChatStorage>().loadSession(m.id, full: true);
      if (s != null) full.add(s);
    }
    final data = full.map((s) => s.toJson()).toList();
    return const JsonEncoder.withIndent('  ').convert(data);
  }

  Future<String> exportNotesAsText() async {
    final notes = await getIt<NoteStorage>().loadAll();
    final buf = StringBuffer();
    buf.writeln(currentL10n().exportNotesTitle(AppConfig.appName));
    buf.writeln(currentL10n().exportExportedAt('${DateTime.now()}'));
    buf.writeln('${currentL10n().exportNotesCount(notes.length)}\n');

    for (final note in notes) {
      buf.writeln('--- ${note.title} ---');
      buf.writeln(currentL10n().exportCreated('${note.createdAt}'));
      buf.writeln(currentL10n().exportUpdated('${note.updatedAt}'));
      buf.writeln(note.content);
      buf.writeln('');
    }

    return buf.toString();
  }

  Future<String> exportNotesAsJson() async {
    final notes = await getIt<NoteStorage>().loadAll();
    final data = notes.map((n) => n.toJson()).toList();
    return const JsonEncoder.withIndent('  ').convert(data);
  }

  Future<void> shareText(String text, String filename) async {
    final dir = await getTemporaryDirectory();
    final file = File('${dir.path}/$filename');
    await file.writeAsString(text);
    try {
      await const MethodChannel('com.example/share_file').invokeMethod(
        'shareFile',
        {'path': file.path, 'mimeType': 'text/plain', 'title': currentL10n().exportShareTitle(AppConfig.appName)},
      );
    } catch (e) {
      log.e('ExportService', 'Failed to share file: $e');
    }
  }
}
