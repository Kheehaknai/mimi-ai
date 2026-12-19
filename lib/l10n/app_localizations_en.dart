// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'MIMI AI';

  @override
  String get appTagline => 'Your Personal Multi-Agent Assistant';

  @override
  String get settingsLanguage => 'Language';

  @override
  String get settingsLanguageSubtitle => 'Choose the app display language';

  @override
  String get languageThai => 'ไทย';

  @override
  String get languageEnglish => 'English';

  @override
  String get languageSystem => 'Follow system';

  @override
  String get agentStatusIdle => 'Idle';

  @override
  String get agentStatusThinking => 'Thinking';

  @override
  String get agentStatusReplied => 'Replied';

  @override
  String get agentStatusError => 'Error';

  @override
  String get agentStatusTimeout => 'Timed out';

  @override
  String get agentStatusCancelled => 'Stopped';

  @override
  String systemErrorGeneric(String error) {
    return 'Something went wrong: $error';
  }

  @override
  String get systemStopped => 'Stopped by user';

  @override
  String get systemTimeout => 'No response, timed out';

  @override
  String systemGroupJoined(String name) {
    return '$name joined the group';
  }

  @override
  String systemAgentError(String name, String error) {
    return '$name ran into an error: $error';
  }

  @override
  String systemAgentTimeout(String name) {
    return '$name did not respond in time';
  }

  @override
  String systemAgentCancelled(String name) {
    return '$name was stopped';
  }

  @override
  String get privacyFreeTierNotice =>
      'During testing/demo, use fictional data only. The Gemini free tier may use your data to improve its services.';

  @override
  String rateLimitWaiting(int seconds, int attempt, int max) {
    return 'Waiting for quota, retrying in ${seconds}s (attempt $attempt/$max)';
  }

  @override
  String rateLimitFailed(int max) {
    return 'Too many requests (429). Retried $max times without success; please wait a minute and try again.';
  }

  @override
  String get rateLimitDaily =>
      'Daily quota for this model is used up (429). Try again tomorrow or switch model/vendor in Settings.';
}
