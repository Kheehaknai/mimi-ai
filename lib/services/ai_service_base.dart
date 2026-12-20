import 'dart:async';
import 'dart:convert';
import 'dart:math' as math;
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import '../services/performance_monitor.dart';
import '../tools/tools.dart';
import '../tools/tool_progress_bus.dart';
import '../services/log_service.dart';
import 'chat_stream_event.dart';
import '../l10n/locale_controller.dart';
import 'request_pacer.dart';

String normalizeUrl(String url) => url.trim().replaceAll(RegExp(r'/+$'), '');

String friendlyError(DioException e) {
  final code = e.response?.statusCode;
  switch (code) {
    case 401:
      return currentL10n().errApiKeyInvalid;
    case 403:
      return currentL10n().errForbidden;
    case 404:
      return currentL10n().errNotFound;
    case 429:
      return rateLimitMessage(e);
    case 500:
    case 502:
    case 503:
      return currentL10n().errServerDown(code ?? 0);
  }
  if (e.type == DioExceptionType.connectionTimeout ||
      e.type == DioExceptionType.receiveTimeout) {
    return currentL10n().errNetTimeout;
  }
  if (e.type == DioExceptionType.connectionError) {
    return currentL10n().errCannotConnect;
  }
  // Show the server's own message (e.g. Gemini 400 "API key not valid"),
  // including Gemini's one-item list form.
  final server = errorMessageOf(e);
  if (server != null && server.isNotEmpty) {
    return code != null ? '$server ($code)' : server;
  }
  return currentL10n().errRequestFailedCheckNet(code != null ? ' ($code)' : '');
}

/// Server text of an error response (`error.message`), if any.
String? errorMessageOf(DioException e) {
  final raw = e.response?.data;
  if (raw is List && raw.isNotEmpty) {
    // Gemini sometimes wraps the error object in a one-item list.
    final first = raw.first;
    if (first is Map) {
      final err = first['error'];
      if (err is Map) return err['message']?.toString();
    }
  }
  if (raw is Map) {
    final err = raw['error'];
    if (err is Map) return err['message']?.toString();
    if (err is String) return err;
  }
  if (raw is String && raw.isNotEmpty) return raw;
  return null;
}

/// True when a 429 is a daily quota (retrying today will not help).
bool isDailyQuota429(String? serverMessage) {
  if (serverMessage == null) return false;
  final m = serverMessage.toLowerCase();
  return m.contains('perday') || m.contains('per day') || m.contains('daily');
}

final _retryDelayPattern = RegExp(
  r'retry(?:delay[\\"]*:\s*[\\"]*| in )([\d.]+)s',
  caseSensitive: false,
);

/// Wait suggested by the server: `Retry-After` header, or Gemini's
/// "Please retry in 37.5s." / `"retryDelay": "37s"`. Null if none.
Duration? serverRetryDelay(DioException e) {
  final header = e.response?.headers.value('retry-after');
  final secs = header == null ? null : double.tryParse(header.trim());
  if (secs != null) return Duration(milliseconds: (secs * 1000).round());
  final data = e.response?.data;
  final text = data is String ? data : jsonEncode(data ?? '');
  final m = _retryDelayPattern.firstMatch(text);
  final v = m == null ? null : double.tryParse(m.group(1)!);
  return v == null ? null : Duration(milliseconds: (v * 1000).round());
}

/// Clear Thai + English text for a rate-limit failure shown in chat.
String rateLimitMessage(DioException e) {
  if (isDailyQuota429(errorMessageOf(e))) {
    return 'โควตารายวันของโมเดลนี้หมดแล้ว (429) ลองใหม่พรุ่งนี้ หรือเปลี่ยนโมเดล/ผู้ให้บริการในหน้าตั้งค่า\n'
        'Daily quota for this model is used up (429). Try again tomorrow or switch model/vendor in Settings.';
  }
  return 'ส่งคำขอถี่เกินโควตา (429) ระบบรอแล้วลองใหม่ ${AiHttpClient.max429Retries} ครั้งแล้วยังไม่ผ่าน กรุณารอสักครู่แล้วส่งใหม่\n'
      'Too many requests (429). Retried ${AiHttpClient.max429Retries} times without success; please wait a minute and try again.';
}

