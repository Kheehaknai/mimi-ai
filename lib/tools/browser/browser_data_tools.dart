import 'dart:convert';
import 'dart:io';

import 'package:path_provider/path_provider.dart';
import '../../platform/browser_channel.dart';
import '../../services/log_service.dart';
import '../base_tool.dart';
import '../plugin_registry.dart';
import '../tool_registry.dart';
import 'browser_base.dart';
import '../browser_snapshot_tool.g.dart';
import '../browser_get_text_tool.g.dart';
import '../browser_get_readable_tool.g.dart';
import '../browser_get_page_info_tool.g.dart';
import '../browser_find_elements_tool.g.dart';
import '../browser_search_tool.g.dart';
import '../browser_set_user_agent_tool.g.dart';
import '../browser_set_viewport_tool.g.dart';
import '../browser_get_cookies_tool.g.dart';
import '../browser_set_cookies_tool.g.dart';
import '../browser_get_backbone_tool.g.dart';
import '../browser_scroll_and_collect_tool.g.dart';

class BrowserSnapshotTool extends BrowserBaseTool {
  BrowserSnapshotTool(super.channel);
  @override
  bool get readOnly => true;
  @override
  String get name => 'browser_snapshot';
  @override
  String get description => browserSnapshotToolDescription;
  @override
  Map<String, dynamic> get parameters => const {
        'type': 'object',
        'properties': <String, dynamic>{},
        'required': <String>[],
      };
  @override
  Future<String> execute(Map<String, dynamic> args) async {
    try {
      final els = await channel.snapshot();
      if (els.isEmpty) return 'The page has no visible interactive elements yet (it may still be loading or have no form).';
      final lines = els.map((e) {
        final parts = <String>['[${e.ref}] ${e.tag}'];
        if (e.text.isNotEmpty) parts.add('text="${e.text}"');
        if (e.placeholder.isNotEmpty) parts.add('placeholder="${e.placeholder}"');
        if (e.href.isNotEmpty) parts.add('href="${e.href}"');
        if (e.value.isNotEmpty) parts.add('value="${e.value}"');
        if (e.cssPath.isNotEmpty) parts.add('path=${e.cssPath}');
        final flags = <String>[];
        if (e.disabled) flags.add('disabled');
        if (!e.visible) flags.add('hidden');
        if (!e.inViewport) flags.add('offscreen');
        if (flags.isNotEmpty) parts.add('(${flags.join(',')})');
        return parts.join(' ');
      }).toList();
      return 'Page elements (${els.length}, prefer visible and non-disabled ones):\n${lines.join('\n')}';
    } on BrowserException catch (e) {
      log.e('Browser', e.message, e.cause);
      return 'Browser snapshot failed: ${e.message}';
    }
  }
}

/// 按 ref 点击元素。
class BrowserGetTextTool extends BrowserBaseTool {
  BrowserGetTextTool(super.channel);
  @override
  bool get readOnly => true;
  @override
  String get name => 'browser_get_text';
  @override
  String get description => browserGetTextToolDescription;
  @override
  Map<String, dynamic> get parameters => {
        'type': 'object',
        'properties': {
          'offset': {
            'type': 'integer',
            'description': 'Start character offset (for paged reading), default 0',
          },
          'max_length': {
            'type': 'integer',
            'description': 'Maximum characters returned this time, default 6000, max 18000',
          },
        },
        'required': <String>[],
      };
  @override
  Future<String> execute(Map<String, dynamic> args) async {
    final offset = ((args['offset'] as num?)?.toInt() ?? 0).clamp(0, 1 << 30);
    var maxLen = (args['max_length'] as num?)?.toInt() ?? 6000;
    if (maxLen <= 0 || maxLen > 18000) maxLen = 18000;
    try {
      final text = await evalText('document.body.innerText');
      if (text.isEmpty) return 'The page has no visible text yet (it may still be loading or contain only images).';
      return topPaginate(text, offset, maxLen);
    } on BrowserException catch (e) {
      log.e('Browser', e.message, e.cause);
      return 'Failed to read page text: ${e.message}';
    }
  }
}

