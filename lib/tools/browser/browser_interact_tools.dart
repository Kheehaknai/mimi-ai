import 'dart:convert';
import 'dart:io';

import 'package:path_provider/path_provider.dart';
import '../../platform/browser_channel.dart';
import '../../services/log_service.dart';
import '../base_tool.dart';
import '../plugin_registry.dart';
import '../tool_registry.dart';
import 'browser_base.dart';
import '../browser_click_tool.g.dart';
import '../browser_type_tool.g.dart';
import '../browser_select_tool.g.dart';
import '../browser_fill_form_tool.g.dart';
import '../browser_evaluate_tool.g.dart';
import '../browser_screenshot_tool.g.dart';
import '../browser_hover_tool.g.dart';

class BrowserClickTool extends BrowserBaseTool {
  BrowserClickTool(super.channel);
  @override
  String get name => 'browser_click';
  @override
  String get description => browserClickToolDescription;
  @override
  Map<String, dynamic> get parameters => {
        'type': 'object',
        'properties': {
          'ref': {'type': 'string', 'description': 'Target element ref (from browser_snapshot)'},
          'cssPath': {'type': 'string', 'description': 'Optional CSS path (the cssPath field from the snapshot). Pass it as a fallback locator when a React re-render invalidates the ref'},
        },
        'required': ['ref'],
      };
  @override
  Future<String> execute(Map<String, dynamic> args) async {
    final ref = args['ref']?.toString() ?? '';
    if (ref.isEmpty) return 'Error: ref is empty';
    final cssPath = (args['cssPath'] as String? ?? '').trim();
    try {
      final r = await channel.click(ref, cssPath.isEmpty ? null : cssPath);
      if (r.startsWith('ref_not_found')) return BrowserBaseTool.friendlyError(r, 'Click');
      return r;
    } on BrowserException catch (e) {
      log.e('Browser', e.message, e.cause);
      return BrowserBaseTool.friendlyError(e.message, 'Click');
    }
  }
}

/// 在 ref 元素中输入文本。
class BrowserTypeTool extends BrowserBaseTool {
  BrowserTypeTool(super.channel);
  @override
  String get name => 'browser_type';
  @override
  String get description => browserTypeToolDescription;
  @override
  Map<String, dynamic> get parameters => {
        'type': 'object',
        'properties': {
          'ref': {'type': 'string', 'description': 'Target input ref'},
          'text': {'type': 'string', 'description': 'Text to type'},
          'cssPath': {'type': 'string', 'description': 'Optional CSS path (the cssPath field from the snapshot), used as a fallback locator when a React re-render invalidates the ref'},
        },
        'required': ['ref', 'text'],
      };
  @override
  Future<String> execute(Map<String, dynamic> args) async {
    final ref = args['ref']?.toString() ?? '';
    final text = args['text']?.toString() ?? '';
    if (ref.isEmpty) return 'Error: ref is empty';
    if (text.isEmpty) return 'Error: text is empty';
    final cssPath = (args['cssPath'] as String? ?? '').trim();
    try {
      final r = await channel.type(ref, text, cssPath.isEmpty ? null : cssPath);
      if (r.contains('ref_not_found')) return BrowserBaseTool.friendlyError(r, 'Type');
      return r;
    } on BrowserException catch (e) {
      log.e('Browser', e.message, e.cause);
      return BrowserBaseTool.friendlyError(e.message, 'Type');
    }
  }
}

