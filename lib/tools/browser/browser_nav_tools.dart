import 'dart:convert';
import 'dart:io';

import 'package:path_provider/path_provider.dart';
import '../../platform/browser_channel.dart';
import '../../services/log_service.dart';
import '../base_tool.dart';
import '../plugin_registry.dart';
import '../tool_registry.dart';
import 'browser_base.dart';
import '../browser_goto_tool.g.dart';
import '../browser_back_tool.g.dart';
import '../browser_close_tool.g.dart';
import '../browser_scroll_tool.g.dart';
import '../browser_wait_tool.g.dart';

class BrowserGotoTool extends BrowserBaseTool {
  BrowserGotoTool(super.channel);
  @override
  String get name => 'browser_goto';
  @override
  String get description => browserGotoToolDescription;
  @override
  Map<String, dynamic> get parameters => {
        'type': 'object',
        'properties': {
          'url': {'type': 'string', 'description': 'Target URL to open, e.g. https://www.example.com'},
        },
        'required': ['url'],
      };
  @override
  Future<String> execute(Map<String, dynamic> args) async {
    final url = (args['url'] as String?)?.trim() ?? '';
    if (url.isEmpty) return 'Error: url is empty';
    try {
      await channel.loadUrl(url);
      return 'Navigated to $url';
    } on BrowserException catch (e) {
      log.e('Browser', e.message, e.cause);
      return 'Browser navigation failed: ${e.message}';
    }
  }
}

/// 获取当前页面可交互元素快照（带 ref，对齐 Playwright）。
class BrowserBackTool extends BrowserBaseTool {
  BrowserBackTool(super.channel);
  @override
  String get name => 'browser_back';
  @override
  String get description => browserBackToolDescription;
  @override
  Map<String, dynamic> get parameters => const {
        'type': 'object',
        'properties': <String, dynamic>{},
        'required': <String>[],
      };
  @override
  Future<String> execute(Map<String, dynamic> args) async {
    try {
      await channel.back();
      return 'Went back';
    } on BrowserException catch (e) {
      log.e('Browser', e.message, e.cause);
      return 'Browser back failed: ${e.message}';
    }
  }
}

/// 关闭浏览器当前页面。
class BrowserCloseTool extends BrowserBaseTool {
  BrowserCloseTool(super.channel);
  @override
  String get name => 'browser_close';
  @override
  String get description => browserCloseToolDescription;
  @override
  Map<String, dynamic> get parameters => const {
        'type': 'object',
        'properties': <String, dynamic>{},
        'required': <String>[],
      };
  @override
  Future<String> execute(Map<String, dynamic> args) async {
    try {
      await channel.close();
      return 'Browser page closed';
    } on BrowserException catch (e) {
      log.e('Browser', e.message, e.cause);
      return 'Browser close failed: ${e.message}';
    }
  }
}

/// 浏览器截图工具：截取当前 WebView 可视区域并生成图片发到对话里。
///
/// 链路：原生截图（PNG base64）→ Dart 解码存盘 →
/// 返回 `![浏览器截图](file://...)` 的 markdown。该返回串会被
/// [ai_service_base] 的 browser_screenshot 分支包成 [ToolMediaEvent] 推给
/// [ChatController]，由 inline_content 以 `Image.file` 渲染到对话气泡中，
/// 大模型也能在同一消息里「看到」这张截图（与其余工具结果一致）。
class BrowserScrollTool extends BrowserBaseTool {
  BrowserScrollTool(super.channel);
  @override
  bool get readOnly => true;
  @override
  String get name => 'browser_scroll';
  @override
  String get description => browserScrollToolDescription;
  @override
  Map<String, dynamic> get parameters => {
        'type': 'object',
        'properties': {
          'delta_x': {'type': 'integer', 'description': 'Horizontal scroll pixels, default 0'},
          'delta_y': {'type': 'integer', 'description': 'Vertical scroll pixels, default 300 (negative scrolls up)'},
        },
        'required': <String>[],
      };
  @override
  Future<String> execute(Map<String, dynamic> args) async {
    final dx = (args['delta_x'] as num?)?.toInt() ?? 0;
    final dy = (args['delta_y'] as num?)?.toInt() ?? 300;
    final code = '''
(function(){
  window.scrollBy($dx, $dy);
  return JSON.stringify({
    scrollY: window.scrollY,
    scrollHeight: document.documentElement.scrollHeight,
    innerHeight: window.innerHeight
  });
})()
''';
    try {
      final data = await evalJson(code);
      if (data is! Map) return 'Scroll done';
      final y = (data['scrollY'] as num? ?? 0).toInt();
      final h = (data['scrollHeight'] as num? ?? 0).toInt();
      final vh = (data['innerHeight'] as num? ?? 0).toInt();
      final atBottom = y + vh >= h;
      return 'Scrolled (delta $dx,$dy) → position $y / total height $h (${atBottom ? 'at the bottom' : 'can scroll down further'})';
    } on BrowserException catch (e) {
      log.e('Browser', e.message, e.cause);
      return 'Scroll failed: ${e.message}';
    }
  }
}

