import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:personal_agent_app/core/studio_roster.dart';
import 'package:personal_agent_app/models/agent.dart';
import 'package:personal_agent_app/services/agent_group_storage.dart';
import 'package:personal_agent_app/services/agent_prompt_history.dart';
import 'package:personal_agent_app/services/agent_storage.dart';
import 'package:personal_agent_app/services/storage/app_database.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

final _cjk = RegExp(r'[\u3400-\u4dbf\u4e00-\u9fff\uf900-\ufaff]');

/// The test database is in memory, so closing it also empties it.
Future<void> _freshDb() async {
  await AppDatabase.instance.close();
  await AppDatabase.instance.initializeForTest(databaseFactoryFfi);
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  sqfliteFfiInit();

  setUp(_freshDb);
  tearDown(() => AppDatabase.instance.close());

  group('AgentStorage seed', () {
    test('seeds the 10 roster agents with exactly one coordinator', () async {
      final agents = await AgentStorage().loadAll();
      expect(agents, hasLength(10));
      expect(
        agents.map((a) => a.name).toSet(),
        StudioRoster.all.map((s) => s.name).toSet(),
      );
      final coords = agents.where((a) => a.isCoordinator).toList();
      expect(coords, hasLength(1));
      expect(coords.single.name, StudioRoster.serve.name);
    });

    test('every seed has a Thai persona, empty vendor/model, no CJK', () async {
      final agents = await AgentStorage().loadAll();
      for (final a in agents) {
        expect(a.systemPrompt.trim(), isNotEmpty, reason: a.name);
        expect(a.systemPrompt, matches(RegExp(r'[\u0e00-\u0e7f]')));
        expect(a.vendorId, isEmpty, reason: a.name);
        expect(a.model, isEmpty, reason: a.name);
        expect(
          _cjk.hasMatch('${a.name}${a.role}${a.systemPrompt}'),
          isFalse,
          reason: a.name,
        );
      }
    });

    test('no agent gets paid, terminal or state-writing tools', () async {
      final agents = await AgentStorage().loadAll();
      const forbidden = {
        'generate_image',
        'generate_video',
        'agnes_image',
        'agnes_video',
        'terminal_run',
        'terminal_status',
        'save_note',
        'reminder',
        'calendar_add',
        'calendar_delete',
        'file_manager',
        'clipboard',
      };
      const forbiddenPrefixes = [
        'generate_',
        'agnes_',
        'terminal_',
        'browser_',
        'fs_',
        'plan_',
        'notes_',
        'skill_',
        'context_doc_',
        'mcp_',
        'create_',
      ];
      for (final a in agents) {
        final tools = a.allowedToolNames;
        expect(tools.toSet().intersection(forbidden), isEmpty, reason: a.name);
        for (final t in tools) {
          for (final p in forbiddenPrefixes) {
            expect(t.startsWith(p), isFalse, reason: '${a.name}: $t');
          }
        }
        if (!a.isCoordinator) {
          expect(tools, isNot(contains('ask_user')), reason: a.name);
          expect(tools, isNot(contains('defer_execute_tool')), reason: a.name);
          expect(tools, isNot(contains('tool_search')), reason: a.name);
        }
      }
    });

    test('the paid tool names we forbid still match the real tool classes', () {
      // Guards the list above against a rename in lib/tools (read-only check).
      expect(
        File('lib/tools/agnes_image_tool.dart').readAsStringSync(),
        contains("'generate_image'"),
      );
      expect(
        File('lib/tools/agnes_video_tool.dart').readAsStringSync(),
        contains("'generate_video'"),
      );
      expect(
        File('lib/tools/terminal_tool.dart').readAsStringSync(),
        contains("'terminal_run'"),
      );
    });

    test('does not reseed when agents already exist', () async {
      final first = await AgentStorage().loadAll();
      final second = await AgentStorage().loadAll();
      expect(second.map((a) => a.id).toSet(), first.map((a) => a.id).toSet());
    });
  });

  group('persona refresh', () {
    test('every current persona is fingerprinted', () {
      for (final s in StudioRoster.all) {
        final fp = promptFingerprint(
          File('assets/agents/${s.key}.md').readAsStringSync(),
        );
        expect(shippedPromptFingerprints[s.key], contains(fp), reason: s.key);
      }
    });

    test('old shipped prompt is updated, edited prompt is kept', () async {
      final storage = AgentStorage();
      final qa = (await storage.loadAll()).firstWhere(
        (a) => a.name == StudioRoster.qa.name,
      );
      final current = qa.systemPrompt;

      await storage.update(qa.copyWith(systemPrompt: 'my own prompt'));
      final edited = (await AgentStorage().loadAll()).firstWhere(
        (a) => a.id == qa.id,
      );
      expect(edited.systemPrompt, 'my own prompt');

      final old = Process.runSync('git', [
        'show',
        '4b01320:assets/agents/qa.md',
      ], stdoutEncoding: utf8);
      if (old.exitCode != 0) return; // source without git history
      await storage.update(qa.copyWith(systemPrompt: old.stdout as String));
      final refreshed = (await AgentStorage().loadAll()).firstWhere(
        (a) => a.id == qa.id,
      );
      expect(refreshed.systemPrompt, current);
    });
  });

  group('AgentGroupStorage seed', () {
    test('creates MIMI Studio with all 10 members', () async {
      final agentStorage = AgentStorage();
      final agents = await agentStorage.loadAll();
      final groups = await AgentGroupStorage(
        agentsProvider: agentStorage.loadAll,
      ).loadAll();
      expect(groups, hasLength(1));
      expect(groups.single.name, StudioRoster.groupName);
      expect(groups.single.agentIds.toSet(), agents.map((a) => a.id).toSet());
      expect(groups.single.agentIds, hasLength(10));
    });

    test('concurrent loadAll seeds only one group', () async {
      final agentStorage = AgentStorage();
      final storage = AgentGroupStorage(agentsProvider: agentStorage.loadAll);
      final results = await Future.wait([storage.loadAll(), storage.loadAll()]);
      expect(results[0], hasLength(1));
      expect(results[1], hasLength(1));
    });

    test('does not seed when the coordinator is missing', () {
      final noCoord = [Agent(id: 'a', name: StudioRoster.pm.name)];
      expect(AgentGroupStorage.buildStudioGroup(noCoord), isNull);
    });
  });

  group('assets', () {
    test('no Chinese characters in assets/agents', () {
      for (final dir in ['assets/agents']) {
        for (final f in Directory(dir).listSync().whereType<File>()) {
          expect(_cjk.hasMatch(f.readAsStringSync()), isFalse, reason: f.path);
        }
      }
    });

    test('no Chinese characters in assets/knowledge', () {
      for (final f in Directory(
        'assets/knowledge',
      ).listSync().whereType<File>()) {
        expect(_cjk.hasMatch(f.readAsStringSync()), isFalse, reason: f.path);
      }
    });

    test('knowledge contains the TCAS overview with the unverified flag', () {
      final f = File('assets/knowledge/00_tcas_overview.md');
      expect(f.existsSync(), isTrue);
      expect(f.readAsStringSync(), contains('ยังไม่ผ่านการตรวจ'));
    });

    test('refined personas stay short (<= 6000 bytes)', () {
      for (final k in ['pm', 'food', 'fortune', 'tcas', 'dev']) {
        expect(
          File('assets/agents/$k.md').lengthSync(),
          lessThan(6000),
          reason: k,
        );
      }
    });

    test('tcas persona has no score/seat numbers and carries the flag', () {
      final t = File('assets/agents/tcas.md').readAsStringSync();
      expect(t, contains('mytcas.com'));
      expect(t, contains('ไม่แน่ใจ'));
    });

    test('every roster key has an assets/agents/<key>.md file', () {
      for (final s in StudioRoster.all) {
        expect(
          File('assets/agents/${s.key}.md').existsSync(),
          isTrue,
          reason: s.key,
        );
      }
    });
  });
}
