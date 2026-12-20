import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:personal_agent_app/models/agent.dart';
import 'package:personal_agent_app/models/chat_message.dart';
import 'package:personal_agent_app/services/agent_runner.dart';
import 'package:personal_agent_app/services/ai_service_base.dart';
import 'package:personal_agent_app/services/chat_stream_event.dart';
import 'package:personal_agent_app/tools/tools.dart';
import 'package:personal_agent_app/widgets/agent_group/group_chat_runner.dart';
import 'package:personal_agent_app/widgets/vendor_config.dart';

/// Runner whose stream is driven by the test.
class _ScriptedRunner extends AgentRunner {
  _ScriptedRunner(this.controller) : super(baseRegistry: ToolRegistry());
  final StreamController<ChatStreamEvent> controller;

  @override
  Stream<ChatStreamEvent> run({
    required Agent agent,
    required VendorConfig vendor,
    required List<ChatMessage> groupMessages,
    List<String> memberNames = const [],
    Map<String, String> speakerNames = const {},
    Map<String, String> memberRoles = const {},
    String groupName = '',
    String groupDesc = '',
    String thinkingEffort = 'medium',
    List<AgentTool>? dispatchTools,
    bool isGroupChat = false,
  }) => controller.stream;
}

const _tick = Duration(milliseconds: 10);

void main() {
  setUp(() {
    debugAgentRunTick = _tick;
    debugAgentRunTimeout = const Duration(milliseconds: 200);
    debugAgentRunWallCap = const Duration(seconds: 5);
    AiHttpClient.rateLimitWait.value = null;
  });

  tearDown(() {
    debugAgentRunTick = const Duration(seconds: 1);
    debugAgentRunTimeout = const Duration(seconds: 180);
    debugAgentRunWallCap = const Duration(minutes: 15);
    AiHttpClient.rateLimitWait.value = null;
    expect(ActiveTimeout.liveCount, 0, reason: 'run timer leaked');
  });

  group('ActiveTimeout', () {
    test('fires after the active budget', () async {
      final sw = Stopwatch()..start();
      final t = ActiveTimeout(
        const Duration(milliseconds: 100),
        wallCap: const Duration(seconds: 5),
        tick: _tick,
      );
      await t.future;
      expect(sw.elapsedMilliseconds, greaterThanOrEqualTo(90));
      expect(ActiveTimeout.liveCount, 0);
    });

    test('does not count while paused, resumes after', () async {
      var paused = true;
      final t = ActiveTimeout(
        const Duration(milliseconds: 100),
        isPaused: () => paused,
        wallCap: const Duration(seconds: 5),
        tick: _tick,
      );
      var fired = false;
      t.future.then((_) => fired = true);
      await Future.delayed(const Duration(milliseconds: 250));
      expect(fired, isFalse, reason: 'paused time must not count');
      expect(t.activeElapsed, Duration.zero);
      paused = false;
      await t.future;
      expect(fired, isTrue);
    });

    test('does not count while waiting for a 429 retry', () async {
      AiHttpClient.rateLimitWait.value = const RateLimitWait(
        1,
        4,
        Duration(seconds: 5),
      );
      final t = ActiveTimeout(
        const Duration(milliseconds: 100),
        wallCap: const Duration(seconds: 5),
        tick: _tick,
      );
      await Future.delayed(const Duration(milliseconds: 200));
      expect(t.activeElapsed, Duration.zero);
      AiHttpClient.rateLimitWait.value = null;
      await t.future;
    });

    test('wall-clock cap fires even when paused forever', () async {
      final t = ActiveTimeout(
        const Duration(seconds: 10),
        isPaused: () => true,
        wallCap: const Duration(milliseconds: 150),
        tick: _tick,
      );
      await t.future.timeout(const Duration(seconds: 2));
    });

    test('cancel stops the timer and is idempotent', () {
      final t = ActiveTimeout(
        const Duration(seconds: 10),
        wallCap: const Duration(seconds: 10),
        tick: _tick,
      );
      expect(ActiveTimeout.liveCount, 1);
      t.cancel();
      t.cancel();
      expect(ActiveTimeout.liveCount, 0);
    });
  });

  group('runGroupAgentMessage cancels its timer on every exit', () {
    late StreamController<ChatStreamEvent> events;

    Future<(String, ChildOutcome)> run({
      Completer<void>? abort,
      bool Function()? pause,
    }) => runGroupAgentMessage(
      agent: Agent(id: 'a', name: 'ที่ปรึกษาท่องเที่ยว'),
      vendors: [
        VendorConfig(
          id: 'v',
          name: 'Test',
          apiKey: 'k',
          baseUrl: 'https://example.invalid',
          model: 'm',
        ),
      ],
      selectedVendor: null,
      thinkingEffort: 'low',
      history: const [],
      memberNames: const [],
      speakerNames: const {},
      memberRoles: const {},
      groupName: 'g',
      groupDesc: '',
      placeholder: ChatMessage(text: '', isUser: false, isStreaming: true),
      runner: _ScriptedRunner(events),
      activeSubs: [],
      onScroll: () {},
      onChanged: () {},
      abortSignal: abort,
      pauseTimeout: pause,
    );

    setUp(() => events = StreamController<ChatStreamEvent>());

    test('normal finish', () async {
      final f = run();
      events.add(const TextChunkEvent('สวัสดี'));
      await events.close();
      final (_, outcome) = await f;
      expect(outcome, ChildOutcome.ok);
      expect(ActiveTimeout.liveCount, 0);
    });

    test('stopped by the user', () async {
      final abort = Completer<void>();
      final f = run(abort: abort);
      await Future.delayed(const Duration(milliseconds: 30));
      abort.complete();
      final (_, outcome) = await f;
      expect(outcome, ChildOutcome.cancelled);
      expect(ActiveTimeout.liveCount, 0);
    });

    test('stream error', () async {
      final f = run();
      events.addError(StateError('boom'));
      final (_, outcome) = await f;
      expect(outcome, ChildOutcome.error);
      expect(ActiveTimeout.liveCount, 0);
    });

    test('timeout', () async {
      final (_, outcome) = await run();
      expect(outcome, ChildOutcome.timeout);
      expect(ActiveTimeout.liveCount, 0);
    });

    test('paused coordinator does not time out while a child runs', () async {
      var childRunning = true;
      final f = run(pause: () => childRunning);
      await Future.delayed(const Duration(milliseconds: 400)); // > budget
      expect(ActiveTimeout.liveCount, 1, reason: 'still waiting');
      childRunning = false;
      events.add(const TextChunkEvent('done'));
      await events.close();
      final (_, outcome) = await f;
      expect(outcome, ChildOutcome.ok);
    });
  });
}