/// 在 ref 的 `<select>` 元素中选择选项（按 value 或文本匹配）。
class BrowserSelectTool extends BrowserBaseTool {
  BrowserSelectTool(super.channel);
  @override
  String get name => 'browser_select';
  @override
  String get description => browserSelectToolDescription;
  @override
  Map<String, dynamic> get parameters => {
        'type': 'object',
        'properties': {
          'ref': {'type': 'string', 'description': 'Target select element ref (from browser_snapshot)'},
          'value': {'type': 'string', 'description': 'Value or display text of the option to select'},
          'cssPath': {'type': 'string', 'description': 'Optional CSS path (the cssPath field from the snapshot), used as a fallback when the ref is invalid'},
        },
        'required': ['ref', 'value'],
      };
  @override
  Future<String> execute(Map<String, dynamic> args) async {
    final ref = args['ref']?.toString() ?? '';
    if (ref.isEmpty) return 'Error: ref is empty';
    final value = args['value']?.toString() ?? '';
    if (value.isEmpty) return 'Error: value is empty';
    final cssPath = (args['cssPath'] as String? ?? '').trim();
    try {
      final r = await channel.select(ref, value, cssPath.isEmpty ? null : cssPath);
      if (r.contains('ref_not_') || r.contains('option_not_')) {
        return BrowserBaseTool.friendlyError(r, 'Select', value);
      }
      return r;
    } on BrowserException catch (e) {
      log.e('Browser', e.message, e.cause);
      return BrowserBaseTool.friendlyError(e.message, 'Select');
    }
  }
}

/// 批量填充表单。
class BrowserFillFormTool extends BrowserBaseTool {
  BrowserFillFormTool(super.channel);
  @override
  String get name => 'browser_fill_form';
  @override
  String get description => browserFillFormToolDescription;
  @override
  Map<String, dynamic> get parameters => {
        'type': 'object',
        'properties': {
          'fields': {
            'type': 'array',
            'description': 'List of form fields',
            'items': {
              'type': 'object',
              'properties': {
                'ref': {'type': 'string', 'description': 'Element ref'},
                'text': {'type': 'string', 'description': 'Text to fill in'},
              },
              'required': ['ref', 'text'],
            },
          },
        },
        'required': ['fields'],
      };
  @override
  Future<String> execute(Map<String, dynamic> args) async {
    final fieldsRaw = args['fields'];
    if (fieldsRaw is! List) return 'Error: fields must be an array';
    final fields = <Map<String, String>>[];
    for (final f in fieldsRaw) {
      if (f is Map) {
        final field = <String, String>{
          'ref': (f['ref']?.toString() ?? ''),
          'text': (f['text']?.toString() ?? ''),
        };
        final cp = (f['cssPath']?.toString() ?? '').trim();
        if (cp.isNotEmpty) field['cssPath'] = cp;
        fields.add(field);
      }
    }
    if (fields.isEmpty) return 'Error: fields is empty';
    try {
      return await channel.fillForm(fields);
    } on BrowserException catch (e) {
      log.e('Browser', e.message, e.cause);
      return 'Browser form fill failed: ${e.message}';
    }
  }
}

/// 在页面执行 JavaScript。
class BrowserEvaluateTool extends BrowserBaseTool {
  BrowserEvaluateTool(super.channel);
  @override
  bool get readOnly => true;
  @override
  String get name => 'browser_evaluate';
  @override
  String get description => browserEvaluateToolDescription;
  @override
  Map<String, dynamic> get parameters => {
        'type': 'object',
        'properties': {
          'code': {'type': 'string', 'description': 'JavaScript source code to run'},
        },
        'required': ['code'],
      };
  @override
  Future<String> execute(Map<String, dynamic> args) async {
    final code = args['code']?.toString() ?? '';
    if (code.isEmpty) return 'Error: code is empty';
    try {
      return await channel.evaluateJs(code);
    } on BrowserException catch (e) {
      log.e('Browser', e.message, e.cause);
      return 'Browser JS execution failed: ${e.message}';
    }
  }
}

