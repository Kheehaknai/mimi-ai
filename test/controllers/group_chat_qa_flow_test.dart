import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:personal_agent_app/core/service_locator.dart';
import 'package:personal_agent_app/core/studio_roster.dart';
import 'package:personal_agent_app/models/agent.dart';
import 'package:personal_agent_app/models/agent_group.dart';
import 'package:personal_agent_app/services/agent_activity_hub.dart';
import 'package:personal_agent_app/services/agent_group_storage.dart';
import 'package:personal_agent_app/services/agent_storage.dart';
import 'package:personal_agent_app/services/ai_service_base.dart';
import 'package:personal_agent_app/services/connectivity_service.dart';
import 'package:personal_agent_app/widgets/agent_group/group_chat_controller.dart';
import 'package:personal_agent_app/widgets/agent_group/qa_flow.dart';
import 'package:personal_agent_app/widgets/ai_settings.dart';
import 'package:personal_agent_app/widgets/vendor_config.dart';

final _serve = StudioRoster.serve.name;
final _food = StudioRoster.food.name;
final _qa = StudioRoster.qa.name;
final _agents = [
  Agent(id: 'serve', name: _serve, role: 'COORDINATOR', isCoordinator: true),
  Agent(id: 'food', name: _food, role: 'FOOD'),
  Agent(id: 'qa', name: _qa, role: 'QA'),
];
final _group = AgentGroup(
  id: 'g1',
  name: StudioRoster.groupName,
  agentIds: ['serve', 'food', 'qa'],
  messages: const [],
);