/// 读取页面可读正文（去噪，适合长文/文章）。
class BrowserGetReadableTool extends BrowserBaseTool {
  BrowserGetReadableTool(super.channel);
  @override
  bool get readOnly => true;
  @override
  String get name => 'browser_get_readable';
  @override
  String get description => browserGetReadableToolDescription;
  @override
  Map<String, dynamic> get parameters => {
        'type': 'object',
        'properties': {
          'offset': {'type': 'integer', 'description': 'Start character offset (paged reading), default 0'},
          'max_length': {
            'type': 'integer',
            'description': 'Maximum characters returned this time, default 6000, max 18000',
          },
        },
        'required': <String>[],
      };
  @override
  Future<String> execute(Map<String, dynamic> args) async {
    final offset = ((args['offset'] as num?)?.toInt() ?? 0).clamp(0, 1 << 30);
    var maxLen = (args['max_length'] as num?)?.toInt() ?? 6000;
    if (maxLen <= 0 || maxLen > 18000) maxLen = 18000;
    const code = r'''
(function(){
  try {
    var clone = document.body.cloneNode(true);
    var rm = clone.querySelectorAll('script,style,noscript,nav,header,footer,aside,form,svg,iframe,button,iframe');
    for (var i = 0; i < rm.length; i++) { rm[i].remove(); }
    var cand = clone.querySelector('article, main, [role=main], .content, #content, .post, .article, .markdown-body');
    var root = cand || clone;
    return (root.innerText || '').replace(/\s+\n/g, '\n').replace(/\n{3,}/g, '\n\n').trim();
  } catch (err) { return ''; }
})()
''';
    try {
      final text = await evalText(code);
      if (text.isEmpty) return 'Could not extract readable content (the page may have no text).';
      return topPaginate(text, offset, maxLen);
    } on BrowserException catch (e) {
      log.e('Browser', e.message, e.cause);
      return 'Failed to extract content: ${e.message}';
    }
  }
}

/// 读取页面结构化信息（标题/URL/尺寸等）。
class BrowserGetPageInfoTool extends BrowserBaseTool {
  BrowserGetPageInfoTool(super.channel);
  @override
  bool get readOnly => true;
  @override
  String get name => 'browser_get_page_info';
  @override
  String get description => browserGetPageInfoToolDescription;
  @override
  Map<String, dynamic> get parameters => const {
        'type': 'object',
        'properties': <String, dynamic>{},
        'required': <String>[],
      };
  @override
  Future<String> execute(Map<String, dynamic> args) async {
    const code = '''
(function(){
  return JSON.stringify({
    title: document.title,
    url: location.href,
    readyState: document.readyState,
    scrollY: window.scrollY,
    scrollHeight: document.documentElement.scrollHeight,
    innerWidth: window.innerWidth,
    innerHeight: window.innerHeight,
    elementCount: document.querySelectorAll('*').length
  });
})()
''';
    try {
      final data = await evalJson(code);
      if (data is! Map) return 'Failed to get page info: unexpected response format';
      final atBottom = (data['scrollY'] as num? ?? 0) +
              (data['innerHeight'] as num? ?? 0) >=
          (data['scrollHeight'] as num? ?? 0);
      return 'Page info:\n'
          'Title: ${data['title']}\n'
          'URL: ${data['url']}\n'
          'Load state: ${data['readyState']}\n'
          'Scroll position: ${data['scrollY']} / total height ${data['scrollHeight']} (${atBottom ? 'at the bottom' : 'can scroll down further'})\n'
          'Viewport: ${data['innerWidth']}x${data['innerHeight']}\n'
          'Total elements: ${data['elementCount']}';
    } on BrowserException catch (e) {
      log.e('Browser', e.message, e.cause);
      return 'Failed to get page info: ${e.message}';
    }
  }
}