/// 浏览器后退。
class BrowserScreenshotTool extends BrowserBaseTool {
  BrowserScreenshotTool(super.channel);
  @override
  bool get readOnly => true;
  @override
  String get name => 'browser_screenshot';
  @override
  String get description => browserScreenshotToolDescription;
  @override
  Map<String, dynamic> get parameters => const {
        'type': 'object',
        'properties': <String, dynamic>{},
        'required': <String>[],
      };
  @override
  Future<String> execute(Map<String, dynamic> args) async {
    try {
      String? b64;
      BrowserException? lastEx;
      for (var retry = 0; retry < 15; retry++) {
        try {
          b64 = await channel.screenshot();
          if (b64.isNotEmpty) break;
          await Future.delayed(const Duration(milliseconds: 200));
        } on BrowserException catch (e) {
          lastEx = e;
          // 截图失败通常是 WebView 尚未布局（宽高=0），等待重试。
          if (e.message.contains('宽高') || e.message.contains('布局')) {
            await Future.delayed(const Duration(milliseconds: 200));
          } else {
            rethrow;
          }
        }
      }
      if (b64 == null || b64.isEmpty) {
        final msg = lastEx?.message ?? 'empty native response';
        return 'Browser screenshot failed: $msg (the WebView may not be ready; open the browser and load a page first, then retry)';
      }
      final bytes = base64Decode(b64);
      if (bytes.isEmpty) return 'Browser screenshot failed: the decoded content is empty';
      final dir = await getApplicationDocumentsDirectory();
      final ts = DateTime.now().millisecondsSinceEpoch;
      final file = File('${dir.path}/browser_shot_$ts.png');
      await file.writeAsBytes(bytes);
      return 'Browser screenshot created\n\n![Browser screenshot](file://${file.path})';
    } on BrowserException catch (e) {
      log.e('Browser', e.message, e.cause);
      return BrowserBaseTool.friendlyError(e.message, 'Screenshot');
    } on FormatException catch (e) {
      log.e('Browser', 'Screenshot base64 decode failed', e);
      return 'Browser screenshot failed: the returned data cannot be decoded';
    } catch (e) {
      log.e('Browser', 'Browser screenshot error', e);
      return 'Browser screenshot failed: $e';
    }
  }
}

/// 读取页面纯文本（支持分页，绕过长内容被截断的问题）。
class BrowserHoverTool extends BrowserBaseTool {
  BrowserHoverTool(super.channel);
  @override
  String get name => 'browser_hover';
  @override
  String get description => browserHoverToolDescription;
  @override
  Map<String, dynamic> get parameters => {
        'type': 'object',
        'properties': {
          'ref': {'type': 'string', 'description': 'Target element ref (from browser_snapshot)'},
          'cssPath': {'type': 'string', 'description': 'Optional CSS path (the cssPath field from the snapshot)'},
        },
        'required': ['ref'],
      };
  @override
  Future<String> execute(Map<String, dynamic> args) async {
    final ref = (args['ref'] as String? ?? '').trim();
    if (ref.isEmpty) return 'Error: ref is empty';
    final cssPath = (args['cssPath'] as String? ?? '').trim();
    final sel = cssPath.isNotEmpty
        ? "document.querySelector('[data-bref=' + ${jsonEncode(ref)} + ']') || document.querySelector(${jsonEncode(cssPath)})"
        : "document.querySelector('[data-bref=' + ${jsonEncode(ref)} + ']')";
    final code = '''
(function(){
  var e = $sel;
  if (!e) return 'ref_not_found:$ref';
  e.dispatchEvent(new MouseEvent('mouseenter', {bubbles: false}));
  e.dispatchEvent(new MouseEvent('mouseover', {bubbles: true}));
  e.dispatchEvent(new MouseEvent('mousemove', {bubbles: true}));
  return 'hovered';
})()
''';
    try {
      final r = await evalText(code);
      return r.contains('ref_not_found') ? 'Hover failed: ref=$ref not found' : 'Hovered element $ref';
    } on BrowserException catch (e) {
      log.e('Browser', e.message, e.cause);
      return 'Hover failed: ${e.message}';
    }
  }
}

/// 读取 DOM 骨架树（结构概览）。
