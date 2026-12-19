import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_th.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('th'),
  ];

  /// Application name shown in the title bar and launcher.
  ///
  /// In en, this message translates to:
  /// **'MIMI AI'**
  String get appTitle;

  /// No description provided for @appTagline.
  ///
  /// In en, this message translates to:
  /// **'Your Personal Multi-Agent Assistant'**
  String get appTagline;

  /// No description provided for @settingsLanguage.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get settingsLanguage;

  /// No description provided for @settingsLanguageSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Choose the app display language'**
  String get settingsLanguageSubtitle;

  /// No description provided for @languageThai.
  ///
  /// In en, this message translates to:
  /// **'ไทย'**
  String get languageThai;

  /// No description provided for @languageEnglish.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get languageEnglish;

  /// No description provided for @languageSystem.
  ///
  /// In en, this message translates to:
  /// **'Follow system'**
  String get languageSystem;

  /// No description provided for @agentStatusIdle.
  ///
  /// In en, this message translates to:
  /// **'Idle'**
  String get agentStatusIdle;

  /// No description provided for @agentStatusThinking.
  ///
  /// In en, this message translates to:
  /// **'Thinking'**
  String get agentStatusThinking;

  /// No description provided for @agentStatusReplied.
  ///
  /// In en, this message translates to:
  /// **'Replied'**
  String get agentStatusReplied;

  /// No description provided for @agentStatusError.
  ///
  /// In en, this message translates to:
  /// **'Error'**
  String get agentStatusError;

  /// No description provided for @agentStatusTimeout.
  ///
  /// In en, this message translates to:
  /// **'Timed out'**
  String get agentStatusTimeout;

  /// No description provided for @agentStatusCancelled.
  ///
  /// In en, this message translates to:
  /// **'Stopped'**
  String get agentStatusCancelled;

  /// No description provided for @systemErrorGeneric.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong: {error}'**
  String systemErrorGeneric(String error);

  /// No description provided for @systemStopped.
  ///
  /// In en, this message translates to:
  /// **'Stopped by user'**
  String get systemStopped;

  /// No description provided for @systemTimeout.
  ///
  /// In en, this message translates to:
  /// **'No response, timed out'**
  String get systemTimeout;

  /// No description provided for @systemGroupJoined.
  ///
  /// In en, this message translates to:
  /// **'{name} joined the group'**
  String systemGroupJoined(String name);

  /// No description provided for @systemAgentError.
  ///
  /// In en, this message translates to:
  /// **'{name} ran into an error: {error}'**
  String systemAgentError(String name, String error);

  /// No description provided for @systemAgentTimeout.
  ///
  /// In en, this message translates to:
  /// **'{name} did not respond in time'**
  String systemAgentTimeout(String name);

  /// No description provided for @systemAgentCancelled.
  ///
  /// In en, this message translates to:
  /// **'{name} was stopped'**
  String systemAgentCancelled(String name);

  /// Privacy notice about the free Gemini tier.
  ///
  /// In en, this message translates to:
  /// **'During testing/demo, use fictional data only. The Gemini free tier may use your data to improve its services.'**
  String get privacyFreeTierNotice;

  /// No description provided for @rateLimitWaiting.
  ///
  /// In en, this message translates to:
  /// **'Waiting for quota, retrying in {seconds}s (attempt {attempt}/{max})'**
  String rateLimitWaiting(int seconds, int attempt, int max);

  /// No description provided for @rateLimitFailed.
  ///
  /// In en, this message translates to:
  /// **'Too many requests (429). Retried {max} times without success; please wait a minute and try again.'**
  String rateLimitFailed(int max);

  /// No description provided for @rateLimitDaily.
  ///
  /// In en, this message translates to:
  /// **'Daily quota for this model is used up (429). Try again tomorrow or switch model/vendor in Settings.'**
  String get rateLimitDaily;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'th'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'th':
      return AppLocalizationsTh();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
