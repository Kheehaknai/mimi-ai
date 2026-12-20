import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:personal_agent_app/core/agent_colors.dart';
import 'package:personal_agent_app/core/service_locator.dart';
import 'package:personal_agent_app/core/studio_roster.dart';
import 'package:personal_agent_app/l10n/app_localizations.dart';
import 'package:personal_agent_app/models/agent.dart';
import 'package:personal_agent_app/models/agent_group.dart';
import 'package:personal_agent_app/screens/main_shell.dart';
import 'package:personal_agent_app/services/agent_group_storage.dart';
import 'package:personal_agent_app/services/agent_storage.dart';
import 'package:personal_agent_app/widgets/agent_group/group_chat_screen.dart';
import 'package:personal_agent_app/widgets/agent_group/quick_start_cards.dart';
import 'package:personal_agent_app/widgets/ai_settings.dart';

final _member = Agent(id: 'a1', name: 'Bot', avatar: 'B', role: 'helper');
final _studio = AgentGroup(
  id: 'studio1',
  name: StudioRoster.groupName,
  agentIds: ['a1'],
);

class FakeAISettings extends AISettings {
  @override
  Future<void> load() async {
    // 跳过文件 IO，保持测试隔离
  }
}

class _FakeStudioStorage implements AgentGroupStorage {
  @override
  Future<List<AgentGroup>> loadAll() async => [_studio];

  @override
  Future<void> save(AgentGroup g) async {}

  @override
  Future<void> delete(String id) async {}

  @override
  AgentGroup? byId(String id) => id == _studio.id ? _studio : null;

  @override
  void clearCache() {}
}

class _FakeAgentStorage implements AgentStorage {
  @override
  Future<List<Agent>> loadAll() async => [_member];

  @override
  Future<Agent> add(Agent a) async => a;

  @override
  Future<void> update(Agent a) async {}

  @override
  Future<void> remove(String id) async {}

  @override
  Agent? byId(String id) => id == _member.id ? _member : null;

  @override
  Agent? byName(String name) => name == _member.name ? _member : null;

  @override
  void clearCache() {}
}

void main() {
  testWidgets(
      'Office "command team" button opens the MIMI Studio group chat with quick-start cards',
      (tester) async {
    TestWidgetsFlutterBinding.ensureInitialized();
    await resetDependencies();
    await configureDependencies();
    addTearDown(() async => await resetDependencies());
    getIt.unregister<AISettings>();
    getIt.registerSingleton<AISettings>(FakeAISettings());
    getIt.unregister<AgentGroupStorage>();
    getIt.registerSingleton<AgentGroupStorage>(_FakeStudioStorage());
    getIt.unregister<AgentStorage>();
    getIt.registerSingleton<AgentStorage>(_FakeAgentStorage());

    await tester.pumpWidget(MaterialApp(
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      locale: const Locale('th'),
      theme: ThemeData(extensions: [AgentColors.light()]),
      home: const MainShell(),
    ));
    await tester.pump(const Duration(milliseconds: 500));

    final button = find.byKey(const Key('office-command-team'));
    expect(button, findsOneWidget);
    for (final icon in [Icons.add, Icons.remove, Icons.fit_screen]) {
      final zoom = find.widgetWithIcon(IconButton, icon);
      expect(zoom, findsOneWidget);
      expect(tester.getRect(button).overlaps(tester.getRect(zoom)), isFalse);
    }
    await tester.tap(button);
    await tester.pump(const Duration(milliseconds: 100));
    await tester.pump(const Duration(milliseconds: 800));

    expect(find.byType(GroupChatScreen), findsOneWidget);
    expect(find.byType(QuickStartCards), findsOneWidget);
  });
}
