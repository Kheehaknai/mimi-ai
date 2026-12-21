import '../models/note.dart';
import '../core/service_locator.dart';
import '../services/note_storage.dart';
import 'base_tool.dart';
import 'save_note_tool.g.dart';

class SaveNoteTool extends AgentTool {
  @override
  String get name => 'save_note';
  @override
  bool get readOnly => false;

  @override
  String get description => saveNoteToolDescription;

  @override
  Map<String, dynamic> get parameters => {
    'type': 'object',
    'properties': {
      'title': {'type': 'string', 'description': 'Note title, a short summary of the topic'},
      'content': {'type': 'string', 'description': 'Note body, Markdown supported'},
      'images': {
        'type': 'array',
        'items': {'type': 'string'},
        'description':
            'List of image file paths (file:// format) returned by the generate_image tool. Inserted into the content in order',
      },
    },
    'required': ['title', 'content'],
  };

  @override
  Future<String> execute(Map<String, dynamic> args) async {
    final title = args['title'] as String? ?? 'Untitled note';
    var content = args['content'] as String? ?? '';
    final images = (args['images'] as List?)?.cast<String>() ?? [];

    if (images.isNotEmpty) {
      final buf = StringBuffer(content);
      for (final img in images) {
        final path = img.startsWith('file://') ? img : 'file://$img';
        buf.writeln('\n\n![image]($path)');
      }
      content = buf.toString();
    }

    final note = Note(
      id: await getIt<NoteStorage>().nextId(),
      title: title,
      content: content,
    );

    await getIt<NoteStorage>().add(note);
    return 'Note saved: "$title"${images.isNotEmpty ? ' (with ${images.length} images)' : ''}';
  }
}