/// 等待页面加载或元素出现。
class BrowserWaitTool extends BrowserBaseTool {
  BrowserWaitTool(super.channel);
  @override
  bool get readOnly => true;
  @override
  String get name => 'browser_wait';
  @override
  String get description => browserWaitToolDescription;
  @override
  Map<String, dynamic> get parameters => {
        'type': 'object',
        'properties': {
          'ms': {'type': 'integer', 'description': 'Wait time in milliseconds, default 1000; 3000-5000 is recommended in dom_stable mode'},
          'selector': {
            'type': 'string',
            'description': 'Optional CSS selector; if given, poll until the element appears',
          },
          'ref': {
            'type': 'string',
            'description': 'Optional element ref from the last browser_snapshot; if given, poll until the element appears (same as selector=data-bref=ref)',
          },
          'dom_stable': {
            'type': 'boolean',
            'description': 'Optional; set to true to poll until the DOM is stable (the HTML length of the body stays the same). Use it for React/Vue SPA pages waiting for client-side rendering to finish.',
          },
        },
        'required': <String>[],
      };
  @override
  Future<String> execute(Map<String, dynamic> args) async {
    final ms = (args['ms'] as num?)?.toInt() ?? 1000;
    var selector = (args['selector'] as String? ?? '').trim();
    final ref = (args['ref'] as String? ?? '').trim();
    final domStable = args['dom_stable'] as bool? ?? false;
    // ref 优先级高于 selector：用 data-bref 属性查找（与 browser_click/type 一致）
    if (ref.isNotEmpty && selector.isEmpty) {
      selector = '[data-bref="$ref"]';
    }
    try {
      if (domStable) {
        final deadline = DateTime.now().add(Duration(milliseconds: ms));
        int last = -1;
        while (DateTime.now().isBefore(deadline)) {
          final lenStr = await evalText('document.body.innerHTML.length');
          final len = int.tryParse(lenStr.trim()) ?? 0;
          if (len > 0 && len == last) {
            return 'DOM is stable (HTML length $len, page loaded)';
          }
          last = len;
          await Future.delayed(const Duration(milliseconds: 200));
        }
        return 'Wait timed out (${ms}ms): the DOM is not stable, possibly a dynamic page that keeps rendering';
      }
      if (selector.isNotEmpty) {
        final deadline = DateTime.now().add(Duration(milliseconds: ms));
        while (DateTime.now().isBefore(deadline)) {
          final found = await evalText(
            'document.querySelectorAll(${jsonEncode(selector)}).length',
          );
          if (found.trim() != '0' && found.trim().isNotEmpty) {
            return 'Waited: element appeared $selector';
          }
          await Future.delayed(const Duration(milliseconds: 200));
        }
        return 'Wait timed out (${ms}ms): $selector did not appear';
      }
      await Future.delayed(Duration(milliseconds: ms));
      return 'Waited ${ms}ms';
    } on BrowserException catch (e) {
      log.e('Browser', e.message, e.cause);
      return 'Wait failed: ${e.message}';
    }
  }
}

/// 统一搜索入口。