/// A wait in progress (for UI banners): after HTTP 429, or in the app's own
/// queue ([isQueue]) that keeps requests under the provider's limit.
@immutable
class RateLimitWait {
  final int attempt;
  final int maxAttempts;
  final Duration delay;
  const RateLimitWait(this.attempt, this.maxAttempts, this.delay);
  const RateLimitWait.queue(this.delay) : attempt = 0, maxAttempts = 0;

  bool get isQueue => maxAttempts == 0;
}

class AiResponse {
  final String text;
  final String reasoning;
  final List<ToolCall>? toolCalls;

  const AiResponse({required this.text, this.reasoning = '', this.toolCalls});
}

/// 共享的 HTTP 客户端和重试逻辑
class AiHttpClient {
  static final Dio sharedDio = Dio(
    BaseOptions(
      connectTimeout: const Duration(seconds: 20),
      receiveTimeout: const Duration(minutes: 2),
    ),
  );

  /// Retries for HTTP 429 (free tiers allow only a few requests per minute).
  static const int max429Retries = 4;

  /// Longest single wait before a retry.
  static const Duration max429Delay = Duration(seconds: 60);

  /// Total POST attempts to AI providers in this app session (retries included).
  static final ValueNotifier<int> requestCount = ValueNotifier(0);

  /// How many of those attempts got HTTP 429.
  static final ValueNotifier<int> rateLimitedCount = ValueNotifier(0);

  /// Non-null while waiting to retry after a 429. UI may show it.
  static final ValueNotifier<RateLimitWait?> rateLimitWait = ValueNotifier(
    null,
  );

  /// Keeps every provider under its requests-per-minute limit.
  static final RequestPacer pacer = RequestPacer();

  static final List<RateLimitWait> _waits = [];

  /// Shows [wait] in the UI while sleeping. Several agents may wait at once;
  /// the banner stays until the last one is done.
  static Future<void> _waitVisibly(RateLimitWait wait) async {
    _waits.add(wait);
    rateLimitWait.value = wait;
    try {
      await sleep(wait.delay);
    } finally {
      _waits.remove(wait);
      rateLimitWait.value = _waits.isEmpty ? null : _waits.last;
    }
  }

  /// Test hook: replaces the real delay.
  @visibleForTesting
  static Future<void> Function(Duration) sleep = Future.delayed;

  /// Backoff for the n-th 429 retry (0-based) when the server gives no hint:
  /// 5s, 10s, 20s, 40s (capped by [max429Delay]).
  static Duration backoff429(int retry) {
    final s = 5 * (1 << retry);
    return Duration(seconds: math.min(s, max429Delay.inSeconds));
  }

  /// Retries a request on 429 / timeout / connection error with exponential backoff.
  /// MIMI AI: 429 gets its own longer backoff (uses the server's suggested
  /// delay when given) and is not retried when the daily quota is used up.
  static Future<Response> retryPost(
    String url, {
    required Map<String, String> headers,
    required dynamic data,
    ResponseType? responseType,
    Duration? receiveTimeout,
    int maxRetries = 3,
  }) async {
    var retries429 = 0;
    for (var attempt = 0; ; attempt++) {
      final queueDelay = pacer.reserve(url);
      if (queueDelay > Duration.zero) {
        log.i('AiHttp', 'queued ${queueDelay.inSeconds}s (request limit)');
        await _waitVisibly(RateLimitWait.queue(queueDelay));
      }
      try {
        requestCount.value++;
        log.i(
          'AiHttp',
          'request #${requestCount.value} (attempt ${attempt + 1})',
        );
        final resp = await sharedDio.post(
          url,
          options: Options(
            headers: headers,
            responseType: responseType,
            receiveTimeout: receiveTimeout,
          ),
          data: data,
        );
        return resp;
      } on DioException catch (e) {
        if (e.response?.statusCode == 429) {
          rateLimitedCount.value++;
          await _decodeStreamBody(e);
          final server = errorMessageOf(e);
          log.w('AiHttp', '429 #${rateLimitedCount.value}: ${server ?? '-'}');
          if (isDailyQuota429(server) || retries429 >= max429Retries) rethrow;
          var delay = serverRetryDelay(e) ?? backoff429(retries429);
          if (delay > max429Delay) delay = max429Delay;
          retries429++;
          await _waitVisibly(RateLimitWait(retries429, max429Retries, delay));
          continue;
        }
        final status = e.response?.statusCode;
        if (status != null && status >= 400) {
          // Decode streamed error bodies so the UI and log show the server's
          // reason (e.g. Gemini 400 "API key not valid", bad parameter).
          await _decodeStreamBody(e);
          log.w('AiHttp', 'HTTP $status: ${errorMessageOf(e) ?? '-'}');
          rethrow;
        }
        final isNetworkError =
            e.type == DioExceptionType.connectionTimeout ||
            e.type == DioExceptionType.receiveTimeout ||
            e.type == DioExceptionType.connectionError;
        if (attempt < maxRetries - 1 && isNetworkError) {
          await sleep(Duration(seconds: (1 << attempt) + 1));
          continue;
        }
        rethrow;
      }
    }
  }

