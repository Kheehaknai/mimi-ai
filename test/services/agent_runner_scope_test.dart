import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:personal_agent_app/models/agent.dart';
import 'package:personal_agent_app/services/agent_runner.dart';
import 'package:personal_agent_app/tools/tools.dart';

/// Discoverable test tool that records whether it actually ran.
class _FakeTool extends AgentTool {
  _FakeTool(this.name, {required this.readOnly});

  @override
  final String name;
  @override
  final bool readOnly;
  int runs = 0;

  @override
  String get description => 'fake $name for scope tests';

  @override
  Map<String, dynamic> get parameters => {
    'type': 'object',
    'properties': <String, dynamic>{},
  };

  @override
  Future<String> execute(Map<String, dynamic> args) async {
    runs++;
    return 'ran $name';
  }
}

void main() {
  late ToolRegistry base;
  late _FakeTool writeTool;
  late _FakeTool readTool;
  late AgentRunner runner;

  setUp(() {
    base = ToolRegistry();
    writeTool = _FakeTool('fake_calendar_delete', readOnly: false);
    readTool = _FakeTool('fake_calendar_query', readOnly: true);
    // Same wiring as plugin_registry.dart: shared instances bound to `base`.
    base.register(ToolSearchTool(registry: base));
    base.register(DeferExecuteTool(registry: base));
    base.registerDiscoverable(writeTool);
    base.registerDiscoverable(readTool);
    runner = AgentRunner(baseRegistry: base);
  });

  Agent agent({required bool coordinator, List<String>? tools}) => Agent(
    id: coordinator ? 'c' : 's',
    name: coordinator ? 'น้องเสิร์ฟใจ' : 'ที่ปรึกษาท่องเที่ยว',
    isCoordinator: coordinator,
    allowedToolNames: tools ?? const ['tool_search', 'defer_execute_tool'],
  );

  Future<String> deferCall(ToolRegistry scoped, String target) async {
    final r = await scoped.execute(
      ToolCall(
        id: '1',
        name: 'defer_execute_tool',
        arguments: {'tool_name': target, 'arguments': <String, dynamic>{}},
      ),
    );
    return r.content;
  }

  test('sub-agent cannot run a non-read-only discoverable tool', () async {
    final scoped = runner.scopedRegistryForTest(agent(coordinator: false));
    final out = await deferCall(scoped, writeTool.name);
    expect(writeTool.runs, 0);
    expect(out, isNot(contains('ran ')));
  });

  test('sub-agent can run a read-only discoverable tool', () async {
    final scoped = runner.scopedRegistryForTest(agent(coordinator: false));
    final out = await deferCall(scoped, readTool.name);
    expect(readTool.runs, 1);
    expect(out, 'ran ${readTool.name}');
  });

  test('sub-agent tool_search does not list non-read-only tools', () async {
    final scoped = runner.scopedRegistryForTest(agent(coordinator: false));
    final r = await scoped.execute(
      const ToolCall(
        id: '2',
        name: 'tool_search',
        arguments: {'query': 'fake_calendar'},
      ),
    );
    final names = (jsonDecode(r.content) as List)
        .map((m) => (m as Map)['name'])
        .toList();
    expect(names, contains(readTool.name));
    expect(names, isNot(contains(writeTool.name)));
  });

  test('dispatching coordinator gets discoverable tools without searching', () async {
    final scoped = runner.scopedRegistryForTest(
      agent(coordinator: true),
      dispatchTools: const [],
    );
    expect(scoped.has('tool_search'), isFalse);
    expect(scoped.has('defer_execute_tool'), isFalse);
    final r = await scoped.execute(
      ToolCall(id: '1', name: writeTool.name, arguments: const {}),
    );
    expect(writeTool.runs, 1);
    expect(r.content, 'ran ${writeTool.name}');
  });

  test('a large discoverable set still goes through tool_search', () async {
    for (var i = 0; i < 8; i++) {
      base.registerDiscoverable(_FakeTool('extra_$i', readOnly: true));
    }
    final scoped = runner.scopedRegistryForTest(
      agent(coordinator: true),
      dispatchTools: const [],
    );
    expect(scoped.has('tool_search'), isTrue);
    expect(await deferCall(scoped, writeTool.name), 'ran ${writeTool.name}');
  });

  test('tools without their API key are not offered', () {
    base.register(TavilySearchTool());
    base.register(_FakeTool('web_fetch', readOnly: true));
    final scoped = runner.scopedRegistryForTest(
      agent(coordinator: false, tools: const ['web_fetch', 'tavily_search']),
    );
    expect(scoped.has('tavily_search'), isFalse);
    expect(scoped.has('web_fetch'), isTrue);
  });

  test('sub-agent without them in allowed gets neither tool', () {
    final scoped = runner.scopedRegistryForTest(
      agent(coordinator: false, tools: const ['web_fetch']),
    );
    expect(scoped.has('tool_search'), isFalse);
    expect(scoped.has('defer_execute_tool'), isFalse);
    expect(scoped.has(writeTool.name), isFalse);
    expect(scoped.has(readTool.name), isFalse);
  });
}
