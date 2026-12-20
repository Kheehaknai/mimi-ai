import 'package:dio/dio.dart';
import 'package:html/dom.dart';
import 'package:html/parser.dart' as html_parser;
import '../tools/base_tool.dart';
import 'web_fetch_tool.g.dart';

class WebFetchTool extends AgentTool {
  static const String _userAgent =
      'Mozilla/5.0 (Linux; Android 14; Pixel 8) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/120.0.0.0 Mobile Safari/537.36';

  final Dio _dio = Dio(
    BaseOptions(
      connectTimeout: const Duration(seconds: 15),
      receiveTimeout: const Duration(seconds: 25),
      followRedirects: true,
      maxRedirects: 5,
      headers: {
        'User-Agent': _userAgent,
        'Accept':
            'text/html,application/xhtml+xml,application/xml;q=0.9,*/*;q=0.8',
        'Accept-Language': 'zh-CN,zh;q=0.9,en;q=0.8',
        'Accept-Encoding': 'gzip, deflate, br',
        'Sec-Fetch-Dest': 'document',
        'Sec-Fetch-Mode': 'navigate',
        'Sec-Fetch-Site': 'none',
        'Upgrade-Insecure-Requests': '1',
      },
      responseType: ResponseType.plain,
    ),
  );

  @override
  String get name => 'web_fetch';

  @override
  String get description => webFetchToolDescription;

  @override
  Map<String, dynamic> get parameters => {
    'type': 'object',
    'properties': {
      'url': {'type': 'string', 'description': 'URL of the web page to fetch'},
      'max_length': {
        'type': 'integer',
        'description': 'Maximum length of the returned content (characters), default 6000',
      },
    },
    'required': ['url'],
  };

  @override
  Future<String> execute(Map<String, dynamic> args) async {
    final url = args['url'] as String?;
    if (url == null || url.isEmpty) return 'Error: please provide a web page URL';
    final maxLen = (args['max_length'] as num?)?.toInt() ?? 6000;
    final uri = Uri.tryParse(url);
    if (uri == null || !uri.hasScheme) {
      return 'Error: invalid URL format (http:// or https:// required)';
    }
    if (!uri.scheme.startsWith('http')) {
      return 'Error: only the http:// and https:// protocols are supported';
    }

    // 第一次失败时重试一次，某些站点偶发连接问题
    for (var attempt = 0; attempt < 2; attempt++) {
      try {
        final response = await _dio.get(
          uri.toString(),
          options: Options(responseType: ResponseType.plain),
        );

        if (response.statusCode != null &&
            (response.statusCode! < 200 || response.statusCode! >= 300)) {
          return _statusError(response.statusCode!);
        }

        final html = (response.data as String?) ?? '';
        if (html.isEmpty) return 'Webpage content is empty';
        if (html.length < 80) return 'Webpage content is too short; it may be a redirect or anti-bot page';

        return _extractContent(html, maxLen);
      } on DioException catch (e) {
        // 最后一次尝试才返回错误
        if (attempt == 0 && _isRetryable(e)) continue;
        return _dioErrorMessage(e);
      } catch (e) {
        return 'Webpage parsing error: $e';
      }
    }
    return 'Webpage fetch failed, please try again later';
  }

  /// 提取并清洗网页正文
  String _extractContent(String html, int maxLen) {
    final document = html_parser.parse(html);

    // 移除噪声元素
    document
        .querySelectorAll(
          'script, style, noscript, iframe, svg, canvas, nav, footer, header, aside, '
          '[role="navigation"], [role="banner"], [role="contentinfo"], [role="complementary"], '
          '.sidebar, .nav, .footer, .header, .advertisement, .ad, .ads, .comments, .comment, '
          '.social-share, .related-posts, .recommended, #cookie-banner, #gdpr-banner',
        )
        .forEach((e) => e.remove());

    // 1. 优先从语义标签和常见正文容器提取
    final candidates = [
      ...document.querySelectorAll('article'),
      ...document.querySelectorAll('main'),
      document.querySelector('[role="main"]'),
      document.querySelector('.content'),
      document.querySelector('.post'),
      document.querySelector('.article'),
      document.querySelector('.entry'),
      document.querySelector('#content'),
      document.querySelector('#main'),
      document.querySelector('#article'),
    ].whereType<Element>();

    String? mainText;
    if (candidates.isNotEmpty) {
      // 选择文本最长的候选节点
      mainText = _selectBestCandidate(candidates);
    }

    // 2. 如果没找到可靠正文，退回到 body 并按段落密度启发式提取
    if (mainText == null || mainText.length < 200) {
      final body = document.body;
      if (body == null) return 'Unable to parse webpage content';
      mainText = _extractByParagraphDensity(body);
    }

    final title = document.querySelector('title')?.text.trim() ?? '';
    final metaDesc =
        document
            .querySelector('meta[name="description"]')
            ?.attributes['content']
            ?.trim() ??
        '';
    final h1 = document.querySelector('h1')?.text.trim() ?? '';

    // 格式化文本
    var text = mainText
        .replaceAll(RegExp(r'[ \t]+'), ' ')
        .replaceAll(RegExp(r'\r\n|\r'), '\n')
        .replaceAll(RegExp(r'\n\s*\n+'), '\n\n')
        .replaceAll(RegExp(r'\n{3,}'), '\n\n')
        .trim();

    if (text.isEmpty) return 'Webpage yielded no usable text';

    // 截断处理
    final bool truncated = text.length > maxLen;
    if (truncated) {
      text = text.substring(0, maxLen);
      // 尽量在段落边界截断
      final lastBreak = text.lastIndexOf('\n\n');
      if (lastBreak > maxLen * 0.8) {
        text = text.substring(0, lastBreak);
      }
    }

    final buf = StringBuffer();
    if (title.isNotEmpty && title != h1) {
      buf.writeln('Title: $title');
    }
    if (h1.isNotEmpty) {
      buf.writeln('Heading: $h1');
    }
    if (metaDesc.isNotEmpty) {
      buf.writeln('Summary: $metaDesc');
    }
    if (buf.isNotEmpty) buf.writeln('');
    buf.write(text);
    if (truncated) {
      buf.write('\n\n[Content truncated; the original is longer. Ask me to continue reading if you need the rest.]');
    }

    return buf.toString().trim();
  }