  /// Streamed requests carry the error body as a byte stream; decode it so
  /// the message (daily quota, retry delay) can be read.
  static Future<void> _decodeStreamBody(DioException e) async {
    final r = e.response;
    final body = r?.data;
    if (r == null || body is! ResponseBody) return;
    try {
      final text = await utf8.decodeStream(body.stream);
      try {
        r.data = jsonDecode(text);
      } catch (_) {
        r.data = text;
      }
    } catch (_) {
      r.data = null;
    }
  }
}

/// 工具执行引擎（OpenAI 和 Anthropic 共享）
Future<List<ToolResult>> executeAllTools(
  List<ToolCall> toolCalls,
  ToolRegistry toolRegistry,
  EventSink<ChatStreamEvent> sink,
) async {
  final batchSw = Stopwatch()..start();
  try {
    final count = toolCalls.length;
    // 整体进度汇总（最高优先级，UI 可据此画总进度条）
    ToolProgressBus.instance.updateDetailed(
      ToolProgressBus.summaryToolName,
      0.0,
      message: currentL10n().toolBatchRunning(count),
    );

    for (final tc in toolCalls) {
      sink.add(ToolStartEvent(
        tc.name,
        id: tc.id,
        concurrentCount: count,
        arguments: tc.arguments,
      ));
    }

    final planCalls = toolCalls.where((tc) => tc.name.startsWith('plan_')).toList();
    final otherCalls = toolCalls.where((tc) => !tc.name.startsWith('plan_')).toList();
    final results = <String, ToolResult>{};
    var done = 0;

    // 单工具执行包装：计时 + 进度汇总（保持原 Future.wait 并发结构不变，
    // 不触碰 delegate_task 阻塞式内核）。
    Future<void> runOne(ToolCall tc) async {
      final sw = Stopwatch()..start();
      results[tc.id] = await toolRegistry.execute(tc);
      done++;
      ToolProgressBus.instance.updateDetailed(
        ToolProgressBus.summaryToolName,
        done / count,
        message: currentL10n().toolBatchProgress(done, count),
      );
      log.d('ToolExec', '${tc.name} took ${sw.elapsedMilliseconds}ms');
      perf.toolTiming(tc.name, sw.elapsedMilliseconds);
    }

    await Future.wait(otherCalls.map(runOne));

    for (final tc in planCalls) {
      await runOne(tc);
    }

    final ordered = <ToolResult>[];
    for (final tc in toolCalls) {
      final result = results[tc.id]!;
      ordered.add(result);
      if (result.failed) {
        sink.add(ToolErrorEvent(tc.id, tc.name, result.content));
      } else {
        sink.add(ToolDoneEvent(tc.id, tc.name));
      }
      if ((tc.name == 'generate_image' ||
              tc.name == 'generate_video' ||
              tc.name == 'browser_screenshot') &&
          result.content.isNotEmpty &&
          !result.failed) {
        sink.add(ToolMediaEvent(result.content));
      }
      if (tc.name.startsWith('plan_') && result.content.isNotEmpty && !result.failed) {
        final planTool = toolRegistry.get(tc.name);
        TaskPlan? plan;
        plan = (planTool as PlanStoreHolder?)?.store.currentPlan;
        if (plan != null) {
          sink.add(TaskPlanEvent(
            title: plan.title,
            verified: plan.verified,
            tasks: plan.tasks
                .map((t) => TaskPlanItem(
                      id: t.id,
                      title: t.title,
                      done: t.status == TaskStatus.done,
                      inProgress: t.status == TaskStatus.inProgress,
                    ))
                .toList(),
          ));
        }
      }
    }

    ToolProgressBus.instance.clear();
    log.d('ToolExec', 'Batch finished: $count tools, total ${batchSw.elapsedMilliseconds}ms');
    perf.toolBatch(count, batchSw.elapsedMilliseconds);
    return ordered;
  } finally {
    sink.close();
  }
}
