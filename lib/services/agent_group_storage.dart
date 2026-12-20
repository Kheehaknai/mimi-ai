import 'package:uuid/uuid.dart';
import '../core/service_locator.dart' show getIt;
import '../core/studio_roster.dart';
import '../models/agent.dart';
import '../models/agent_group.dart';
import 'agent_storage.dart';
import 'storage/app_database.dart';
import 'storage/cached_repository.dart';
import 'storage/sqlite_data_source.dart';

/// Persistent agent groups. Seeds the "MIMI Studio" group when none exist.
class AgentGroupStorage {
  AgentGroupStorage({Future<List<Agent>> Function()? agentsProvider})
    : _agentsProvider =
          agentsProvider ?? (() => getIt<AgentStorage>().loadAll()),
      _repo = CachedRepository<AgentGroup>(
        dataSource: SqliteDataSource<AgentGroup>(
          table: 'agent_groups',
          db: AppDatabase.instance,
          toJson: (g) => g.toJson(),
          fromJson: (j) => AgentGroup.fromJson(j),
          idOf: (g) => g.id,
        ),
      );

  final CachedRepository<AgentGroup> _repo;
  final Future<List<Agent>> Function() _agentsProvider;
  Future<void>? _seeding;

  /// Builds the MIMI Studio group from stored agents, matched by exact team
  /// name. Returns null when the coordinator is missing.
  static AgentGroup? buildStudioGroup(List<Agent> agents) {
    final byName = {for (final a in agents) a.name: a};
    final members = [
      for (final spec in StudioRoster.all)
        if (byName[spec.name] != null) byName[spec.name]!,
    ];
    if (!members.any((a) => a.isCoordinator)) return null;
    return AgentGroup(
      id: const Uuid().v4(),
      name: StudioRoster.groupName,
      description:
          'สตูดิโอไลฟ์สไตล์ครบวงจร มีน้องเสิร์ฟใจเป็นผู้ประสานงาน '
          'และผู้เชี่ยวชาญด้านเที่ยว อาหาร ดวง TCAS กราฟิก วิดีโอ และ QA',
      agentIds: [for (final a in members) a.id],
    );
  }

  /// Creates the default group only while no group exists.
  Future<void> _seedIfEmpty() async {
    try {
      final group = buildStudioGroup(await _agentsProvider());
      if (group != null) await _repo.saveAll([group]);
    } catch (_) {
      // Seeding is best-effort: an empty list is still a valid state.
    }
  }

  Future<List<AgentGroup>> loadAll() async {
    var all = await _repo.loadAll();
    if (all.isEmpty) {
      await (_seeding ??= _seedIfEmpty().whenComplete(() => _seeding = null));
      all = _repo.current;
    }
    all.sort((a, b) => b.updatedAt.compareTo(a.updatedAt));
    return all;
  }

  Future<void> save(AgentGroup g) async {
    g.updatedAt = DateTime.now();
    await _repo.mutate((all) {
      final idx = all.indexWhere((x) => x.id == g.id);
      if (idx >= 0) {
        all[idx] = g;
      } else {
        all.insert(0, g);
      }
      all.sort((a, b) => b.updatedAt.compareTo(a.updatedAt));
    });
  }

  Future<void> delete(String id) async {
    await _repo.mutate((all) => all.removeWhere((g) => g.id == id));
  }

  AgentGroup? byId(String id) =>
      _repo.current.where((g) => g.id == id).firstOrNull;

  void clearCache() => _repo.clearCache();
}
