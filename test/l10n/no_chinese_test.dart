import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

final _cjk = RegExp(r'[\u3400-\u9fff\uf900-\ufaff]');

void main() {
  hardcodedLiteralTests();
  Map<String, dynamic> load(String lang) =>
      jsonDecode(File('lib/l10n/app_$lang.arb').readAsStringSync())
          as Map<String, dynamic>;

  test('ARB th/en have identical message keys', () {
    final en = load('en').keys.where((k) => !k.startsWith('@')).toSet();
    final th = load('th').keys.where((k) => !k.startsWith('@')).toSet();
    expect(en.difference(th), isEmpty, reason: 'missing in th');
    expect(th.difference(en), isEmpty, reason: 'missing in en');
  });

  for (final lang in ['en', 'th']) {
    test('ARB $lang contains no Chinese characters', () {
      final bad = <String>[];
      load(lang).forEach((k, v) {
        if (v is String && _cjk.hasMatch(v)) bad.add(k);
      });
      expect(bad, isEmpty);
    });
  }

  test('user-facing Dart code outside lib/tools has no Chinese literals', () {
    // Allowed: comments, log/debugPrint lines and matching patterns that
    // recognise legacy Chinese input (not displayed to the user).
    const allowed = [
      'prompt_builder.dart',
      'context_doc_service.dart',
      'tts_settings.dart',
      'group_chat_controller.dart',
      'chat_bubble.dart',
      'tts_service_config.dart',
      'ai_settings.dart',
    ];
    final offenders = <String>[];
    for (final e in Directory('lib').listSync(recursive: true)) {
      if (e is! File || !e.path.endsWith('.dart')) continue;
      final p = e.path.replaceAll('\\', '/');
      if (p.contains('lib/tools/')) continue;
      if (allowed.any(p.endsWith)) continue;
      final lines = e.readAsLinesSync();
      for (var i = 0; i < lines.length; i++) {
        final t = lines[i].trim();
        if (t.startsWith('//') || t.startsWith('*') || t.startsWith('/*')) {
          continue;
        }
        if (t.contains('log.') || t.contains('debugPrint')) continue;
        final code = lines[i].split('//').first;
        if (_cjk.hasMatch(code)) offenders.add('$p:${i + 1}');
      }
    }
    expect(offenders, isEmpty);
  });
}

/// Hardcoded user-visible literals must go to ARB. Only technical terms that
/// are the same in Thai and English are allowed.
void hardcodedLiteralTests() {
  const allowed = {
    'Skill & MCP', 'Skill', 'MCP', 'Base URL', 'API Key', 'Voice ID',
    'sk-...', 'https://mcp.example.com', 'https://api.openai.com/v1',
    '[Conversation summary]', // LLM-facing tag, not displayed text
  };
  test('no hardcoded user-visible Thai/English literals outside lib/office and lib/tools', () {
    final pat = RegExp(
      r'''(?:Text|SelectableText)\(\s*(?:const\s+)?(['"])(.*?)\1|(?:title|label|hintText|hint|tooltip|content|subtitle|labelText|helperText|semanticLabel|message):\s*(?:const\s+)?(?:Text\()?(['"])([^'"]*?)\3''',
    );
    final letters = RegExp(r'[A-Za-z\u0e00-\u0e7f]{2,}');
    final bad = <String>[];
    for (final e in Directory('lib').listSync(recursive: true)) {
      if (e is! File || !e.path.endsWith('.dart')) continue;
      final p = e.path.replaceAll('\\', '/');
      if (p.startsWith('lib/office') ||
          p.startsWith('lib/tools') ||
          p.contains('app_localizations')) {
        continue;
      }
      final lines = e.readAsLinesSync();
      for (var i = 0; i < lines.length; i++) {
        final t = lines[i].trim();
        if (t.startsWith('//') || t.startsWith('*') || t.startsWith('/*')) {
          continue;
        }
        if (lines[i].contains('log.') || lines[i].contains('debugPrint')) {
          continue;
        }
        for (final m in pat.allMatches(lines[i])) {
          final s = m.group(2) ?? m.group(4) ?? '';
          final stripped = s.replaceAll(RegExp(r'\$\{[^}]*\}|\$\w+'), '');
          if (letters.hasMatch(stripped) && !allowed.contains(s)) {
            bad.add('$p:${i + 1}: $s');
          }
        }
      }
    }
    expect(bad, isEmpty);
  });
}