/// 按 CSS 选择器查找元素（结构化返回）。
class BrowserFindElementsTool extends BrowserBaseTool {
  BrowserFindElementsTool(super.channel);
  @override
  bool get readOnly => true;
  @override
  String get name => 'browser_find_elements';
  @override
  String get description => browserFindElementsToolDescription;
  @override
  Map<String, dynamic> get parameters => {
        'type': 'object',
        'properties': {
          'selector': {
            'type': 'string',
            'description': 'CSS selector, e.g. "a", ".news-item", "#results div"',
          },
          'limit': {
            'type': 'integer',
            'description': 'Maximum number of elements to show, default 50',
          },
        },
        'required': ['selector'],
      };
  @override
  Future<String> execute(Map<String, dynamic> args) async {
    final sel = (args['selector'] as String? ?? '').trim();
    if (sel.isEmpty) return 'Error: selector is empty';
    final limit = (args['limit'] as num?)?.toInt() ?? 50;
    final code = '''
(function(){
  var sel = ${jsonEncode(sel)};
  var max = $limit;
  var els = document.querySelectorAll(sel);
  var out = [];
  for (var i = 0; i < els.length && i < max; i++) {
    var e = els[i];
    out.push({
      tag: e.tagName ? e.tagName.toLowerCase() : '',
      id: e.id || '',
      cls: (e.className || '').toString().slice(0, 80),
      text: (e.innerText || e.value || '').toString().slice(0, 80),
      href: e.href || '',
      value: e.value || '',
      type: e.type || ''
    });
  }
  return JSON.stringify({count: els.length, shown: out.length, items: out});
})()
''';
    try {
      final data = await evalJson(code);
      if (data is! Map) return 'Failed to find elements: unexpected response format';
      final count = data['count'] ?? 0;
      final shown = data['shown'] ?? 0;
      final items = data['items'];
      if (items is! List || items.isEmpty) return 'No element matched: selector=$sel';
      final lines = items.map((it) {
        final m = it as Map;
        final parts = <String>['<${m['tag']}>'];
        if ((m['id'] ?? '').toString().isNotEmpty) parts.add('#${m['id']}');
        if ((m['cls'] ?? '').toString().isNotEmpty) parts.add('.${m['cls']}');
        final txt = (m['text'] ?? '').toString();
        if (txt.isNotEmpty) parts.add('"$txt"');
        if ((m['href'] ?? '').toString().isNotEmpty) parts.add('→ ${m['href']}');
        return parts.join(' ');
      }).toList();
      return 'Matched $count element(s) (showing $shown): $sel\n${lines.join('\n')}';
    } on BrowserException catch (e) {
      log.e('Browser', e.message, e.cause);
      return 'Failed to find elements: ${e.message}';
    }
  }
}

/// 滚动页面。
class BrowserSearchTool extends BrowserBaseTool {
  BrowserSearchTool(super.channel);
  @override
  String get name => 'browser_search';
  @override
  String get description => browserSearchToolDescription;
  @override
  Map<String, dynamic> get parameters => {
        'type': 'object',
        'properties': {
          'query': {'type': 'string', 'description': 'Search keywords'},
          'engine': {
            'type': 'string',
            'description': 'Search engine: bing / google / duckduckgo / baidu, default bing',
          },
        },
        'required': ['query'],
      };
  @override
  Future<String> execute(Map<String, dynamic> args) async {
    final query = (args['query'] as String? ?? '').trim();
    if (query.isEmpty) return 'Error: query is empty';
    final engine = (args['engine'] as String? ?? 'bing').toLowerCase();
    String url;
    switch (engine) {
      case 'google':
        url = 'https://www.google.com/search?q=${Uri.encodeQueryComponent(query)}';
      case 'duckduckgo':
        url = 'https://duckduckgo.com/?q=${Uri.encodeQueryComponent(query)}';
      case 'baidu':
        url = 'https://www.baidu.com/s?wd=${Uri.encodeQueryComponent(query)}';
      case 'bing':
      default:
        url = 'https://www.bing.com/search?q=${Uri.encodeQueryComponent(query)}';
    }
    try {
      await channel.loadUrl(url);
      return 'Opened a search in the browser ($engine): $query\n$url\n'
          '(Suggestion: browser_wait(800), then browser_get_text to read the results)';
    } on BrowserException catch (e) {
      log.e('Browser', e.message, e.cause);
      return 'Search failed: ${e.message}';
    }
  }
}

/// 切换浏览器 User-Agent。
class BrowserSetUserAgentTool extends BrowserBaseTool {
  BrowserSetUserAgentTool(super.channel);
  @override
  String get name => 'browser_set_user_agent';
  @override
  String get description => browserSetUserAgentToolDescription;
  @override
  Map<String, dynamic> get parameters => {
        'type': 'object',
        'properties': {
          'ua': {
            'type': 'string',
            'description': 'UA string; empty restores the default desktop UA',
          },
        },
        'required': <String>[],
      };
  @override
  Future<String> execute(Map<String, dynamic> args) async {
    final ua = (args['ua'] as String? ?? '').trim();
    try {
      await channel.setUserAgent(ua);
      return ua.isEmpty ? 'Restored the default desktop UA' : 'UA set: $ua';
    } on BrowserException catch (e) {
      log.e('Browser', e.message, e.cause);
      return 'Failed to set UA: ${e.message}';
    }
  }
}

