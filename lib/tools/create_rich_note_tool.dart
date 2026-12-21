import '../models/note.dart';
import '../services/crypto_util.dart';
import '../core/service_locator.dart';
import '../services/note_storage.dart';
import 'agnes_image_tool.dart';
import 'base_tool.dart';
import 'create_rich_note_tool.g.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';

/// 一步生成图文笔记：内部自动生图 → 拼接 Markdown → 保存。
///
/// 避免 AI 先调 generate_image 再调 save_note 的两步断裂问题。
class CreateRichNoteTool extends AgentTool {
  @override
  String get name => 'create_rich_note';

  @override
  bool get readOnly => false;

  @override
  String get description => createRichNoteToolDescription;

  @override
  Map<String, dynamic> get parameters => {
    'type': 'object',
    'properties': {
      'title': {'type': 'string', 'description': 'Note title, a short summary of the topic'},
      'content': {
        'type': 'string',
        'description':
            'Note body, Markdown supported. '
            'To place images, insert placeholders such as {{IMAGE_0}}, {{IMAGE_1}}, '
            'and the tool replaces them in the order of image_descriptions.',
      },
      'image_descriptions': {
        'type': 'array',
        'items': {'type': 'string'},
        'description':
            'List of image descriptions to generate; each item is a concise English image prompt (e.g. "A serene mountain landscape at sunset, digital art")',
      },
    },
    'required': ['title', 'content'],
  };

  AgnesImageTool? _imageTool;

  AgnesImageTool _getImageTool() {
    if (_imageTool != null) return _imageTool!;
    final key = CryptoUtil.decrypt(dotenv.env['AGNES_API_KEY'] ?? '');
    _imageTool = AgnesImageTool(apiKey: key);
    return _imageTool!;
  }

  @override
  Future<String> execute(Map<String, dynamic> args) async {
    final title = args['title'] as String? ?? 'Untitled note';
    var content = args['content'] as String? ?? '';
    final descriptions =
        (args['image_descriptions'] as List?)?.cast<String>() ?? [];

    final imageUrls = <String>[];
    final failedImages = <int>[];

    // 逐张生图
    for (var i = 0; i < descriptions.length; i++) {
      final desc = descriptions[i];
      try {
        final result = await _getImageTool().execute({'prompt': desc});
        final url = _extractFileUrl(result);
        if (url != null) {
          imageUrls.add(url);
        } else {
          failedImages.add(i + 1);
        }
      } catch (_) {
        failedImages.add(i + 1);
      }
    }

    // 拼接 Markdown：先按占位符替换，剩余图片追加末尾
    var finalContent = content;
    final unusedUrls = <String>[];
    for (var i = 0; i < imageUrls.length; i++) {
      final placeholder = '{{IMAGE_$i}}';
      if (finalContent.contains(placeholder)) {
        finalContent = finalContent.replaceFirst(
          placeholder,
          '\n\n![image](${imageUrls[i]})\n\n',
        );
      } else {
        unusedUrls.add(imageUrls[i]);
      }
    }

    final buf = StringBuffer(finalContent);
    if (unusedUrls.isNotEmpty) {
      for (final url in unusedUrls) {
        buf.writeln('\n\n![image]($url)');
      }
    }

    // 保存笔记
    final note = Note(
      id: await getIt<NoteStorage>().nextId(),
      title: title,
      content: buf.toString(),
    );
    await getIt<NoteStorage>().add(note);

    // 结果反馈
    final status = StringBuffer();
    status.writeln('Note "$title" saved');
    if (imageUrls.isNotEmpty) {
      status.writeln('Generated ${imageUrls.length} images');
    }
    if (failedImages.isNotEmpty) {
      status.writeln('Image(s) ${failedImages.join(', ')} failed to generate; the remaining images were embedded normally');
    }
    if (imageUrls.isEmpty && failedImages.isEmpty) {
      status.writeln('(no images)');
    }

    return status.toString().trim();
  }

  /// 从 AgnesImageTool 返回结果中提取 file:// URL
  String? _extractFileUrl(String result) {
    // 返回格式类似 "图片生成成功！\n图片 URL: file:///data/.../xxx.png"
    final match = RegExp(r'file://[^\s\n]+').firstMatch(result);
    return match?.group(0);
  }
}
