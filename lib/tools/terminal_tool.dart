import '../platform/terminal_channel.dart';
import '../services/log_service.dart';
import 'base_tool.dart';
import 'plugin_registry.dart';
import 'tool_registry.dart';

/// 终端工具基础类：统一持有 [TerminalChannel]，execute 委托给原生宿主。
abstract class TerminalBaseTool extends AgentTool {
  final TerminalChannel channel;

  TerminalBaseTool(this.channel);

  @override
  bool get readOnly => false;
}

/// 在终端沙箱执行一条 shell 命令并返回输出（AI 自动化用，无头执行）。
class TerminalRunTool extends TerminalBaseTool {
  TerminalRunTool(super.channel);
  @override
  String get name => 'terminal_run';
  @override
  String get description =>
      'Run one shell command in the terminal sandbox (Android user-space PRoot + bundled Ubuntu), '
      'returning stdout, exit code and state (state is OK/TIMEOUT/EXECUTION_ERROR etc.). '
      'Useful for running scripts, calling Linux commands, compiling/running programs and reading/writing files inside the sandbox. '
      'Each command runs once and headless; the cd directory and environment variables of the previous command are not kept.';
  @override
  Map<String, dynamic> get parameters => {
        'type': 'object',
        'properties': {
          'command': {
            'type': 'string',
            'description': 'Shell command to run, e.g. "ls -la /workspace" or "python3 --version"',
          },
          'timeoutMs': {
            'type': 'integer',
            'description': 'Timeout in milliseconds, default 30000 (30 s); raise it for long tasks',
          },
        },
        'required': ['command'],
      };
  @override
  Future<String> execute(Map<String, dynamic> args) async {
    final command = (args['command'] as String?)?.trim() ?? '';
    if (command.isEmpty) return 'Error: command is empty';
    final timeoutMs = (args['timeoutMs'] as int?) ?? 30000;
    try {
      final r = await channel.exec(command, timeoutMs: timeoutMs);
      final buf = StringBuffer();
      buf.writeln('State: ${r.state}  Exit code: ${r.exitCode}');
      if (r.error.isNotEmpty) buf.writeln('Error: ${r.error}');
      buf.writeln('---- Output ----');
      final out = r.output.trim();
      buf.write(out.isEmpty ? '(no output)' : out);
      return buf.toString();
    } on TerminalException catch (e) {
      log.e('Terminal', e.message, e.cause);
      return 'Terminal execution failed: ${e.message}';
    }
  }
}

/// 检查终端沙箱是否就绪（PRoot + Ubuntu 环境已初始化）。
class TerminalStatusTool extends TerminalBaseTool {
  TerminalStatusTool(super.channel);
  @override
  String get name => 'terminal_status';
  @override
  bool get readOnly => true;
  @override
  String get description => 'Check whether the terminal sandbox is ready (whether PRoot + Ubuntu initialisation has finished). Read-only; can be called at any time.';
  @override
  Map<String, dynamic> get parameters => const {
        'type': 'object',
        'properties': <String, dynamic>{},
        'required': <String>[],
      };
  @override
  Future<String> execute(Map<String, dynamic> args) async {
    try {
      final res = await channel.ensureReady();
      if (res.ready) return 'Terminal sandbox is ready';
      final diag = res.diag.isNotEmpty ? '\nDiagnostics: ${res.diag}' : '';
      return 'Terminal sandbox is not ready$diag';
    } on TerminalException catch (e) {
      log.e('Terminal', e.message, e.cause);
      return 'Terminal sandbox unavailable: ${e.message}';
    }
  }
}

/// 终端能力插件：把终端工具注入会话 ToolRegistry。
class TerminalToolsPlugin extends AppPlugin {
  final TerminalChannel channel;

  TerminalToolsPlugin([TerminalChannel? channel])
      : channel = channel ?? TerminalChannel();

  @override
  String get id => 'terminal';

  @override
  Future<void> init() async {}

  @override
  void provideTools(ToolRegistry registry) {
    if (!registry.has('terminal_status')) {
      registry.register(TerminalStatusTool(channel));
    }
    if (!registry.has('terminal_run')) {
      registry.register(TerminalRunTool(channel));
    }
  }
}