/// 设置视口尺寸。
class BrowserSetViewportTool extends BrowserBaseTool {
  BrowserSetViewportTool(super.channel);
  @override
  String get name => 'browser_set_viewport';
  @override
  String get description => browserSetViewportToolDescription;
  @override
  Map<String, dynamic> get parameters => {
        'type': 'object',
        'properties': {
          'width': {'type': 'integer', 'description': 'Viewport width (CSS pixels), e.g. 390 to simulate a phone'},
          'height': {'type': 'integer', 'description': 'Viewport height (CSS pixels), e.g. 844 to simulate a phone'},
        },
        'required': ['width', 'height'],
      };
  @override
  Future<String> execute(Map<String, dynamic> args) async {
    final w = (args['width'] as num?)?.toInt() ?? 0;
    final h = (args['height'] as num?)?.toInt() ?? 0;
    if (w <= 0 || h <= 0) return 'Error: width/height must be greater than 0';
    try {
      final r = await channel.setViewport(w, h);
      return 'Viewport set to $w x $h: $r';
    } on BrowserException catch (e) {
      log.e('Browser', e.message, e.cause);
      return 'Failed to set viewport: ${e.message}';
    }
  }
}

/// 读取 Cookie。
class BrowserGetCookiesTool extends BrowserBaseTool {
  BrowserGetCookiesTool(super.channel);
  @override
  bool get readOnly => true;
  @override
  String get name => 'browser_get_cookies';
  @override
  String get description => browserGetCookiesToolDescription;
  @override
  Map<String, dynamic> get parameters => {
        'type': 'object',
        'properties': {
          'url': {
            'type': 'string',
            'description': 'Optional URL; leave empty for the current page',
          },
        },
        'required': <String>[],
      };
  @override
  Future<String> execute(Map<String, dynamic> args) async {
    final url = (args['url'] as String? ?? '').trim();
    try {
      final cookies = await channel.getCookies(url.isEmpty ? null : url);
      return cookies.isEmpty ? '(no cookies)' : cookies;
    } on BrowserException catch (e) {
      log.e('Browser', e.message, e.cause);
      return 'Failed to read cookies: ${e.message}';
    }
  }
}

/// 设置 Cookie（保持登录态等）。
class BrowserSetCookiesTool extends BrowserBaseTool {
  BrowserSetCookiesTool(super.channel);
  @override
  String get name => 'browser_set_cookies';
  @override
  String get description => browserSetCookiesToolDescription;
  @override
  Map<String, dynamic> get parameters => {
        'type': 'object',
        'properties': {
          'cookies': {
            'type': 'string',
            'description': 'Cookie string, separate several with semicolons',
          },
          'url': {'type': 'string', 'description': 'Optional URL; leave empty for the current page'},
        },
        'required': ['cookies'],
      };
  @override
  Future<String> execute(Map<String, dynamic> args) async {
    final cookies = (args['cookies'] as String? ?? '').trim();
    if (cookies.isEmpty) return 'Error: cookies is empty';
    final url = (args['url'] as String? ?? '').trim();
    try {
      await channel.setCookies(cookies, url.isEmpty ? null : url);
      return 'Cookies set (${cookies.split(';').where((c) => c.trim().isNotEmpty).length} item(s))';
    } on BrowserException catch (e) {
      log.e('Browser', e.message, e.cause);
      return 'Failed to set cookies: ${e.message}';
    }
  }
}

