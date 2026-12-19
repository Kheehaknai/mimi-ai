import 'base_tool.dart';

/// 群聊协调者用于「派活」给子 Agent 的虚拟工具。
///
/// 它不是真正执行外部动作，而是把派活意图交给控制器确定性执行：
/// 控制器收到回调后，把对应子 Agent 在隔离上下文（用户原始需求 + 任务简报）中
/// 跑一次，并把子 Agent 的最终文本作为工具结果回灌给协调者，由协调者决定
/// 继续派活还是汇总。
///
/// 对齐 OpenCode 的 `task` 工具派活模式——「问用户」用自然语言文本输出，
/// 「派活」用工具调用，二者结构性分离，彻底摆脱靠解析 `@名字` 文本派活的脆弱机制。
class DelegateTaskTool extends AgentTool {
  /// 派活回调：由 [GroupChatController] 注入。
  /// [agentName] 为子 Agent 的群内名字；[brief] 为自包含任务简报。
  /// 返回子 Agent 执行后的最终文本（作为工具结果回灌协调者）。
  final Future<String> Function(String agentName, String brief) onDelegate;

  DelegateTaskTool({required this.onDelegate});

  @override
  String get name => 'delegate_task';

  @override
  String get description =>
      'Delegate a subtask to a specific sub-agent. '
      'When you need a sub-agent\'s expertise, call this tool with a self-contained task brief. '
      'The sub-agent works in an isolated context and only sees the user\'s original request and this brief, '
      'so the brief must state what to do, the expected output, and any constraints. '
      'Note: do not delegate by writing @name in natural language — @ is only a mention and triggers nothing; '
      'delegation happens only through this tool. '
      'For several sub-agents, call this tool several times in sequence. '
      'When all needed sub-agents have answered, stop calling this tool and finish with one or two sentences '
      '(tell the user the task is done and highlight the key point) without repeating what the sub-agents said.';

  @override
  Map<String, dynamic> get parameters => {
    'type': 'object',
    'properties': {
      'agent': {
        'type': 'string',
        'description': 'Exact team name of the sub-agent to delegate to (e.g. "Research Agent").',
      },
      'brief': {
        'type': 'string',
        'description': 'Self-contained task brief: what the sub-agent should do, the expected output, and constraints. '
            'The sub-agent cannot see the full team history, so the brief must let it start without asking questions.',
      },
    },
    'required': ['agent', 'brief'],
  };

  @override
  bool get readOnly => true;

  @override
  Future<String> execute(Map<String, dynamic> args) async {
    final agentName = (args['agent'] as String?)?.trim() ?? '';
    final brief = (args['brief'] as String?)?.trim() ?? '';
    if (agentName.isEmpty) {
      return 'Delegation failed: missing "agent" parameter (sub-agent name).';
    }
    if (brief.isEmpty) {
      return 'Delegation failed: missing "brief" parameter (task brief).';
    }
    try {
      return await onDelegate(agentName, brief);
    } catch (e) {
      return 'Delegation error: $e';
    }
  }
}
