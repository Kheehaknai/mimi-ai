import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import '../services/crypto_util.dart';
import '../tools/base_tool.dart';
import 'tavily_search_tool.g.dart';

class TavilySearchTool extends AgentTool {
  @override
  String get name => 'tavily_search';

  @override
  String get description => tavilySearchToolDescription;

  @override
  Map<String, dynamic> get parameters => {
    'type': 'object',
    'properties': {
      'query': {'type': 'string', 'description': 'Search keywords or question'},
      'max_results': {'type': 'integer', 'description': 'Number of results to return, 1-10, default 5'},
    },
    'required': ['query'],
  };

  String get _tavilyApiKey =>
      CryptoUtil.decrypt(dotenv.env['TAVILY_API_KEY'] ?? '');

  final Dio _dio = Dio(
    BaseOptions(
      connectTimeout: const Duration(seconds: 15),
      receiveTimeout: const Duration(seconds: 20),
    ),
  );

  @override
  bool get isConfigured => dotenv.isInitialized && _tavilyApiKey.isNotEmpty;

  @override
  Future<String> execute(Map<String, dynamic> args) async {
    final query = args['query'] as String?;
    if (query == null || query.isEmpty) return 'Error: please provide search keywords';
    final maxResults = (args['max_results'] as num?)?.toInt() ?? 5;

    if (_tavilyApiKey.isEmpty) {
      return 'Tavily is not configured (TAVILY_API_KEY); try searxng_search instead';
    }

    try {
      final response = await _dio.post(
        'https://api.tavily.com/search',
        data: jsonEncode({
          'api_key': _tavilyApiKey,
          'query': query,
          'max_results': maxResults,
          'include_answer': true,
        }),
        options: Options(headers: {'Content-Type': 'application/json'}),
      );

      final data = response.data;
      final results = data['results'] as List? ?? [];
      final answer = data['answer'] as String?;
      if (results.isEmpty) return 'No relevant search results found';

      final buf = StringBuffer();
      if (answer != null && answer.isNotEmpty) buf.writeln('Summary: $answer\n');
      for (int i = 0; i < results.length; i++) {
        final item = results[i] as Map;
        buf.writeln('${i + 1}. ${item['title'] ?? 'Untitled'}');
        buf.writeln('   ${item['content'] ?? ''}');
        buf.writeln('   ${item['url'] ?? ''}');
      }
      return buf.toString().trim();
    } on DioException catch (e) {
      return 'Tavily search service returned an error (${e.response?.statusCode}): ${e.message}';
    } catch (e) {
      return 'Tavily search failed: $e';
    }
  }
}