/// Answers in order: a (agent, brief) pair is a delegate_task call, a String
/// is plain text.
class _Script implements HttpClientAdapter {
  final List<Object> replies;
  final bodies = <String>[];
  _Script(this.replies);

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    final reply = replies[bodies.length];
    bodies.add(jsonEncode(options.data));
    final message = reply is (String, String)
        ? {
            'content': '',
            'tool_calls': [
              {
                'id': 'call_${bodies.length}',
                'type': 'function',
                'function': {
                  'name': 'delegate_task',
                  'arguments': jsonEncode({
                    'agent': reply.$1,
                    'brief': reply.$2,
                  }),
                },
              },
            ],
          }
        : {'content': reply};
    if (options.responseType == ResponseType.stream) {
      return ResponseBody.fromString(
        'data: ${jsonEncode({
          'choices': [
            {'delta': message},
          ],
        })}\n\ndata: [DONE]\n\n',
        200,
        headers: {
          'content-type': ['text/event-stream'],
        },
      );
    }
    return ResponseBody.fromString(
      jsonEncode({
        'choices': [
          {'message': message},
        ],
      }),
      200,
      headers: {
        'content-type': ['application/json'],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

void main() {
  late HttpClientAdapter originalAdapter;

  setUp(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    await resetDependencies();
    await configureDependencies();
    getIt.unregister<AISettings>();
    getIt.registerSingleton<AISettings>(FakeAISettings());
    getIt.unregister<AgentGroupStorage>();
    getIt.registerSingleton<AgentGroupStorage>(_FakeGroupStorage());
    getIt.unregister<AgentStorage>();
    getIt.registerSingleton<AgentStorage>(_FakeAgentStorage());
    getIt.unregister<ConnectivityService>();
    getIt.registerSingleton<ConnectivityService>(FakeConnectivity());
    originalAdapter = AiHttpClient.sharedDio.httpClientAdapter;
    AiHttpClient.pacer.reset();
    AiHttpClient.sleep = (_) async {};
  });

  tearDown(() async {
    AiHttpClient.sharedDio.httpClientAdapter = originalAdapter;
    AiHttpClient.sleep = Future.delayed;
    await resetDependencies();
  });

  Future<(_Script, GroupChatController)> run(List<Object> replies) async {
    final script = _Script(replies);
    AiHttpClient.sharedDio.httpClientAdapter = script;
    final c = GroupChatController(groupId: 'g1');
    await c.load();
    await c.send('ขอเมนูเย็นงบ 100');
    return (script, c);
  }

  test('QA rejects, the app sends the work back by itself, QA passes', () async {
    final fail = 'ผลตรวจ: ไม่ผ่าน\nแผนกที่ต้องแก้: $_food';
    final (script, c) = await run([
      (_food, 'คิดเมนู'),
      'DRAFT-ONE 150 บาท',
      (_qa, 'ตรวจเมนู'),
      fail,
      'DRAFT-TWO 80 บาท',
      'ผลตรวจ: ผ่าน',
      'เสร็จแล้วค่ะ',
    ]);

    expect(script.bodies, hasLength(7));
    // The reminder is the coordinator's last message, never a sub-agent's.
    final first = (jsonDecode(script.bodies[0]) as Map)['messages'] as List;
    expect(first.last['content'], contains('MUST be a delegate_task call'));
    expect(script.bodies[1], isNot(contains('MUST be a delegate_task call')));
    // QA sees the real work, and only the newest version on the second pass.
    expect(script.bodies[3], contains('DRAFT-ONE'));
    expect(script.bodies[5], contains('DRAFT-TWO'));
    expect(script.bodies[5], isNot(contains('DRAFT-ONE')));
    expect(script.bodies[2], contains('Not reviewed yet'));
    // The specialist gets its old work and the review.
    expect(script.bodies[4], contains('QA rejected your work'));
    expect(script.bodies[4], contains('DRAFT-ONE'));
    expect(script.bodies[4], contains('QA verdict: FAIL'));
    // The coordinator gets the newest work and the verdict.
    expect(script.bodies[6], contains('DRAFT-TWO'));
    expect(script.bodies[6], contains('QA verdict: PASS'));
    expect(c.messages.last.text, 'เสร็จแล้วค่ะ');

    final tasks = getIt<AgentActivityHub>().tasks;
    expect(tasks.map((t) => t.agentId), ['food', 'qa', 'food', 'qa']);
    expect(tasks.map((t) => t.attempt), [1, 1, 2, 1]);
    expect(tasks.map((t) => t.verdict), [
      null,
      QaVerdict.fail,
      null,
      QaVerdict.pass,
    ]);
    expect(tasks.map((t) => t.state).toSet(), {TaskState.done});
  });

  test('a third rework is refused without spending a request', () async {
    final fail = 'ผลตรวจ: ไม่ผ่าน\nแผนกที่ต้องแก้: $_food';
    final (script, _) = await run([
      (_food, 'งาน'),
      'งานรอบ 0',
      (_qa, 'ตรวจ'),
      fail,
      // Automatic rework, rejected again: from here the coordinator decides.
      'งานรอบ 1',
      fail,
      (_food, 'งาน'),
      'งานรอบ 2',
      (_qa, 'ตรวจ'),
      fail,
      (_food, 'ลองอีก'),
      'ยังไม่ผ่านค่ะ',
    ]);
    expect(script.bodies, hasLength(12));
    expect(script.bodies.last, contains('Rework limit (2) reached'));
    expect(getIt<AgentActivityHub>().tasks, hasLength(6));
  });
}

class FakeAISettings extends AISettings {
  FakeAISettings() {
    vendors = [
      VendorConfig(
        id: 'v1',
        name: 'Test',
        apiKey: 'sk-test',
        baseUrl: 'https://fake.test/v1',
        model: 'test-model',
      ),
    ];
    selectedVendorId = 'v1';
    thinkingEffort = 'medium';
    contextWindowSize = 256000;
  }

  @override
  Future<void> load() async {}
}

class _FakeGroupStorage implements AgentGroupStorage {
  @override
  Future<List<AgentGroup>> loadAll() async => [_group];

  @override
  Future<void> save(AgentGroup g) async {}

  @override
  Future<void> delete(String id) async {}

  @override
  AgentGroup? byId(String id) => id == _group.id ? _group : null;

  @override
  void clearCache() {}
}

class _FakeAgentStorage implements AgentStorage {
  @override
  Future<List<Agent>> loadAll() async => _agents;

  @override
  Future<Agent> add(Agent a) async => a;

  @override
  Future<void> update(Agent a) async {}

  @override
  Future<void> remove(String id) async {}

  @override
  Agent? byId(String id) => _agents.where((a) => a.id == id).firstOrNull;

  @override
  Agent? byName(String name) =>
      _agents.where((a) => a.name == name).firstOrNull;

  @override
  void clearCache() {}
}

class FakeConnectivity extends ConnectivityService {
  @override
  Future<bool> check() async => true;
}