/// 悬停元素（触发菜单/浮层）。
class BrowserGetBackboneTool extends BrowserBaseTool {
  BrowserGetBackboneTool(super.channel);
  @override
  bool get readOnly => true;
  @override
  String get name => 'browser_get_backbone';
  @override
  String get description => browserGetBackboneToolDescription;
  @override
  Map<String, dynamic> get parameters => {
        'type': 'object',
        'properties': {
          'max_depth': {'type': 'integer', 'description': 'Maximum traversal depth, default 4'},
          'max_nodes': {'type': 'integer', 'description': 'Maximum number of nodes to output, default 200'},
        },
        'required': <String>[],
      };
  @override
  Future<String> execute(Map<String, dynamic> args) async {
    final maxDepth = (args['max_depth'] as num?)?.toInt() ?? 4;
    final maxNodes = (args['max_nodes'] as num?)?.toInt() ?? 200;
    final code = r'''
(function(){
  var MAXD = __MAXD__, MAXN = __MAXN__, n = 0;
  function walk(node, depth){
    if (!node || n >= MAXN || depth > MAXD) return '';
    if (node.nodeType !== 1) return '';
    n++;
    var tag = node.tagName.toLowerCase();
    var info = tag;
    if (node.id) info += '#' + node.id;
    var cls = (node.className || '').toString().split(/\s+/)[0];
    if (cls) info += '.' + cls;
    var txt = (node.innerText || '').toString().replace(/\s+/g, ' ').trim().slice(0, 30);
    var line = '  '.repeat(depth) + '<' + info + '>' + (txt ? ' ' + txt : '');
    var children = '';
    for (var i = 0; i < node.children.length && n < MAXN; i++) {
      children += walk(node.children[i], depth + 1);
    }
    return line + '\n' + children;
  }
  return walk(document.body, 0);
})()
'''
        .replaceAll('__MAXD__', maxDepth.toString())
        .replaceAll('__MAXN__', maxNodes.toString());
    try {
      final tree = await evalText(code);
      if (tree.isEmpty) return 'The page has no DOM structure to extract';
      return 'DOM skeleton (max_depth=$maxDepth, max_nodes=$maxNodes):\n$tree';
    } on BrowserException catch (e) {
      log.e('Browser', e.message, e.cause);
      return 'Failed to read the DOM skeleton: ${e.message}';
    }
  }
}

/// 滚动并收集内容（适合无限滚动页面）。
class BrowserScrollAndCollectTool extends BrowserBaseTool {
  BrowserScrollAndCollectTool(super.channel);
  @override
  bool get readOnly => true;
  @override
  String get name => 'browser_scroll_and_collect';
  @override
  String get description => browserScrollAndCollectToolDescription;
  @override
  Map<String, dynamic> get parameters => {
        'type': 'object',
        'properties': {
          'delta_y': {'type': 'integer', 'description': 'Pixels per scroll, default 800'},
          'steps': {'type': 'integer', 'description': 'Number of scrolls, default 5'},
          'selector': {
            'type': 'string',
            'description': 'Optional; only collect text of elements matching this CSS selector',
          },
          'offset': {'type': 'integer', 'description': 'Start character offset (paged reading), default 0'},
          'max_length': {
            'type': 'integer',
            'description': 'Maximum characters returned this time, default 6000, max 18000',
          },
        },
        'required': <String>[],
      };
  @override
  Future<String> execute(Map<String, dynamic> args) async {
    final dy = (args['delta_y'] as num?)?.toInt() ?? 800;
    final steps = (args['steps'] as num?)?.toInt() ?? 5;
    final sel = (args['selector'] as String? ?? '').trim();
    final offset = ((args['offset'] as num?)?.toInt() ?? 0).clamp(0, 1 << 30);
    var maxLen = (args['max_length'] as num?)?.toInt() ?? 6000;
    if (maxLen <= 0 || maxLen > 18000) maxLen = 18000;
    final code = '''
(function(){
  var dy = $dy;
  var steps = $steps;
  var sel = ${sel.isEmpty ? 'null' : jsonEncode(sel)};
  var collected = [];
  var seen = {};
  for (var s = 0; s < steps; s++) {
    var nodes = sel ? document.querySelectorAll(sel) : [document.body];
    for (var i = 0; i < nodes.length; i++) {
      var t = (nodes[i].innerText || '').toString().trim();
      if (t && !seen[t]) { seen[t] = 1; collected.push(t); }
    }
    window.scrollBy(0, dy);
  }
  return JSON.stringify({steps: steps, blocks: collected.length, text: collected.join('\\n\\n')});
})()
''';
    try {
      final data = await evalJson(code);
      if (data is! Map) return 'Scroll-and-collect failed: unexpected response format';
      final text = (data['text'] ?? '').toString();
      if (text.isEmpty) return 'Scroll-and-collect got no text (the page may have no text)';
      final header = 'Scroll-and-collect done (${data['steps']} scrolls, ${data['blocks']} text blocks):\n';
      return header + topPaginate(text, offset, maxLen);
    } on BrowserException catch (e) {
      log.e('Browser', e.message, e.cause);
      return 'Scroll-and-collect failed: ${e.message}';
    }
  }
}

/// 浏览器能力插件：把浏览器自动化工具注入会话 ToolRegistry。
