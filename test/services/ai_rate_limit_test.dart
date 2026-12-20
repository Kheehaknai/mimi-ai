import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:personal_agent_app/services/ai_service_base.dart';

/// Answers with the queued (status, body) pairs in order.
class _QueueAdapter implements HttpClientAdapter {
  final List<(int, Object)> replies;
  int calls = 0;
  _QueueAdapter(this.replies);

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    final (status, body) = replies[calls++];
    return ResponseBody.fromString(
      body is String ? body : jsonEncode(body),
      status,
      headers: {
        Headers.contentTypeHeader: [Headers.jsonContentType],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

Map<String, dynamic> _err(String msg) => {
  'error': {'code': 429, 'message': msg},
};

void main() {
  late HttpClientAdapter original;
  final waits = <Duration>[];

  setUp(() {
    original = AiHttpClient.sharedDio.httpClientAdapter;
    waits.clear();
    AiHttpClient.pacer.reset();
    AiHttpClient.sleep = (d) async => waits.add(d);
  });

  tearDown(() {
    AiHttpClient.sharedDio.httpClientAdapter = original;
    AiHttpClient.sleep = Future.delayed;
  });

  Future<Response> post({ResponseType? type}) => AiHttpClient.retryPost(
    'https://example.invalid/v1/chat/completions',
    headers: const {},
    data: const {},
    responseType: type,
  );

  test('per-minute 429 waits with backoff then succeeds', () async {
    final adapter = _QueueAdapter([
      (429, _err('Resource exhausted. Please try again later.')),
      (429, _err('Resource exhausted. Please try again later.')),
      (200, {'ok': true}),
    ]);
    AiHttpClient.sharedDio.httpClientAdapter = adapter;
    final before = AiHttpClient.requestCount.value;
    final limitedBefore = AiHttpClient.rateLimitedCount.value;

    final r = await post();

    expect(r.statusCode, 200);
    expect(adapter.calls, 3);
    expect(waits, [const Duration(seconds: 5), const Duration(seconds: 10)]);
    expect(AiHttpClient.requestCount.value - before, 3);
    expect(AiHttpClient.rateLimitedCount.value - limitedBefore, 2);
    expect(AiHttpClient.rateLimitWait.value, isNull);
  });

  test('uses the delay the server suggests (Gemini "retry in Ns")', () async {
    AiHttpClient.sharedDio.httpClientAdapter = _QueueAdapter([
      (429, _err('Quota exceeded per minute. Please retry in 12.5s.')),
      (200, {'ok': true}),
    ]);
    await post();
    expect(waits, [const Duration(milliseconds: 12500)]);
  });

  test('daily quota 429 is not retried and gives a clear message', () async {
    final adapter = _QueueAdapter([
      (
        429,
        _err(
          'Quota exceeded for metric: generate_content_free_tier_requests, '
          'quotaId: GenerateRequestsPerDayPerProjectPerModel-FreeTier',
        ),
      ),
    ]);
    AiHttpClient.sharedDio.httpClientAdapter = adapter;

    late DioException error;
    try {
      await post(type: ResponseType.stream);
      fail('expected DioException');
    } on DioException catch (e) {
      error = e;
    }
    expect(adapter.calls, 1);
    expect(waits, isEmpty);
    final msg = friendlyError(error);
    expect(msg, contains('โควตารายวัน'));
    expect(msg, contains('Daily quota'));
  });

  test('gives up after max retries with a clear message', () async {
    final replies = List.generate(
      AiHttpClient.max429Retries + 1,
      (_) => (429, _err('Too many requests') as Object),
    );
    final adapter = _QueueAdapter(replies);
    AiHttpClient.sharedDio.httpClientAdapter = adapter;

    late DioException error;
    try {
      await post();
      fail('expected DioException');
    } on DioException catch (e) {
      error = e;
    }
    expect(adapter.calls, AiHttpClient.max429Retries + 1);
    expect(waits, hasLength(AiHttpClient.max429Retries));
    expect(friendlyError(error), contains('429'));
    expect(friendlyError(error), contains('Too many requests (429)'));
  });

  test('the 13th request in a minute is queued and shown to the user', () async {
    final adapter = _QueueAdapter(
      List.generate(13, (_) => (200, {'ok': true} as Object)),
    );
    AiHttpClient.sharedDio.httpClientAdapter = adapter;
    AiHttpClient.pacer.now = () => DateTime(2026, 1, 1, 12);
    RateLimitWait? shown;
    AiHttpClient.sleep = (d) async {
      waits.add(d);
      shown = AiHttpClient.rateLimitWait.value;
    };
    for (var i = 0; i < 13; i++) {
      await post();
    }
    expect(adapter.calls, 13);
    expect(waits, [const Duration(minutes: 1)]);
    expect(shown!.isQueue, isTrue);
    expect(AiHttpClient.rateLimitWait.value, isNull);
  });

  test('backoff doubles and is capped', () {
    expect(AiHttpClient.backoff429(0), const Duration(seconds: 5));
    expect(AiHttpClient.backoff429(3), const Duration(seconds: 40));
    expect(AiHttpClient.backoff429(10), AiHttpClient.max429Delay);
  });

  test('non-429 error body (streamed, Gemini list form) reaches the user', () async {
    final adapter = _QueueAdapter([
      (
        400,
        [
          {
            'error': {'code': 400, 'message': 'API key not valid.'},
          },
        ],
      ),
    ]);
    AiHttpClient.sharedDio.httpClientAdapter = adapter;

    late DioException error;
    try {
      await post(type: ResponseType.stream);
      fail('expected DioException');
    } on DioException catch (e) {
      error = e;
    }
    expect(adapter.calls, 1);
    expect(waits, isEmpty);
    expect(friendlyError(error), 'API key not valid. (400)');
  });
}