  /// 从候选节点中选择文本最长的正文块
  String _selectBestCandidate(Iterable<Element> candidates) {
    String best = '';
    for (final el in candidates) {
      final text = _nodeText(el);
      if (text.length > best.length) best = text;
    }
    return best;
  }

  /// 按段落密度启发式提取正文：统计每个段落父节点的文本密度，返回最佳块
  String _extractByParagraphDensity(Element body) {
    final paragraphs = body.querySelectorAll('p, div, section');
    final scores = <Element, int>{};

    for (final p in paragraphs) {
      final text = _nodeText(p);
      if (text.length < 40) continue;
      final parent = p.parent;
      if (parent == null) continue;
      scores.update(
        parent,
        (value) => value + text.length,
        ifAbsent: () => text.length,
      );
    }

    if (scores.isEmpty) return body.text;

    final bestEntry = scores.entries.reduce(
      (a, b) => a.value > b.value ? a : b,
    );
    return _nodeText(bestEntry.key);
  }

  /// 提取节点内可见文本，保留链接和图片的说明
  String _nodeText(Element node) {
    // 先把 <a>、<img> 等替换成可读的文本形式
    for (final a in node.querySelectorAll('a')) {
      final href = a.attributes['href'] ?? '';
      final text = a.text.trim();
      if (text.isEmpty) continue;
      a.replaceWith(Text(' $text${href.isNotEmpty ? '($href)' : ''} '));
    }
    for (final img in node.querySelectorAll('img')) {
      final alt = img.attributes['alt']?.trim() ?? '';
      if (alt.isNotEmpty) {
        img.replaceWith(Text('[Image: $alt] '));
      } else {
        img.remove();
      }
    }
    return node.text;
  }

  /// 是否可重试的网络错误
  bool _isRetryable(DioException e) {
    if (e.type == DioExceptionType.connectionTimeout) return true;
    if (e.type == DioExceptionType.receiveTimeout) return true;
    if (e.type == DioExceptionType.connectionError) return true;
    if (e.response?.statusCode == 503) return true;
    if (e.response?.statusCode == 502) return true;
    if (e.response?.statusCode == 504) return true;
    return false;
  }

  String _statusError(int code) {
    return switch (code) {
      400 => 'Bad request (400)',
      401 => 'Webpage requires authentication (401)',
      403 => 'Webpage denied access (403); cookies or a browser environment may be required',
      404 => 'Webpage not found (404)',
      405 => 'Request method not allowed (405)',
      429 => 'Rate limited (429); please try again later',
      500 => 'Webpage server internal error (500)',
      502 => 'Bad gateway (502)',
      503 => 'Webpage service temporarily unavailable (503)',
      504 => 'Gateway timeout (504)',
      _ => 'Request failed (HTTP $code)',
    };
  }

  String _dioErrorMessage(DioException e) {
    final code = e.response?.statusCode;
    if (code != null) return _statusError(code);

    return switch (e.type) {
      DioExceptionType.connectionTimeout => 'Connection timed out; check the URL or network',
      DioExceptionType.sendTimeout => 'Sending the request timed out',
      DioExceptionType.receiveTimeout => 'Receiving the response timed out',
      DioExceptionType.badCertificate => 'SSL certificate error; cannot establish a secure connection',
      DioExceptionType.badResponse => 'Unexpected response format',
      DioExceptionType.cancel => 'Request cancelled',
      DioExceptionType.connectionError => 'Network connection failed; check your network',
      DioExceptionType.unknown => 'Network request error: ${e.message ?? e.error}',
    };
  }
}
