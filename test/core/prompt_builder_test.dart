import 'package:flutter_test/flutter_test.dart';
import 'package:personal_agent_app/core/prompt_builder.dart';

void main() {
  group('PromptBuilder.buildMainPrompt 记忆规则', () {
    test('包含 USER.md 维护指引（规则 9）', () {
      final p = PromptBuilder.buildMainPrompt(
        soulContext: '',
        userContext: '',
      );
      expect(p, contains('USER.md'));
      expect(p, contains('context_doc_update'));
    });

    test('包含 MEMORY.md 维护指引（跨会话事实持久化）', () {
      final p = PromptBuilder.buildMainPrompt(
        soulContext: '',
        userContext: '',
      );
      expect(p, contains('MEMORY.md'));
      expect(p, contains('across sessions'));
      expect(p, contains('do not invent'));
    });

    test('包含 AGENT.md 维护指引（规则 12：任务经验沉淀，需 reviewed=true）', () {
      final p = PromptBuilder.buildMainPrompt(
        soulContext: '',
        userContext: '',
      );
      expect(p, contains('AGENT.md'));
      expect(p, contains('reviewed=true'));
      expect(p, contains('SOUL.md'));
    });

    test('首次见面分支包含三个必填问题（称呼 + AI名 + 语气）', () {
      final p = PromptBuilder.buildMainPrompt(
        soulContext: '',
        userContext: '',
        isFirstMeeting: true,
        hasExistingProfile: false,
      );
      expect(p, contains('first_meeting'));
      expect(p, contains('context_doc_update'));
      expect(p, contains('Call the user'));
      expect(p, contains('what they want to call you'));
      expect(p, contains('Tone & style'));
    });

    test('有 persona/user_profile 时注入 persona_constraints', () {
      final p = PromptBuilder.buildMainPrompt(
        soulContext: '# SOUL\n语气：可爱温柔',
        userContext: '# USER\nCall the user: Alex',
      );
      expect(p, contains('persona_constraints'));
      expect(p, contains('You are the character defined in <persona>'));
      expect(p, contains('Call the user'));
      expect(p, contains('Call me'));
    });

    test('空 persona/user_profile 时不注入人格一致性约束', () {
      final p = PromptBuilder.buildMainPrompt(
        soulContext: '',
        userContext: '',
      );
      expect(p, isNot(contains('persona_constraints')));
    });

    test('system 不注入当前时间（保证前缀稳定可缓存）', () {
      final p = PromptBuilder.buildMainPrompt(
        soulContext: '',
        userContext: '',
      );
      expect(p, isNot(contains('Current time')));
    });

    test('currentTimeContext 仍可用（供调用方注入用户消息）', () {
      final s = PromptBuilder.currentTimeContext(DateTime(2026, 7, 9, 13, 44));
      expect(s, contains('2026'));
      expect(s, contains('13:44'));
    });

    test('<role> uses the default name MIMI when "Call me" is not set', () {
      final p = PromptBuilder.buildMainPrompt(
        soulContext: '',
        userContext: '',
      );
      expect(p, contains('You are MIMI, the user\'s personal AI assistant'));
    });

    test('<role> 使用用户指定的 AI 名字', () {
      final p = PromptBuilder.buildMainPrompt(
        soulContext: '',
        userContext: '- Call me: Nova\n- Call the user: Boss',
      );
      expect(p, contains('You are Nova, the user\'s personal AI assistant'));
    });

    test('<role> 占位符时使用默认名', () {
      final p = PromptBuilder.buildMainPrompt(
        soulContext: '',
        userContext: '- Call me: (not set yet)',
      );
      expect(p, contains('You are MIMI, the user\'s personal AI assistant'));
    });

    test('<role> still reads the legacy Chinese "怎么叫我" field', () {
      final p = PromptBuilder.buildMainPrompt(
        soulContext: '',
        userContext: '- 怎么叫我：小辣椒',
      );
      expect(p, contains('You are 小辣椒, the user\'s personal AI assistant'));
    });

    test('includes the Thai/English language rules', () {
      final p = PromptBuilder.buildMainPrompt(soulContext: '', userContext: '');
      expect(p, contains('<language>'));
      expect(p, contains('Thai message → reply in Thai'));
      expect(p, contains('English message → reply in English'));
    });
  });
}
