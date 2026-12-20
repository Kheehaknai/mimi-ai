import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:personal_agent_app/services/ai_service.dart';
import 'package:personal_agent_app/services/ai_service_base.dart';
import 'package:personal_agent_app/tools/tools.dart';
import 'package:personal_agent_app/widgets/vendor_config.dart';

const _gemini = 'https://generativelanguage.googleapis.com/v1beta/openai';

/// Records every request and answers with the queued bodies in order.
class _Recorder implements HttpClientAdapter {
  final List<Object> replies;
  final requests = <RequestOptions>[];
  _Recorder(this.replies);

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    final body = replies[requests.length];
    requests.add(options);
    return ResponseBody.fromString(
      body is String ? body : jsonEncode(body),
      200,
      headers: {
        Headers.contentTypeHeader: [
          body is String ? 'text/event-stream' : Headers.jsonContentType,
        ],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

class _EchoTool extends AgentTool {
  @override
  String get name => 'echo';
  @override
  String get description => 'echo';
  @override
  Map<String, dynamic> get parameters => const {
    'type': 'object',
    'properties': <String, dynamic>{},
  };
  @override
  Future<String> execute(Map<String, dynamic> args) async => 'pong';
}

const _sse =
    'data: {"choices":[{"delta":{"content":"ok"}}]}\n\ndata: [DONE]\n\n';

Map<String, dynamic> _text(String t) => {
  'choices': [
    {
      'message': {'role': 'assistant', 'content': t},
      'finish_reason': 'stop',
    },
  ],
};

void main() {
  late HttpClientAdapter original;
  setUp(() => original = AiHttpClient.sharedDio.httpClientAdapter);
  tearDown(() => AiHttpClient.sharedDio.httpClientAdapter = original);

  AIService service(String baseUrl, {bool tools = false}) => AIService(
    baseUrl: baseUrl,
    apiKey: 'test-key',
    model: 'gemini-3.5-flash-lite',
    toolRegistry: tools
        ? (ToolRegistry()..register(_EchoTool()))
        : ToolRegistry(),
  );

  final hello = [
    {'role': 'user', 'content': 'hi'},
  ];

  _Recorder install(List<Object> replies) {
    final r = _Recorder(replies);
    AiHttpClient.sharedDio.httpClientAdapter = r;
    return r;
  }

  test('Gemini stream request has no chat_template_kwargs', () async {
    final r = install([_sse]);
    await service(_gemini).sendMessageStream(hello).toList();
    final o = r.requests.single;
    expect(o.uri.toString(), '$_gemini/chat/completions');
    expect(o.headers['Authorization'], 'Bearer test-key');
    expect((o.data as Map).keys.toSet(), {
      'model',
      'messages',
      'stream',
      'stream_options',
      'max_tokens',
      'reasoning_effort',
    });
  });

  test('Gemini tool request has no chat_template_kwargs', () async {
    final r = install([_text('ok')]);
    await service(_gemini, tools: true).sendMessageStream(hello).toList();
    expect((r.requests.single.data as Map).keys.toSet(), {
      'model',
      'messages',
      'tools',
      'max_tokens',
      'reasoning_effort',
    });
  });

  test('other providers still get chat_template_kwargs', () async {
    final r = install([_sse]);
    await service(
      'https://example.invalid/v1',
    ).sendMessageStream(hello).toList();
    expect(r.requests.single.data, contains('chat_template_kwargs'));
  });

  test('GET models uses the Bearer header and the compat path', () async {
    final r = install([
      {
        'data': [
          {'id': 'models/gemini-3.5-flash-lite'},
        ],
      },
    ]);
    await service(_gemini).fetchModels();
    final o = r.requests.single;
    expect(o.method, 'GET');
    expect(o.uri.toString(), '$_gemini/models');
    expect(o.headers['Authorization'], 'Bearer test-key');
    expect(o.data, isNull);
  });

  group('thought signature', () {
    const extra = {
      'google': {'thought_signature': 'sig-1'},
    };
    final toolReply = {
      'choices': [
        {
          'message': {
            'role': 'assistant',
            'content': null,
            'tool_calls': [
              {
                'id': 'c1',
                'type': 'function',
                'extra_content': extra,
                'function': {'name': 'echo', 'arguments': '{}'},
              },
            ],
          },
          'finish_reason': 'tool_calls',
        },
      ],
    };
    Map sentCall(_Recorder r) =>
        ((r.requests.last.data as Map)['messages'] as List)
                .cast<Map>()
                .firstWhere((m) => m.containsKey('tool_calls'))['tool_calls'][0]
            as Map;

    test('is sent back to Gemini unchanged', () async {
      final r = install([toolReply, _text('done')]);
      await service(_gemini, tools: true).sendMessageStream(hello).toList();
      expect(r.requests, hasLength(2));
      expect(sentCall(r)['extra_content'], extra);
    });

    test('is not sent to another provider', () async {
      final r = install([toolReply, _text('done')]);
      await service(
        'https://example.invalid/v1',
        tools: true,
      ).sendMessageStream(hello).toList();
      expect(sentCall(r).containsKey('extra_content'), isFalse);
    });
  });

  test('cleanApiKey removes pasted whitespace and invisible characters', () {
    expect(cleanApiKey(' \u200Bfake.ab\r\n c-_1\uFEFF\t'), 'fake.abc-_1');
    expect(cleanApiKey('fake-key'), 'fake-key');
    expect(cleanApiKey('fa\u0E01ke\u2028-\u00A0key'), 'fake-key');
  });
}
