import 'package:flutter/services.dart' show rootBundle;
import 'package:uuid/uuid.dart';
import '../core/studio_roster.dart';
import '../models/agent.dart';
import '../widgets/agent_group/agent_group_theme.dart' show filterAgentTools;
import 'agent_prompt_history.dart';
import 'storage/app_database.dart';
import 'storage/cached_repository.dart';
import 'storage/sqlite_data_source.dart';

/// Agent store: all user-visible agents (built-in MIMI Studio + custom).
class AgentStorage {
  AgentStorage()
    : _repo = CachedRepository<Agent>(
        dataSource: SqliteDataSource<Agent>(
          table: 'agents',
          db: AppDatabase.instance,
          toJson: (a) => a.toJson(),
          fromJson: (j) => Agent.fromJson(j),
          idOf: (a) => a.id,
        ),
      );

  final CachedRepository<Agent> _repo;

  Future<List<Agent>> loadAll() async {
    final all = await _repo.loadAll();
    all.sort((a, b) => a.name.compareTo(b.name));
    if (all.isEmpty) {
      await _seedIfEmpty();
      return _repo.current;
    }
    await _migrate(all);
    return _repo.current;
  }

  /// Migration: drop write-state tools from stored agents, and bring studio
  /// agents whose prompt the user never edited up to the current persona file.
  Future<void> _migrate(List<Agent> all) async {
    var changed = false;
    for (var i = 0; i < all.length; i++) {
      final filtered = filterAgentTools(all[i].allowedToolNames);
      if (filtered.length != all[i].allowedToolNames.length) {
        all[i] = all[i].copyWith(allowedToolNames: filtered);
        changed = true;
      }
      final prompt = await _updatedPrompt(all[i]);
      if (prompt != null) {
        all[i] = all[i].copyWith(systemPrompt: prompt);
        changed = true;
      }
    }
    if (changed) await _repo.saveAll(all);
  }

  /// The current persona when [a] still holds an older shipped one, else null.
  static Future<String?> _updatedPrompt(Agent a) async {
    final spec = StudioRoster.all.where((s) => s.name == a.name).firstOrNull;
    if (spec == null) return null;
    final stored = promptFingerprint(a.systemPrompt);
    if (!shippedPromptFingerprints[spec.key]!.contains(stored)) return null;
    final current = await _loadPrompt('${spec.key}.md');
    if (current.isEmpty || promptFingerprint(current) == stored) return null;
    return current;
  }

  /// Seeds the 10 MIMI Studio agents on first launch (prompts come from
  /// `assets/agents/<key>.md`). Only runs when the agents table is empty.
  Future<void> _seedIfEmpty() async {
    await _repo.saveAll(await buildSeedAgents());
  }

  /// Builds the 10 seed agents from [StudioRoster]. `vendorId` and `model` are
  /// left empty on purpose: the provider/model chosen in the app is used.
  ///
  /// Only read-only tools are listed (sub-agents cannot use anything else).
  /// `generate_image` / `generate_video` are never allowed: they call a paid
  /// service.
  static Future<List<Agent>> buildSeedAgents() async {
    final seeds = <Agent>[];
    for (final spec in StudioRoster.all) {
      final info = _seedInfo[spec.key]!;
      seeds.add(
        Agent(
          id: const Uuid().v4(),
          name: spec.name,
          role: info.role,
          avatar: info.avatar,
          systemPrompt: await _loadPrompt('${spec.key}.md'),
          vendorId: '',
          model: '',
          allowedToolNames: [...info.tools, if (spec.isCoordinator) 'ask_user'],
          isCoordinator: spec.isCoordinator,
        ),
      );
    }
    return seeds;
  }

  /// Search tools for sub-agents. `tool_search` / `defer_execute_tool` are
  /// deliberately NOT here: `defer_execute_tool` calls the registry without a
  /// second readOnly check, so only the coordinator gets them.
  static const _searchTools = ['searxng_search', 'tavily_search', 'web_fetch'];

  static const Map<String, _SeedInfo> _seedInfo = {
    'serve': _SeedInfo(
      role:
          'ผู้ประสานงานหลัก ต้อนรับ ซักถามความต้องการ ส่งงานให้ทีม และสรุปผลให้ผู้ใช้',
      avatar: 'เ',
      tools: [..._searchTools, 'tool_search', 'defer_execute_tool'],
    ),
    'pm': _SeedInfo(
      role: 'แตกคำขอเป็นงานย่อย กำหนดลำดับและเกณฑ์ความสำเร็จ',
      avatar: 'จ',
      tools: _searchTools,
    ),
    'food': _SeedInfo(
      role: 'แนะนำอาหารและร้านอาหารไทยตามรสนิยม งบ และโอกาส',
      avatar: 'อ',
      tools: [..._searchTools, 'location', 'weather'],
    ),
    'travel': _SeedInfo(
      role: 'วางแผนเที่ยวในไทย งบ ฤดูกาล และตารางรายวัน',
      avatar: 'ท',
      tools: [..._searchTools, 'location', 'weather', 'deep_search'],
    ),
    'fortune': _SeedInfo(
      role: 'ดูดวงเพื่อความบันเทิง ราศีสากลร่วมกับความเชื่อแบบไทย',
      avatar: 'ด',
      tools: [],
    ),
    'tcas': _SeedInfo(
      role: 'ให้ข้อมูลภาพรวม TCAS และช่วยวางแผนเตรียมสอบเข้ามหาวิทยาลัย',
      avatar: 'ต',
      tools: _searchTools,
    ),
    'dev': _SeedInfo(
      role: 'เขียนโค้ด เลือกเทคโนโลยี ทำเว็บหน้าเดียวและเครื่องมือเล็ก ๆ',
      avatar: 'พ',
      tools: _searchTools,
    ),
    'graphic': _SeedInfo(
      role:
          'ออกแบบโปสเตอร์ การ์ด อินโฟกราฟิก ส่งมอบ brief prompt ภาพ และ SVG/HTML',
      avatar: 'ก',
      tools: _searchTools,
    ),
    'video': _SeedInfo(
      role:
          'เขียนสคริปต์ storyboard และข้อมูล JSON สำหรับเรนเดอร์คลิปสั้นบนคอมพิวเตอร์',
      avatar: 'ว',
      tools: _searchTools,
    ),
    'qa': _SeedInfo(
      role:
          'ตรวจงานทุกชิ้นก่อนส่งผู้ใช้ ให้ผล ผ่าน/ไม่ผ่าน พร้อมสิ่งที่ต้องแก้',
      avatar: 'ห',
      tools: _searchTools,
    ),
  };

  static Future<String> _loadPrompt(String filename) async {
    try {
      return await rootBundle.loadString('assets/agents/$filename');
    } catch (_) {
      return '';
    }
  }

  Future<Agent> add(Agent a) async {
    await _repo.mutate((all) => all.add(a));
    return a;
  }

  Future<void> update(Agent a) async {
    await _repo.mutate((all) {
      final idx = all.indexWhere((x) => x.id == a.id);
      if (idx >= 0) all[idx] = a;
    });
  }

  Future<void> remove(String id) async {
    await _repo.mutate((all) => all.removeWhere((x) => x.id == id));
  }

  Agent? byId(String id) => _repo.current.where((a) => a.id == id).firstOrNull;

  Agent? byName(String name) =>
      _repo.current.where((a) => a.name == name).firstOrNull;

  void clearCache() => _repo.clearCache();
}

class _SeedInfo {
  final String role;
  final String avatar;
  final List<String> tools;
  const _SeedInfo({
    required this.role,
    required this.avatar,
    required this.tools,
  });
}
