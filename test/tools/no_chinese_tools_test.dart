import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:personal_agent_app/tools/tools.dart';

final _cjk = RegExp(r'[\u4e00-\u9fff]');

/// Removes // line comments and /* */ blocks so only code (incl. string literals) is scanned.
String _stripComments(String src) {
  final noBlock = src.replaceAll(RegExp(r'/\*[\s\S]*?\*/'), '');
  return noBlock
      .split('\n')
      .map((l) => l.trimLeft().startsWith('//') ? '' : l)
      .join('\n');
}

void main() {
  group('no Chinese reaches the model or the user from lib/tools', () {
    test('three tools return English text for bad input', () async {
      final planStore = TaskPlanStore();
      final outputs = <String>[
        await PlanCreateTool(planStore).execute({}),
        await PlanStatusTool(planStore).execute({}),
        await FsReadTool().execute({}),
        await ContextDocReadTool().execute({}),
        await SkillReadTool().execute({}),
        await PlanUpdateTool(planStore).execute({}),
        await FsWriteTool().execute({}),
      ];
      for (final o in outputs) {
        expect(o, isNotEmpty);
        expect(_cjk.hasMatch(o), isFalse, reason: 'Chinese in tool output: $o');
      }
    });

    test('tool descriptions and parameter schemas contain no Chinese', () {
      final planStore = TaskPlanStore();
      final tools = <AgentTool>[
        PlanCreateTool(planStore),
        PlanUpdateTool(planStore),
        FsReadTool(),
        FsWriteTool(),
        ContextDocReadTool(),
        ContextDocUpdateTool(),
        SkillListTool(),
        SkillCreateTool(),
        ReminderTool(),
        SaveNoteTool(),
        CalendarAddTool(),
      ];
      for (final t in tools) {
        expect(_cjk.hasMatch(t.description), isFalse, reason: '${t.name} description');
        expect(_cjk.hasMatch(t.parameters.toString()), isFalse, reason: '${t.name} parameters');
      }
    });

    test('no Chinese string literals remain in lib/tools (except native-error matchers)', () {
      // These four lines match error text produced by the Android native layer
      // (WebView), so they stay as logic, not as user-visible text.
      const allowed = {
        'browser_base.dart',
        'browser_interact_tools.dart',
      };
      final offenders = <String>[];
      var allowedCount = 0;
      for (final f in Directory('lib/tools').listSync(recursive: true).whereType<File>()) {
        if (!f.path.endsWith('.dart')) continue;
        final name = f.uri.pathSegments.last;
        final lines = _stripComments(f.readAsStringSync()).split('\n');
        for (var i = 0; i < lines.length; i++) {
          final code = lines[i].split(RegExp(r'\s//')).first;
          if (!_cjk.hasMatch(code)) continue;
          if (allowed.contains(name) && code.contains('contains(')) {
            allowedCount++;
          } else {
            offenders.add('$name:${i + 1}: ${lines[i].trim()}');
          }
        }
      }
      expect(offenders, isEmpty, reason: offenders.join('\n'));
      expect(allowedCount, lessThanOrEqualTo(4));
    });
  });
}
