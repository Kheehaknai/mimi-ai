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

  /// No description provided for @officeTaskMonitorTitle.
  ///
  /// In en, this message translates to:
  /// **'Task Monitor'**
  String get officeTaskMonitorTitle;

  /// No description provided for @officeTitle.
  ///
  /// In en, this message translates to:
  /// **'Office'**
  String get officeTitle;

  /// No description provided for @officeMockBadge.
  ///
  /// In en, this message translates to:
  /// **'MOCK'**
  String get officeMockBadge;

  /// No description provided for @officeMockBanner.
  ///
  /// In en, this message translates to:
  /// **'MOCK — sample data, not real tasks (the team has no tasks yet)'**
  String get officeMockBanner;

  /// No description provided for @officeAgentsHeader.
  ///
  /// In en, this message translates to:
  /// **'Team status'**
  String get officeAgentsHeader;

  /// No description provided for @officeTasksHeader.
  ///
  /// In en, this message translates to:
  /// **'Tasks'**
  String get officeTasksHeader;

  /// No description provided for @officeNoTasks.
  ///
  /// In en, this message translates to:
  /// **'No tasks yet'**
  String get officeNoTasks;

  /// No description provided for @officeStatusUnknown.
  ///
  /// In en, this message translates to:
  /// **'Unknown'**
  String get officeStatusUnknown;

  /// No description provided for @officeStarted.
  ///
  /// In en, this message translates to:
  /// **'Started'**
  String get officeStarted;

  /// No description provided for @officeFinished.
  ///
  /// In en, this message translates to:
  /// **'Finished'**
  String get officeFinished;

  /// No description provided for @officeDuration.
  ///
  /// In en, this message translates to:
  /// **'Took'**
  String get officeDuration;

  /// No description provided for @officeResult.
  ///
  /// In en, this message translates to:
  /// **'Result'**
  String get officeResult;

  /// No description provided for @officeError.
  ///
  /// In en, this message translates to:
  /// **'Error'**
  String get officeError;

  /// No description provided for @officeRunning.
  ///
  /// In en, this message translates to:
  /// **'running'**
  String get officeRunning;

  /// No description provided for @officeRequests.
  ///
  /// In en, this message translates to:
  /// **'AI requests'**
  String get officeRequests;

  /// No description provided for @officeVerdictPass.
  ///
  /// In en, this message translates to:
  /// **'QA passed'**
  String get officeVerdictPass;

  /// No description provided for @officeVerdictFail.
  ///
  /// In en, this message translates to:
  /// **'QA failed'**
  String get officeVerdictFail;

  /// No description provided for @officeRework.
  ///
  /// In en, this message translates to:
  /// **'Sent back — rework #{count}'**
  String officeRework(int count);

  /// No description provided for @officeAttempt.
  ///
  /// In en, this message translates to:
  /// **'Attempt'**
  String get officeAttempt;

  /// No description provided for @officeCurrentTask.
  ///
  /// In en, this message translates to:
  /// **'Current task'**
  String get officeCurrentTask;

  /// No description provided for @officeLastTask.
  ///
  /// In en, this message translates to:
  /// **'Last task'**
  String get officeLastTask;

  /// No description provided for @officeNothingYet.
  ///
  /// In en, this message translates to:
  /// **'No task yet'**
  String get officeNothingYet;

  /// No description provided for @officeAgentIdle.
  ///
  /// In en, this message translates to:
  /// **'Idle'**
  String get officeAgentIdle;

  /// No description provided for @officeAgentThinking.
  ///
  /// In en, this message translates to:
  /// **'Thinking'**
  String get officeAgentThinking;

  /// No description provided for @officeAgentReplied.
  ///
  /// In en, this message translates to:
  /// **'Replied'**
  String get officeAgentReplied;

  /// No description provided for @officeAgentError.
  ///
  /// In en, this message translates to:
  /// **'Error'**
  String get officeAgentError;

  /// No description provided for @officeAgentTimeout.
  ///
  /// In en, this message translates to:
  /// **'Timed out'**
  String get officeAgentTimeout;

  /// No description provided for @officeAgentCancelled.
  ///
  /// In en, this message translates to:
  /// **'Cancelled'**
  String get officeAgentCancelled;

  /// No description provided for @officeTaskQueued.
  ///
  /// In en, this message translates to:
  /// **'Queued'**
  String get officeTaskQueued;

  /// No description provided for @officeTaskRunning.
  ///
  /// In en, this message translates to:
  /// **'Running'**
  String get officeTaskRunning;

  /// No description provided for @officeTaskDone.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get officeTaskDone;

  /// No description provided for @officeTaskError.
  ///
  /// In en, this message translates to:
  /// **'Error'**
  String get officeTaskError;

  /// No description provided for @officeTaskTimeout.
  ///
  /// In en, this message translates to:
  /// **'Timed out'**
  String get officeTaskTimeout;

  /// No description provided for @officeTaskCancelled.
  ///
  /// In en, this message translates to:
  /// **'Cancelled'**
  String get officeTaskCancelled;

  /// No description provided for @officeZoomIn.
  ///
  /// In en, this message translates to:
  /// **'Zoom in'**
  String get officeZoomIn;

  /// No description provided for @officeZoomOut.
  ///
  /// In en, this message translates to:
  /// **'Zoom out'**
  String get officeZoomOut;

  /// No description provided for @officeZoomFit.
  ///
  /// In en, this message translates to:
  /// **'Fit to screen'**
  String get officeZoomFit;

  /// No description provided for @officeGroupFront.
  ///
  /// In en, this message translates to:
  /// **'Front office'**
  String get officeGroupFront;

  /// No description provided for @officeGroupManagement.
  ///
  /// In en, this message translates to:
  /// **'Management'**
  String get officeGroupManagement;

  /// No description provided for @officeGroupAdvisor.
  ///
  /// In en, this message translates to:
  /// **'Advisors'**
  String get officeGroupAdvisor;

  /// No description provided for @officeGroupProduction.
  ///
  /// In en, this message translates to:
  /// **'Production'**
  String get officeGroupProduction;

  /// No description provided for @officeGroupQuality.
  ///
  /// In en, this message translates to:
  /// **'Quality'**
  String get officeGroupQuality;

  /// No description provided for @officeDurationSeconds.
  ///
  /// In en, this message translates to:
  /// **'{s}s'**
  String officeDurationSeconds(int s);

  /// No description provided for @officeDurationMinutes.
  ///
  /// In en, this message translates to:
  /// **'{m}m {s}s'**
  String officeDurationMinutes(int m, int s);

  /// No description provided for @officeCommandTeam.
  ///
  /// In en, this message translates to:
  /// **'Command the team'**
  String get officeCommandTeam;

  /// No description provided for @settingsLanguage.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get settingsLanguage;

  /// No description provided for @officeFlairChat1.
  ///
  /// In en, this message translates to:
  /// **'Out of coffee again'**
  String get officeFlairChat1;

  /// No description provided for @officeFlairChat2.
  ///
  /// In en, this message translates to:
  /// **'This meeting could be a message'**
  String get officeFlairChat2;

  /// No description provided for @officeFlairChat3.
  ///
  /// In en, this message translates to:
  /// **'The bug looks cute today'**
  String get officeFlairChat3;

  /// No description provided for @officeFlairChat4.
  ///
  /// In en, this message translates to:
  /// **'Is it Friday yet?'**
  String get officeFlairChat4;

  /// No description provided for @officeFlairChat5.
  ///
  /// In en, this message translates to:
  /// **'Who hit refresh again?'**
  String get officeFlairChat5;

  /// No description provided for @officeFlairChat6.
  ///
  /// In en, this message translates to:
  /// **'Done… I think'**
  String get officeFlairChat6;

  /// No description provided for @officeTipWorking.
  ///
  /// In en, this message translates to:
  /// **'{name}: working on {task}'**
  String officeTipWorking(String name, String task);

  /// No description provided for @officeTipStatus.
  ///
  /// In en, this message translates to:
  /// **'{name}: {status}'**
  String officeTipStatus(String name, String status);

  /// No description provided for @officeTipIdle.
  ///
  /// In en, this message translates to:
  /// **'{name}: idle · {doing}'**
  String officeTipIdle(String name, String doing);

  /// No description provided for @officeTipSample.
  ///
  /// In en, this message translates to:
  /// **'Sample · {text}'**
  String officeTipSample(String text);

  /// No description provided for @officeDoSitting.
  ///
  /// In en, this message translates to:
  /// **'resting at the desk'**
  String get officeDoSitting;

  /// No description provided for @officeDoWalking.
  ///
  /// In en, this message translates to:
  /// **'walking around'**
  String get officeDoWalking;

  /// No description provided for @officeDoSofa.
  ///
  /// In en, this message translates to:
  /// **'resting on the sofa'**
  String get officeDoSofa;

  /// No description provided for @officeDoStool.
  ///
  /// In en, this message translates to:
  /// **'sitting on a pouf'**
  String get officeDoStool;

  /// No description provided for @officeDoCafeOrder.
  ///
  /// In en, this message translates to:
  /// **'ordering coffee'**
  String get officeDoCafeOrder;

  /// No description provided for @officeDoCafeTable.
  ///
  /// In en, this message translates to:
  /// **'sipping coffee'**
  String get officeDoCafeTable;

  /// No description provided for @officeDoChat.
  ///
  /// In en, this message translates to:
  /// **'chatting'**
  String get officeDoChat;

  /// No description provided for @officeDoCarrying.
  ///
  /// In en, this message translates to:
  /// **'carrying a task over'**
  String get officeDoCarrying;

  /// No description provided for @officeWaitingTeam.
  ///
  /// In en, this message translates to:
  /// **'Waiting for the team'**
  String get officeWaitingTeam;

  /// No description provided for @officeTipWaiting.
  ///
  /// In en, this message translates to:
  /// **'{name}: waiting for the team'**
  String officeTipWaiting(String name);

  /// No description provided for @officeTipWaitingRework.
  ///
  /// In en, this message translates to:
  /// **'{name}: waiting for the team · sent back #{round}'**
  String officeTipWaitingRework(String name, int round);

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

  /// No description provided for @rateLimitQueued.
  ///
  /// In en, this message translates to:
  /// **'Pacing requests to stay within the per-minute limit, sending in {seconds}s'**
  String rateLimitQueued(int seconds);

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

  /// No description provided for @commonCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get commonCancel;

  /// No description provided for @commonDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get commonDelete;

  /// No description provided for @commonRetry.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get commonRetry;

  /// No description provided for @commonSave.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get commonSave;

  /// No description provided for @commonBack.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get commonBack;

  /// No description provided for @stateErrorTitle.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong'**
  String get stateErrorTitle;

  /// No description provided for @chatMenuMore.
  ///
  /// In en, this message translates to:
  /// **'More'**
  String get chatMenuMore;

  /// No description provided for @chatMenuBrowser.
  ///
  /// In en, this message translates to:
  /// **'Browser'**
  String get chatMenuBrowser;

  /// No description provided for @chatMenuTerminal.
  ///
  /// In en, this message translates to:
  /// **'Terminal sandbox'**
  String get chatMenuTerminal;

  /// No description provided for @chatMenuNewChat.
  ///
  /// In en, this message translates to:
  /// **'New chat'**
  String get chatMenuNewChat;

  /// No description provided for @chatMenuSessionInfo.
  ///
  /// In en, this message translates to:
  /// **'Session info'**
  String get chatMenuSessionInfo;

  /// No description provided for @chatLoadingConversation.
  ///
  /// In en, this message translates to:
  /// **'Loading conversation…'**
  String get chatLoadingConversation;

  /// No description provided for @chatLoadOlder.
  ///
  /// In en, this message translates to:
  /// **'Load earlier messages'**
  String get chatLoadOlder;

  /// No description provided for @chatLoadNewer.
  ///
  /// In en, this message translates to:
  /// **'Load latest messages'**
  String get chatLoadNewer;

  /// No description provided for @chatInputCompressing.
  ///
  /// In en, this message translates to:
  /// **'Compressing context…'**
  String get chatInputCompressing;

  /// No description provided for @chatInputReplyToContinue.
  ///
  /// In en, this message translates to:
  /// **'Reply to continue…'**
  String get chatInputReplyToContinue;

  /// No description provided for @chatInputAddCaption.
  ///
  /// In en, this message translates to:
  /// **'Add a description (optional)'**
  String get chatInputAddCaption;

  /// No description provided for @chatInputMessageTo.
  ///
  /// In en, this message translates to:
  /// **'Message {appName}'**
  String chatInputMessageTo(String appName);

  /// No description provided for @chatAiDisclaimer.
  ///
  /// In en, this message translates to:
  /// **'AI can make mistakes. Please double-check important information.'**
  String get chatAiDisclaimer;

  /// No description provided for @chatAttachmentImageHint.
  ///
  /// In en, this message translates to:
  /// **'Image · tap + to change'**
  String get chatAttachmentImageHint;

  /// No description provided for @chatAttachmentDocHint.
  ///
  /// In en, this message translates to:
  /// **'Document · tap + to change'**
  String get chatAttachmentDocHint;

  /// No description provided for @drawerAgnesCredit.
  ///
  /// In en, this message translates to:
  /// **'Image and video generation powered by Agnes-AI'**
  String get drawerAgnesCredit;

  /// No description provided for @drawerNotes.
  ///
  /// In en, this message translates to:
  /// **'Notes'**
  String get drawerNotes;

  /// No description provided for @drawerMedia.
  ///
  /// In en, this message translates to:
  /// **'Media'**
  String get drawerMedia;

  /// No description provided for @drawerAgentGroup.
  ///
  /// In en, this message translates to:
  /// **'Agent Group'**
  String get drawerAgentGroup;

  /// No description provided for @drawerRecent.
  ///
  /// In en, this message translates to:
  /// **'Recent'**
  String get drawerRecent;

  /// No description provided for @drawerNoConversations.
  ///
  /// In en, this message translates to:
  /// **'No conversations yet'**
  String get drawerNoConversations;

  /// No description provided for @drawerNewChat.
  ///
  /// In en, this message translates to:
  /// **'New chat'**
  String get drawerNewChat;

  /// No description provided for @drawerDeleteTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete conversation'**
  String get drawerDeleteTitle;

  /// No description provided for @drawerDeleteConfirm.
  ///
  /// In en, this message translates to:
  /// **'Delete \"{title}\"?'**
  String drawerDeleteConfirm(String title);

  /// No description provided for @groupLoadEarlier.
  ///
  /// In en, this message translates to:
  /// **'View earlier messages'**
  String get groupLoadEarlier;

  /// No description provided for @groupLoadEarlierCount.
  ///
  /// In en, this message translates to:
  /// **'View earlier messages ({count})'**
  String groupLoadEarlierCount(int count);

  /// No description provided for @groupEmptyHint.
  ///
  /// In en, this message translates to:
  /// **'Send a message and the system will dispatch agents to reply.\nYou can also @name an agent to join the discussion.'**
  String get groupEmptyHint;

  /// No description provided for @groupInputNoMembers.
  ///
  /// In en, this message translates to:
  /// **'Add agents to the group first'**
  String get groupInputNoMembers;

  /// No description provided for @groupInputHint.
  ///
  /// In en, this message translates to:
  /// **'Say something, @name to summon an agent'**
  String get groupInputHint;

  /// No description provided for @groupInputFooter.
  ///
  /// In en, this message translates to:
  /// **'Just send a message; agents are dispatched automatically'**
  String get groupInputFooter;

  /// No description provided for @groupParticipants.
  ///
  /// In en, this message translates to:
  /// **'{count} participating'**
  String groupParticipants(int count);

  /// No description provided for @groupRoundBadge.
  ///
  /// In en, this message translates to:
  /// **'Round {round}'**
  String groupRoundBadge(int round);

  /// No description provided for @groupMentionTitle.
  ///
  /// In en, this message translates to:
  /// **'Choose an agent to @'**
  String get groupMentionTitle;

  /// No description provided for @toolWeather.
  ///
  /// In en, this message translates to:
  /// **'Weather'**
  String get toolWeather;

  /// No description provided for @toolSearxng.
  ///
  /// In en, this message translates to:
  /// **'SearXNG search'**
  String get toolSearxng;

  /// No description provided for @toolTavily.
  ///
  /// In en, this message translates to:
  /// **'Tavily search'**
  String get toolTavily;

  /// No description provided for @toolWebFetch.
  ///
  /// In en, this message translates to:
  /// **'Fetch web page'**
  String get toolWebFetch;

  /// No description provided for @toolToolSearch.
  ///
  /// In en, this message translates to:
  /// **'Discover tools'**
  String get toolToolSearch;

  /// No description provided for @toolDeferExecute.
  ///
  /// In en, this message translates to:
  /// **'Run deferred tool'**
  String get toolDeferExecute;

  /// No description provided for @toolGenerateImage.
  ///
  /// In en, this message translates to:
  /// **'Generate image'**
  String get toolGenerateImage;

  /// No description provided for @toolGenerateVideo.
  ///
  /// In en, this message translates to:
  /// **'Generate video'**
  String get toolGenerateVideo;

  /// No description provided for @toolNone.
  ///
  /// In en, this message translates to:
  /// **'No tools available'**
  String get toolNone;

  /// No description provided for @chatUnreadMessages.
  ///
  /// In en, this message translates to:
  /// **'{count} new messages'**
  String chatUnreadMessages(int count);

  /// No description provided for @agentChatNeedConfig.
  ///
  /// In en, this message translates to:
  /// **'Please configure an AI backend in Settings first'**
  String get agentChatNeedConfig;

  /// No description provided for @agentChatTimeout.
  ///
  /// In en, this message translates to:
  /// **'[Connection timed out, please retry]'**
  String get agentChatTimeout;

  /// No description provided for @agentChatStart.
  ///
  /// In en, this message translates to:
  /// **'Start chatting with {name}~'**
  String agentChatStart(String name);

  /// No description provided for @agentEditNameRequired.
  ///
  /// In en, this message translates to:
  /// **'Please enter an agent name'**
  String get agentEditNameRequired;

  /// No description provided for @agentEditTitleNew.
  ///
  /// In en, this message translates to:
  /// **'New agent'**
  String get agentEditTitleNew;

  /// No description provided for @agentEditTitleEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit agent'**
  String get agentEditTitleEdit;

  /// No description provided for @agentEditName.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get agentEditName;

  /// No description provided for @agentEditNameHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. Product manager'**
  String get agentEditNameHint;

  /// No description provided for @agentEditRole.
  ///
  /// In en, this message translates to:
  /// **'Role description'**
  String get agentEditRole;

  /// No description provided for @agentEditRoleHint.
  ///
  /// In en, this message translates to:
  /// **'One line about what it is good at'**
  String get agentEditRoleHint;

  /// No description provided for @agentEditPromptSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Define the agent\'s role, style and behavior rules'**
  String get agentEditPromptSubtitle;

  /// No description provided for @agentEditPromptHint.
  ///
  /// In en, this message translates to:
  /// **'<role>\nYou are...\n</role>'**
  String get agentEditPromptHint;

  /// No description provided for @agentEditBackend.
  ///
  /// In en, this message translates to:
  /// **'AI backend'**
  String get agentEditBackend;

  /// No description provided for @agentEditFollowGlobal.
  ///
  /// In en, this message translates to:
  /// **'Follow global default'**
  String get agentEditFollowGlobal;

  /// No description provided for @agentEditModel.
  ///
  /// In en, this message translates to:
  /// **'Model'**
  String get agentEditModel;

  /// No description provided for @agentEditModelHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. gpt-4o, claude-3-opus'**
  String get agentEditModelHint;

  /// No description provided for @agentEditTools.
  ///
  /// In en, this message translates to:
  /// **'Available tools'**
  String get agentEditTools;

  /// No description provided for @agentEditToolsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Choose the tools this agent may use'**
  String get agentEditToolsSubtitle;

  /// No description provided for @contactEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No agents yet'**
  String get contactEmptyTitle;

  /// No description provided for @contactEmptySubtitle.
  ///
  /// In en, this message translates to:
  /// **'Tap + at the top right to create your first agent'**
  String get contactEmptySubtitle;

  /// No description provided for @contactGroupsHeader.
  ///
  /// In en, this message translates to:
  /// **'Groups'**
  String get contactGroupsHeader;

  /// No description provided for @contactDeleteGroupConfirm.
  ///
  /// In en, this message translates to:
  /// **'Delete \"{name}\"?'**
  String contactDeleteGroupConfirm(String name);

  /// No description provided for @contactDeleteAgentTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete agent'**
  String get contactDeleteAgentTitle;

  /// No description provided for @contactDeleteAgentConfirm.
  ///
  /// In en, this message translates to:
  /// **'Delete \"{name}\"?'**
  String contactDeleteAgentConfirm(String name);

  /// No description provided for @contactDeleteGroupTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete group'**
  String get contactDeleteGroupTitle;

  /// No description provided for @contactNewAgent.
  ///
  /// In en, this message translates to:
  /// **'New agent'**
  String get contactNewAgent;

  /// No description provided for @commonEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get commonEdit;

  /// No description provided for @groupMemberCount.
  ///
  /// In en, this message translates to:
  /// **'{count} members'**
  String groupMemberCount(int count);

  /// No description provided for @groupEditNameRequired.
  ///
  /// In en, this message translates to:
  /// **'Please enter a group name'**
  String get groupEditNameRequired;

  /// No description provided for @groupEditTitleNew.
  ///
  /// In en, this message translates to:
  /// **'New group'**
  String get groupEditTitleNew;

  /// No description provided for @groupEditTitleEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit group'**
  String get groupEditTitleEdit;

  /// No description provided for @groupEditName.
  ///
  /// In en, this message translates to:
  /// **'Group name'**
  String get groupEditName;

  /// No description provided for @groupEditDesc.
  ///
  /// In en, this message translates to:
  /// **'Description (optional)'**
  String get groupEditDesc;

  /// No description provided for @groupEditPickAgents.
  ///
  /// In en, this message translates to:
  /// **'Choose agents'**
  String get groupEditPickAgents;

  /// No description provided for @groupEditNoAgents.
  ///
  /// In en, this message translates to:
  /// **'The agent library is empty. Create one first'**
  String get groupEditNoAgents;

  /// No description provided for @messagesTitle.
  ///
  /// In en, this message translates to:
  /// **'Messages'**
  String get messagesTitle;

  /// No description provided for @messagesEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No messages yet'**
  String get messagesEmptyTitle;

  /// No description provided for @messagesEmptySubtitle.
  ///
  /// In en, this message translates to:
  /// **'Tap + at the top right to create a group chat, or open the Agent page to start chatting'**
  String get messagesEmptySubtitle;

  /// No description provided for @messagesYouPrefix.
  ///
  /// In en, this message translates to:
  /// **'You: {text}'**
  String messagesYouPrefix(String text);

  /// No description provided for @messagesDeleteGroup.
  ///
  /// In en, this message translates to:
  /// **'Delete group'**
  String get messagesDeleteGroup;

  /// No description provided for @messagesDeleteHistory.
  ///
  /// In en, this message translates to:
  /// **'Delete chat history'**
  String get messagesDeleteHistory;

  /// No description provided for @messagesDeleteGroupConfirm.
  ///
  /// In en, this message translates to:
  /// **'Delete \"{name}\"?'**
  String messagesDeleteGroupConfirm(String name);

  /// No description provided for @messagesDeleteHistoryConfirm.
  ///
  /// In en, this message translates to:
  /// **'Delete your chat history with \"{name}\"?'**
  String messagesDeleteHistoryConfirm(String name);

  /// No description provided for @messagesCreateGroup.
  ///
  /// In en, this message translates to:
  /// **'Create group chat'**
  String get messagesCreateGroup;

  /// No description provided for @timeJustNow.
  ///
  /// In en, this message translates to:
  /// **'Just now'**
  String get timeJustNow;

  /// No description provided for @timeMinutesAgo.
  ///
  /// In en, this message translates to:
  /// **'{count} min ago'**
  String timeMinutesAgo(int count);

  /// No description provided for @timeHoursAgo.
  ///
  /// In en, this message translates to:
  /// **'{count} h ago'**
  String timeHoursAgo(int count);

  /// No description provided for @weekdayShort.
  ///
  /// In en, this message translates to:
  /// **'{day, select, mon{Mon} tue{Tue} wed{Wed} thu{Thu} fri{Fri} sat{Sat} other{Sun}}'**
  String weekdayShort(String day);

  /// No description provided for @toolLabel00.
  ///
  /// In en, this message translates to:
  /// **'Get location'**
  String get toolLabel00;

  /// No description provided for @toolLabel01.
  ///
  /// In en, this message translates to:
  /// **'SearXNG search'**
  String get toolLabel01;

  /// No description provided for @toolLabel02.
  ///
  /// In en, this message translates to:
  /// **'Tavily search'**
  String get toolLabel02;

  /// No description provided for @toolLabel03.
  ///
  /// In en, this message translates to:
  /// **'Deep search'**
  String get toolLabel03;

  /// No description provided for @toolLabel04.
  ///
  /// In en, this message translates to:
  /// **'Fetch web page'**
  String get toolLabel04;

  /// No description provided for @toolLabel05.
  ///
  /// In en, this message translates to:
  /// **'Set reminder'**
  String get toolLabel05;

  /// No description provided for @toolLabel06.
  ///
  /// In en, this message translates to:
  /// **'Generate image'**
  String get toolLabel06;

  /// No description provided for @toolLabel07.
  ///
  /// In en, this message translates to:
  /// **'Generate video'**
  String get toolLabel07;

  /// No description provided for @toolLabel08.
  ///
  /// In en, this message translates to:
  /// **'Save note'**
  String get toolLabel08;

  /// No description provided for @toolLabel09.
  ///
  /// In en, this message translates to:
  /// **'View notes'**
  String get toolLabel09;

  /// No description provided for @toolLabel10.
  ///
  /// In en, this message translates to:
  /// **'Read note'**
  String get toolLabel10;

  /// No description provided for @toolLabel11.
  ///
  /// In en, this message translates to:
  /// **'Update note'**
  String get toolLabel11;

  /// No description provided for @toolLabel12.
  ///
  /// In en, this message translates to:
  /// **'Delete note'**
  String get toolLabel12;

  /// No description provided for @toolLabel13.
  ///
  /// In en, this message translates to:
  /// **'Rich note'**
  String get toolLabel13;

  /// No description provided for @toolLabel14.
  ///
  /// In en, this message translates to:
  /// **'View calendar'**
  String get toolLabel14;

  /// No description provided for @toolLabel15.
  ///
  /// In en, this message translates to:
  /// **'Add calendar event'**
  String get toolLabel15;

  /// No description provided for @toolLabel16.
  ///
  /// In en, this message translates to:
  /// **'Delete calendar event'**
  String get toolLabel16;

  /// No description provided for @toolLabel17.
  ///
  /// In en, this message translates to:
  /// **'AI daily digest'**
  String get toolLabel17;

  /// No description provided for @toolLabel18.
  ///
  /// In en, this message translates to:
  /// **'List directory'**
  String get toolLabel18;

  /// No description provided for @toolLabel19.
  ///
  /// In en, this message translates to:
  /// **'Read file'**
  String get toolLabel19;

  /// No description provided for @toolLabel20.
  ///
  /// In en, this message translates to:
  /// **'Write file'**
  String get toolLabel20;

  /// No description provided for @toolLabel21.
  ///
  /// In en, this message translates to:
  /// **'Create directory'**
  String get toolLabel21;

  /// No description provided for @toolLabel22.
  ///
  /// In en, this message translates to:
  /// **'Delete file'**
  String get toolLabel22;

  /// No description provided for @toolLabel23.
  ///
  /// In en, this message translates to:
  /// **'Walk directory'**
  String get toolLabel23;

  /// No description provided for @toolLabel24.
  ///
  /// In en, this message translates to:
  /// **'View skills'**
  String get toolLabel24;

  /// No description provided for @toolLabel25.
  ///
  /// In en, this message translates to:
  /// **'Read skill'**
  String get toolLabel25;

  /// No description provided for @toolLabel26.
  ///
  /// In en, this message translates to:
  /// **'Read steps'**
  String get toolLabel26;

  /// No description provided for @toolLabel27.
  ///
  /// In en, this message translates to:
  /// **'Create skill'**
  String get toolLabel27;

  /// No description provided for @toolLabel28.
  ///
  /// In en, this message translates to:
  /// **'Match skill'**
  String get toolLabel28;

  /// No description provided for @toolLabel29.
  ///
  /// In en, this message translates to:
  /// **'Task plan · create'**
  String get toolLabel29;

  /// No description provided for @toolLabel30.
  ///
  /// In en, this message translates to:
  /// **'Task plan · update'**
  String get toolLabel30;

  /// No description provided for @toolLabel31.
  ///
  /// In en, this message translates to:
  /// **'Task plan · advance'**
  String get toolLabel31;

  /// No description provided for @toolLabel32.
  ///
  /// In en, this message translates to:
  /// **'Task plan · view'**
  String get toolLabel32;

  /// No description provided for @toolLabel33.
  ///
  /// In en, this message translates to:
  /// **'Task plan · verify'**
  String get toolLabel33;

  /// No description provided for @toolLabel34.
  ///
  /// In en, this message translates to:
  /// **'Task plan · clear'**
  String get toolLabel34;

  /// No description provided for @toolLabel35.
  ///
  /// In en, this message translates to:
  /// **'Discover tools'**
  String get toolLabel35;

  /// No description provided for @toolLabel36.
  ///
  /// In en, this message translates to:
  /// **'Run deferred tool'**
  String get toolLabel36;

  /// No description provided for @toolLabel37.
  ///
  /// In en, this message translates to:
  /// **'Get time'**
  String get toolLabel37;

  /// No description provided for @toolLabel38.
  ///
  /// In en, this message translates to:
  /// **'Ask the user'**
  String get toolLabel38;

  /// No description provided for @toolLabel39.
  ///
  /// In en, this message translates to:
  /// **'Browser navigate'**
  String get toolLabel39;

  /// No description provided for @toolLabel40.
  ///
  /// In en, this message translates to:
  /// **'Page snapshot'**
  String get toolLabel40;

  /// No description provided for @toolLabel41.
  ///
  /// In en, this message translates to:
  /// **'Click element'**
  String get toolLabel41;

  /// No description provided for @toolLabel42.
  ///
  /// In en, this message translates to:
  /// **'Type text'**
  String get toolLabel42;

  /// No description provided for @toolLabel43.
  ///
  /// In en, this message translates to:
  /// **'Fill form'**
  String get toolLabel43;

  /// No description provided for @toolLabel44.
  ///
  /// In en, this message translates to:
  /// **'Run script'**
  String get toolLabel44;

  /// No description provided for @toolLabel45.
  ///
  /// In en, this message translates to:
  /// **'Browser back'**
  String get toolLabel45;

  /// No description provided for @toolLabel46.
  ///
  /// In en, this message translates to:
  /// **'Close browser'**
  String get toolLabel46;

  /// No description provided for @toolLabel47.
  ///
  /// In en, this message translates to:
  /// **'Browser screenshot'**
  String get toolLabel47;

  /// No description provided for @toolLabel48.
  ///
  /// In en, this message translates to:
  /// **'Read page text'**
  String get toolLabel48;

  /// No description provided for @toolLabel49.
  ///
  /// In en, this message translates to:
  /// **'Extract article'**
  String get toolLabel49;

  /// No description provided for @toolLabel50.
  ///
  /// In en, this message translates to:
  /// **'Page info'**
  String get toolLabel50;

  /// No description provided for @toolLabel51.
  ///
  /// In en, this message translates to:
  /// **'Find elements'**
  String get toolLabel51;

  /// No description provided for @toolLabel52.
  ///
  /// In en, this message translates to:
  /// **'Scroll page'**
  String get toolLabel52;

  /// No description provided for @toolLabel53.
  ///
  /// In en, this message translates to:
  /// **'Wait for load'**
  String get toolLabel53;

  /// No description provided for @toolLabel54.
  ///
  /// In en, this message translates to:
  /// **'Search'**
  String get toolLabel54;

  /// No description provided for @toolLabel55.
  ///
  /// In en, this message translates to:
  /// **'Set user agent'**
  String get toolLabel55;

  /// No description provided for @toolLabel56.
  ///
  /// In en, this message translates to:
  /// **'Set viewport'**
  String get toolLabel56;

  /// No description provided for @toolLabel57.
  ///
  /// In en, this message translates to:
  /// **'Read cookies'**
  String get toolLabel57;

  /// No description provided for @toolLabel58.
  ///
  /// In en, this message translates to:
  /// **'Set cookies'**
  String get toolLabel58;

  /// No description provided for @toolLabel59.
  ///
  /// In en, this message translates to:
  /// **'Hover element'**
  String get toolLabel59;

  /// No description provided for @toolLabel60.
  ///
  /// In en, this message translates to:
  /// **'DOM outline'**
  String get toolLabel60;

  /// No description provided for @toolLabel61.
  ///
  /// In en, this message translates to:
  /// **'Scroll and collect'**
  String get toolLabel61;

  /// No description provided for @toolLabel62.
  ///
  /// In en, this message translates to:
  /// **'Check weather'**
  String get toolLabel62;

  /// No description provided for @toolLabelCtxRead.
  ///
  /// In en, this message translates to:
  /// **'Context doc · read'**
  String get toolLabelCtxRead;

  /// No description provided for @toolLabelCtxWrite.
  ///
  /// In en, this message translates to:
  /// **'Context doc · write'**
  String get toolLabelCtxWrite;

  /// No description provided for @toolLabelDelegate.
  ///
  /// In en, this message translates to:
  /// **'Delegate task'**
  String get toolLabelDelegate;

  /// No description provided for @toolLabelDelegateTo.
  ///
  /// In en, this message translates to:
  /// **'Delegate task to \"{agent}\"'**
  String toolLabelDelegateTo(String agent);

  /// No description provided for @docLabelKnowledge.
  ///
  /// In en, this message translates to:
  /// **'Knowledge base'**
  String get docLabelKnowledge;

  /// No description provided for @settingsTitle.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settingsTitle;

  /// No description provided for @settingsSectionApp.
  ///
  /// In en, this message translates to:
  /// **'Application'**
  String get settingsSectionApp;

  /// No description provided for @settingsTheme.
  ///
  /// In en, this message translates to:
  /// **'Theme'**
  String get settingsTheme;

  /// No description provided for @themeLight.
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get themeLight;

  /// No description provided for @themeDark.
  ///
  /// In en, this message translates to:
  /// **'Dark'**
  String get themeDark;

  /// No description provided for @themeSystem.
  ///
  /// In en, this message translates to:
  /// **'Follow system'**
  String get themeSystem;

  /// No description provided for @settingsModel.
  ///
  /// In en, this message translates to:
  /// **'Model'**
  String get settingsModel;

  /// No description provided for @settingsManage.
  ///
  /// In en, this message translates to:
  /// **'Manage'**
  String get settingsManage;

  /// No description provided for @settingsImageCache.
  ///
  /// In en, this message translates to:
  /// **'Image cache'**
  String get settingsImageCache;

  /// No description provided for @settingsSectionSpeech.
  ///
  /// In en, this message translates to:
  /// **'Speech service'**
  String get settingsSectionSpeech;

  /// No description provided for @settingsSpeechService.
  ///
  /// In en, this message translates to:
  /// **'Speech service'**
  String get settingsSpeechService;

  /// No description provided for @speechSystem.
  ///
  /// In en, this message translates to:
  /// **'System'**
  String get speechSystem;

  /// No description provided for @settingsSectionDebug.
  ///
  /// In en, this message translates to:
  /// **'Debug'**
  String get settingsSectionDebug;

  /// No description provided for @settingsEnableLog.
  ///
  /// In en, this message translates to:
  /// **'Enable logging'**
  String get settingsEnableLog;

  /// No description provided for @settingsEnableLogSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Record run logs for troubleshooting'**
  String get settingsEnableLogSubtitle;

  /// No description provided for @settingsSectionAbout.
  ///
  /// In en, this message translates to:
  /// **'About'**
  String get settingsSectionAbout;

  /// No description provided for @settingsCheckUpdate.
  ///
  /// In en, this message translates to:
  /// **'Check for updates'**
  String get settingsCheckUpdate;

  /// No description provided for @settingsRunLog.
  ///
  /// In en, this message translates to:
  /// **'Run log'**
  String get settingsRunLog;

  /// No description provided for @settingsOn.
  ///
  /// In en, this message translates to:
  /// **'On'**
  String get settingsOn;

  /// No description provided for @settingsOff.
  ///
  /// In en, this message translates to:
  /// **'Off'**
  String get settingsOff;

  /// No description provided for @settingsTokenUsage.
  ///
  /// In en, this message translates to:
  /// **'Token usage'**
  String get settingsTokenUsage;

  /// No description provided for @settingsTokenUsageSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Cost by vendor/model'**
  String get settingsTokenUsageSubtitle;

  /// No description provided for @settingsAbout.
  ///
  /// In en, this message translates to:
  /// **'About'**
  String get settingsAbout;

  /// No description provided for @settingsAcknowledgements.
  ///
  /// In en, this message translates to:
  /// **'Acknowledgements'**
  String get settingsAcknowledgements;

  /// No description provided for @settingsBubbleColor.
  ///
  /// In en, this message translates to:
  /// **'Chat bubble color'**
  String get settingsBubbleColor;

  /// No description provided for @bubbleDefault.
  ///
  /// In en, this message translates to:
  /// **'Default'**
  String get bubbleDefault;

  /// No description provided for @bubbleGraphite.
  ///
  /// In en, this message translates to:
  /// **'Graphite'**
  String get bubbleGraphite;

  /// No description provided for @bubbleIndigo.
  ///
  /// In en, this message translates to:
  /// **'Indigo'**
  String get bubbleIndigo;

  /// No description provided for @bubbleTeal.
  ///
  /// In en, this message translates to:
  /// **'Teal'**
  String get bubbleTeal;

  /// No description provided for @bubbleGreen.
  ///
  /// In en, this message translates to:
  /// **'Green'**
  String get bubbleGreen;

  /// No description provided for @bubbleOrange.
  ///
  /// In en, this message translates to:
  /// **'Orange'**
  String get bubbleOrange;

  /// No description provided for @bubblePink.
  ///
  /// In en, this message translates to:
  /// **'Pink'**
  String get bubblePink;

  /// No description provided for @bubblePurple.
  ///
  /// In en, this message translates to:
  /// **'Purple'**
  String get bubblePurple;

  /// No description provided for @updateChecking.
  ///
  /// In en, this message translates to:
  /// **'Checking for updates…'**
  String get updateChecking;

  /// No description provided for @updateCheckFailed.
  ///
  /// In en, this message translates to:
  /// **'Update check failed'**
  String get updateCheckFailed;

  /// No description provided for @updateRetryLater.
  ///
  /// In en, this message translates to:
  /// **'Please try again later'**
  String get updateRetryLater;

  /// No description provided for @updateUpToDate.
  ///
  /// In en, this message translates to:
  /// **'You are up to date'**
  String get updateUpToDate;

  /// No description provided for @updateCurrentVersion.
  ///
  /// In en, this message translates to:
  /// **'Current v{version}'**
  String updateCurrentVersion(String version);

  /// No description provided for @commonOk.
  ///
  /// In en, this message translates to:
  /// **'OK'**
  String get commonOk;

  /// No description provided for @updateNewVersion.
  ///
  /// In en, this message translates to:
  /// **'New version v{version} available'**
  String updateNewVersion(String version);

  /// No description provided for @updateCurrentVersionLine.
  ///
  /// In en, this message translates to:
  /// **'Current version: {version}'**
  String updateCurrentVersionLine(String version);

  /// No description provided for @updateLater.
  ///
  /// In en, this message translates to:
  /// **'Later'**
  String get updateLater;

  /// No description provided for @updateNow.
  ///
  /// In en, this message translates to:
  /// **'Update now'**
  String get updateNow;

  /// No description provided for @updateNoPackage.
  ///
  /// In en, this message translates to:
  /// **'No installer available'**
  String get updateNoPackage;

  /// No description provided for @updateCheckNetwork.
  ///
  /// In en, this message translates to:
  /// **'Please check your network and try again'**
  String get updateCheckNetwork;

  /// No description provided for @updateDownloadDone.
  ///
  /// In en, this message translates to:
  /// **'Download complete'**
  String get updateDownloadDone;

  /// No description provided for @updateDownloading.
  ///
  /// In en, this message translates to:
  /// **'Downloading update…'**
  String get updateDownloading;

  /// No description provided for @updatePreparingInstall.
  ///
  /// In en, this message translates to:
  /// **'Preparing to install…'**
  String get updatePreparingInstall;

  /// No description provided for @updateConnecting.
  ///
  /// In en, this message translates to:
  /// **'Connecting…'**
  String get updateConnecting;

  /// No description provided for @updateDownloadFailed.
  ///
  /// In en, this message translates to:
  /// **'Download failed'**
  String get updateDownloadFailed;

  /// No description provided for @updateInstalling.
  ///
  /// In en, this message translates to:
  /// **'Installing…'**
  String get updateInstalling;

  /// No description provided for @updateInstallFailed.
  ///
  /// In en, this message translates to:
  /// **'Install failed'**
  String get updateInstallFailed;

  /// No description provided for @updateInstallManually.
  ///
  /// In en, this message translates to:
  /// **'Please install manually or check permission settings'**
  String get updateInstallManually;

  /// No description provided for @modelTitle.
  ///
  /// In en, this message translates to:
  /// **'Model'**
  String get modelTitle;

  /// No description provided for @modelSectionChat.
  ///
  /// In en, this message translates to:
  /// **'Chat settings'**
  String get modelSectionChat;

  /// No description provided for @modelVendor.
  ///
  /// In en, this message translates to:
  /// **'AI vendor'**
  String get modelVendor;

  /// No description provided for @modelNotConfigured.
  ///
  /// In en, this message translates to:
  /// **'Not configured'**
  String get modelNotConfigured;

  /// No description provided for @modelChatModel.
  ///
  /// In en, this message translates to:
  /// **'Chat model'**
  String get modelChatModel;

  /// No description provided for @modelNotSet.
  ///
  /// In en, this message translates to:
  /// **'Not set'**
  String get modelNotSet;

  /// No description provided for @modelThinkingEffort.
  ///
  /// In en, this message translates to:
  /// **'Thinking effort'**
  String get modelThinkingEffort;

  /// No description provided for @modelThinkingHint.
  ///
  /// In en, this message translates to:
  /// **'Controls reasoning depth; only applies to models that support reasoning'**
  String get modelThinkingHint;

  /// No description provided for @thinkingLow.
  ///
  /// In en, this message translates to:
  /// **'Low'**
  String get thinkingLow;

  /// No description provided for @thinkingMedium.
  ///
  /// In en, this message translates to:
  /// **'Medium'**
  String get thinkingMedium;

  /// No description provided for @thinkingHigh.
  ///
  /// In en, this message translates to:
  /// **'High'**
  String get thinkingHigh;

  /// No description provided for @thinkingLowDesc.
  ///
  /// In en, this message translates to:
  /// **'Fast responses, good for simple tasks'**
  String get thinkingLowDesc;

  /// No description provided for @thinkingMediumDesc.
  ///
  /// In en, this message translates to:
  /// **'Balanced speed and depth (recommended)'**
  String get thinkingMediumDesc;

  /// No description provided for @thinkingHighDesc.
  ///
  /// In en, this message translates to:
  /// **'Deep thinking, good for complex reasoning'**
  String get thinkingHighDesc;

  /// No description provided for @modelContextWindow.
  ///
  /// In en, this message translates to:
  /// **'Context window'**
  String get modelContextWindow;

  /// No description provided for @modelContextWindowHint.
  ///
  /// In en, this message translates to:
  /// **'Sets the model context window size. Context is compressed automatically at about 80% usage (small windows reserve output space and compress earlier).'**
  String get modelContextWindowHint;

  /// No description provided for @modelCustom.
  ///
  /// In en, this message translates to:
  /// **'Custom'**
  String get modelCustom;

  /// No description provided for @modelCustomTokensHint.
  ///
  /// In en, this message translates to:
  /// **'Enter a custom token count'**
  String get modelCustomTokensHint;

  /// No description provided for @modelCustomContextTitle.
  ///
  /// In en, this message translates to:
  /// **'Custom context window'**
  String get modelCustomContextTitle;

  /// No description provided for @modelEnterTokens.
  ///
  /// In en, this message translates to:
  /// **'Enter token count'**
  String get modelEnterTokens;

  /// No description provided for @modelSectionVendorInfo.
  ///
  /// In en, this message translates to:
  /// **'Vendor info'**
  String get modelSectionVendorInfo;

  /// No description provided for @modelVendorName.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get modelVendorName;

  /// No description provided for @bubbleCopied.
  ///
  /// In en, this message translates to:
  /// **'Copied'**
  String get bubbleCopied;

  /// No description provided for @bubbleCopy.
  ///
  /// In en, this message translates to:
  /// **'Copy'**
  String get bubbleCopy;

  /// No description provided for @bubbleSpeak.
  ///
  /// In en, this message translates to:
  /// **'Read aloud'**
  String get bubbleSpeak;

  /// No description provided for @bubbleRegenerate.
  ///
  /// In en, this message translates to:
  /// **'Regenerate'**
  String get bubbleRegenerate;

  /// No description provided for @bubbleSpeakFailed.
  ///
  /// In en, this message translates to:
  /// **'Read aloud failed: {error}'**
  String bubbleSpeakFailed(String error);

  /// No description provided for @bubbleUnknownError.
  ///
  /// In en, this message translates to:
  /// **'Unknown error'**
  String get bubbleUnknownError;

  /// No description provided for @bubbleImageLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Image failed to load'**
  String get bubbleImageLoadFailed;

  /// No description provided for @bubbleDocAttachment.
  ///
  /// In en, this message translates to:
  /// **'Document attachment'**
  String get bubbleDocAttachment;

  /// No description provided for @bubbleThinking.
  ///
  /// In en, this message translates to:
  /// **'Thinking'**
  String get bubbleThinking;

  /// No description provided for @bubbleStepFailed.
  ///
  /// In en, this message translates to:
  /// **'{label} (failed)'**
  String bubbleStepFailed(String label);

  /// No description provided for @bubbleThinkingAndTools.
  ///
  /// In en, this message translates to:
  /// **'Thinking and tool calls'**
  String get bubbleThinkingAndTools;

  /// No description provided for @mediaPlayerOpenFailed.
  ///
  /// In en, this message translates to:
  /// **'Unable to open the system player'**
  String get mediaPlayerOpenFailed;

  /// No description provided for @mediaVideo.
  ///
  /// In en, this message translates to:
  /// **'Video'**
  String get mediaVideo;

  /// No description provided for @mediaLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed to load'**
  String get mediaLoadFailed;

  /// No description provided for @mediaLoading.
  ///
  /// In en, this message translates to:
  /// **'Loading…'**
  String get mediaLoading;

  /// No description provided for @mediaCopiedToClipboard.
  ///
  /// In en, this message translates to:
  /// **'Copied to clipboard'**
  String get mediaCopiedToClipboard;

  /// No description provided for @mediaSavedToGallery.
  ///
  /// In en, this message translates to:
  /// **'Saved to gallery'**
  String get mediaSavedToGallery;

  /// No description provided for @mediaSaveFailed.
  ///
  /// In en, this message translates to:
  /// **'Save failed: {error}'**
  String mediaSaveFailed(String error);

  /// No description provided for @mediaTapToPlay.
  ///
  /// In en, this message translates to:
  /// **'Tap to play with the system player'**
  String get mediaTapToPlay;

  /// No description provided for @mediaPlayFailed.
  ///
  /// In en, this message translates to:
  /// **'Unable to play: {error}'**
  String mediaPlayFailed(String error);

  /// No description provided for @mediaOpenWithPlayer.
  ///
  /// In en, this message translates to:
  /// **'Open with player'**
  String get mediaOpenWithPlayer;

  /// No description provided for @modelPickerTitle.
  ///
  /// In en, this message translates to:
  /// **'Choose model'**
  String get modelPickerTitle;

  /// No description provided for @modelPickerAuto.
  ///
  /// In en, this message translates to:
  /// **'Auto select'**
  String get modelPickerAuto;

  /// No description provided for @modelPickerManual.
  ///
  /// In en, this message translates to:
  /// **'Enter manually'**
  String get modelPickerManual;

  /// No description provided for @modelPickerSwitchManual.
  ///
  /// In en, this message translates to:
  /// **'Switch to manual entry'**
  String get modelPickerSwitchManual;

  /// No description provided for @modelPickerNoModels.
  ///
  /// In en, this message translates to:
  /// **'No available models found'**
  String get modelPickerNoModels;

  /// No description provided for @modelPickerEnterName.
  ///
  /// In en, this message translates to:
  /// **'Enter model name'**
  String get modelPickerEnterName;

  /// No description provided for @modelPickerNameHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. gpt-4o, claude-3-5-sonnet'**
  String get modelPickerNameHint;

  /// No description provided for @modelPickerUse.
  ///
  /// In en, this message translates to:
  /// **'Use'**
  String get modelPickerUse;

  /// No description provided for @sessionInfoNearThreshold.
  ///
  /// In en, this message translates to:
  /// **'Near the compression threshold; auto-compress soon'**
  String get sessionInfoNearThreshold;

  /// No description provided for @sessionInfoHigh.
  ///
  /// In en, this message translates to:
  /// **'Usage is high; watch context length'**
  String get sessionInfoHigh;

  /// No description provided for @sessionInfoNormal.
  ///
  /// In en, this message translates to:
  /// **'Usage is normal'**
  String get sessionInfoNormal;

  /// No description provided for @sessionInfoTitle.
  ///
  /// In en, this message translates to:
  /// **'Session info'**
  String get sessionInfoTitle;

  /// No description provided for @sessionInfoContextUsage.
  ///
  /// In en, this message translates to:
  /// **'Context window usage'**
  String get sessionInfoContextUsage;

  /// No description provided for @sessionInfoApprox.
  ///
  /// In en, this message translates to:
  /// **'About {used} / {total}'**
  String sessionInfoApprox(String used, String total);

  /// No description provided for @sessionInfoEstimateNote.
  ///
  /// In en, this message translates to:
  /// **'Values are estimates (not real tokenization); context is compressed automatically at about {percent}% usage'**
  String sessionInfoEstimateNote(int percent);

  /// No description provided for @scratchTitle.
  ///
  /// In en, this message translates to:
  /// **'AI scratchpad'**
  String get scratchTitle;

  /// No description provided for @attachAdd.
  ///
  /// In en, this message translates to:
  /// **'Add attachment'**
  String get attachAdd;

  /// No description provided for @attachImage.
  ///
  /// In en, this message translates to:
  /// **'Image'**
  String get attachImage;

  /// No description provided for @attachDocument.
  ///
  /// In en, this message translates to:
  /// **'Document'**
  String get attachDocument;

  /// No description provided for @attachPickFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed to pick file: {error}'**
  String attachPickFailed(String error);

  /// No description provided for @taskPlanDone.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get taskPlanDone;

  /// No description provided for @taskPlanPendingVerify.
  ///
  /// In en, this message translates to:
  /// **'Pending verification'**
  String get taskPlanPendingVerify;

  /// No description provided for @ctxDocSoul.
  ///
  /// In en, this message translates to:
  /// **'AI persona'**
  String get ctxDocSoul;

  /// No description provided for @ctxDocUser.
  ///
  /// In en, this message translates to:
  /// **'User profile'**
  String get ctxDocUser;

  /// No description provided for @ctxDocAgent.
  ///
  /// In en, this message translates to:
  /// **'Task experience'**
  String get ctxDocAgent;

  /// No description provided for @ctxDocMemory.
  ///
  /// In en, this message translates to:
  /// **'Long-term memory'**
  String get ctxDocMemory;

  /// No description provided for @ctxDocKnowledge.
  ///
  /// In en, this message translates to:
  /// **'Knowledge base'**
  String get ctxDocKnowledge;

  /// No description provided for @ctxDocSoulDesc.
  ///
  /// In en, this message translates to:
  /// **'The AI\'s persona and style'**
  String get ctxDocSoulDesc;

  /// No description provided for @ctxDocUserDesc.
  ///
  /// In en, this message translates to:
  /// **'Your info and preferences'**
  String get ctxDocUserDesc;

  /// No description provided for @ctxDocAgentDesc.
  ///
  /// In en, this message translates to:
  /// **'Task experience and tips'**
  String get ctxDocAgentDesc;

  /// No description provided for @ctxDocMemoryDesc.
  ///
  /// In en, this message translates to:
  /// **'Long-term memory across scenarios'**
  String get ctxDocMemoryDesc;

  /// No description provided for @ctxDocKnowledgeDesc.
  ///
  /// In en, this message translates to:
  /// **'Reference knowledge base'**
  String get ctxDocKnowledgeDesc;

  /// No description provided for @scratchReadFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed to read'**
  String get scratchReadFailed;

  /// No description provided for @scratchEmptyFile.
  ///
  /// In en, this message translates to:
  /// **'(empty file)'**
  String get scratchEmptyFile;

  /// No description provided for @scratchEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'The scratchpad is empty'**
  String get scratchEmptyTitle;

  /// No description provided for @scratchEmptySubtitle.
  ///
  /// In en, this message translates to:
  /// **'Intermediate results from complex AI tasks are written here'**
  String get scratchEmptySubtitle;

  /// No description provided for @terminalTitle.
  ///
  /// In en, this message translates to:
  /// **'Terminal sandbox'**
  String get terminalTitle;

  /// No description provided for @terminalClear.
  ///
  /// In en, this message translates to:
  /// **'Clear'**
  String get terminalClear;

  /// No description provided for @terminalClose.
  ///
  /// In en, this message translates to:
  /// **'Close terminal'**
  String get terminalClose;

  /// No description provided for @terminalHint.
  ///
  /// In en, this message translates to:
  /// **'Type commands in the sandbox, or let the AI run them with the terminal_run tool'**
  String get terminalHint;

  /// No description provided for @terminalStreamError.
  ///
  /// In en, this message translates to:
  /// **'Terminal output stream error: {error}'**
  String terminalStreamError(String error);

  /// No description provided for @terminalNotReady.
  ///
  /// In en, this message translates to:
  /// **'Terminal environment is not ready (bash did not start). {diag}'**
  String terminalNotReady(String diag);

  /// No description provided for @terminalDiag.
  ///
  /// In en, this message translates to:
  /// **'\nDiagnostics: {diag}'**
  String terminalDiag(String diag);

  /// No description provided for @browserBack.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get browserBack;

  /// No description provided for @browserUrlHint.
  ///
  /// In en, this message translates to:
  /// **'Enter a URL or search term'**
  String get browserUrlHint;

  /// No description provided for @browserClose.
  ///
  /// In en, this message translates to:
  /// **'Close browser'**
  String get browserClose;

  /// No description provided for @browserAndroidOnly.
  ///
  /// In en, this message translates to:
  /// **'The browser is only supported on Android'**
  String get browserAndroidOnly;

  /// No description provided for @browserHint.
  ///
  /// In en, this message translates to:
  /// **'Browse directly, or let the AI drive it with browser_* tools'**
  String get browserHint;

  /// No description provided for @browserSnapshot.
  ///
  /// In en, this message translates to:
  /// **'Snapshot'**
  String get browserSnapshot;

  /// No description provided for @browserElements.
  ///
  /// In en, this message translates to:
  /// **'Page elements ({count})'**
  String browserElements(int count);

  /// No description provided for @browserCollapse.
  ///
  /// In en, this message translates to:
  /// **'Collapse'**
  String get browserCollapse;

  /// No description provided for @browserNoElements.
  ///
  /// In en, this message translates to:
  /// **'No visible interactive elements on this page'**
  String get browserNoElements;

  /// No description provided for @browserNoText.
  ///
  /// In en, this message translates to:
  /// **'(no text)'**
  String get browserNoText;

  /// No description provided for @searchTypeChat.
  ///
  /// In en, this message translates to:
  /// **'Chat'**
  String get searchTypeChat;

  /// No description provided for @searchTypeNote.
  ///
  /// In en, this message translates to:
  /// **'Note'**
  String get searchTypeNote;

  /// No description provided for @searchMessageCount.
  ///
  /// In en, this message translates to:
  /// **'{count} messages'**
  String searchMessageCount(int count);

  /// No description provided for @searchHint.
  ///
  /// In en, this message translates to:
  /// **'Search chats, notes…'**
  String get searchHint;

  /// No description provided for @searchEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'Type a keyword to search'**
  String get searchEmptyTitle;

  /// No description provided for @searchEmptySubtitle.
  ///
  /// In en, this message translates to:
  /// **'Search chats and notes'**
  String get searchEmptySubtitle;

  /// No description provided for @searchNoResults.
  ///
  /// In en, this message translates to:
  /// **'No results found'**
  String get searchNoResults;

  /// No description provided for @searchSearching.
  ///
  /// In en, this message translates to:
  /// **'Searching…'**
  String get searchSearching;

  /// No description provided for @tokenTitle.
  ///
  /// In en, this message translates to:
  /// **'Token usage'**
  String get tokenTitle;

  /// No description provided for @tokenModelDetails.
  ///
  /// In en, this message translates to:
  /// **'Model details'**
  String get tokenModelDetails;

  /// No description provided for @tokenTapToEdit.
  ///
  /// In en, this message translates to:
  /// **'Tap a card to edit pricing'**
  String get tokenTapToEdit;

  /// No description provided for @tokenClearAllTitle.
  ///
  /// In en, this message translates to:
  /// **'Clear all stats'**
  String get tokenClearAllTitle;

  /// No description provided for @tokenClearAllBody.
  ///
  /// In en, this message translates to:
  /// **'Clears token and cost stats for all vendors/models (pricing is kept).'**
  String get tokenClearAllBody;

  /// No description provided for @tokenClear.
  ///
  /// In en, this message translates to:
  /// **'Clear'**
  String get tokenClear;

  /// No description provided for @tokenClearModelTitle.
  ///
  /// In en, this message translates to:
  /// **'Clear this model'**
  String get tokenClearModelTitle;

  /// No description provided for @tokenClearModelBody.
  ///
  /// In en, this message translates to:
  /// **'Clears token and cost stats for \"{model}\" (pricing is kept).'**
  String tokenClearModelBody(String model);

  /// No description provided for @tokenEditPricing.
  ///
  /// In en, this message translates to:
  /// **'Edit pricing · {model}'**
  String tokenEditPricing(String model);

  /// No description provided for @tokenBillingMode.
  ///
  /// In en, this message translates to:
  /// **'Billing mode'**
  String get tokenBillingMode;

  /// No description provided for @tokenPerToken.
  ///
  /// In en, this message translates to:
  /// **'Per token'**
  String get tokenPerToken;

  /// No description provided for @tokenPerRequest.
  ///
  /// In en, this message translates to:
  /// **'Per request'**
  String get tokenPerRequest;

  /// No description provided for @tokenPriceInCny.
  ///
  /// In en, this message translates to:
  /// **'Prices use a currency unit of your choice'**
  String get tokenPriceInCny;

  /// No description provided for @tokenInputPrice.
  ///
  /// In en, this message translates to:
  /// **'Input price (per 1M)'**
  String get tokenInputPrice;

  /// No description provided for @tokenCachedInputPrice.
  ///
  /// In en, this message translates to:
  /// **'Cached input price (per 1M)'**
  String get tokenCachedInputPrice;

  /// No description provided for @tokenOutputPrice.
  ///
  /// In en, this message translates to:
  /// **'Output price (per 1M)'**
  String get tokenOutputPrice;

  /// No description provided for @tokenRequestPrice.
  ///
  /// In en, this message translates to:
  /// **'Price per request'**
  String get tokenRequestPrice;

  /// No description provided for @tokenSummary.
  ///
  /// In en, this message translates to:
  /// **'Summary'**
  String get tokenSummary;

  /// No description provided for @tokenTotal.
  ///
  /// In en, this message translates to:
  /// **'Total tokens'**
  String get tokenTotal;

  /// No description provided for @tokenRequests.
  ///
  /// In en, this message translates to:
  /// **'Requests'**
  String get tokenRequests;

  /// No description provided for @tokenTotalCost.
  ///
  /// In en, this message translates to:
  /// **'Total cost'**
  String get tokenTotalCost;

  /// No description provided for @tokenInput.
  ///
  /// In en, this message translates to:
  /// **'Input tokens'**
  String get tokenInput;

  /// No description provided for @tokenOutput.
  ///
  /// In en, this message translates to:
  /// **'Output tokens'**
  String get tokenOutput;

  /// No description provided for @tokenCacheHit.
  ///
  /// In en, this message translates to:
  /// **'Cache-hit tokens'**
  String get tokenCacheHit;

  /// No description provided for @tokenCacheHitRate.
  ///
  /// In en, this message translates to:
  /// **'Cache hit rate'**
  String get tokenCacheHitRate;

  /// No description provided for @tokenDistribution.
  ///
  /// In en, this message translates to:
  /// **'Model usage distribution'**
  String get tokenDistribution;

  /// No description provided for @tokenCellRequests.
  ///
  /// In en, this message translates to:
  /// **'Req'**
  String get tokenCellRequests;

  /// No description provided for @tokenCellInput.
  ///
  /// In en, this message translates to:
  /// **'In'**
  String get tokenCellInput;

  /// No description provided for @tokenCellOutput.
  ///
  /// In en, this message translates to:
  /// **'Out'**
  String get tokenCellOutput;

  /// No description provided for @tokenCellCache.
  ///
  /// In en, this message translates to:
  /// **'Cache'**
  String get tokenCellCache;

  /// No description provided for @tokenCellCost.
  ///
  /// In en, this message translates to:
  /// **'Cost'**
  String get tokenCellCost;

  /// No description provided for @tokenEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No token stats yet'**
  String get tokenEmptyTitle;

  /// No description provided for @tokenEmptySubtitle.
  ///
  /// In en, this message translates to:
  /// **'Stats accumulate by vendor + model after you chat'**
  String get tokenEmptySubtitle;

  /// No description provided for @tokenCompression.
  ///
  /// In en, this message translates to:
  /// **'Compression history'**
  String get tokenCompression;

  /// No description provided for @aboutTitle.
  ///
  /// In en, this message translates to:
  /// **'About'**
  String get aboutTitle;

  /// No description provided for @aboutTagline.
  ///
  /// In en, this message translates to:
  /// **'Your Personal Multi-Agent Assistant'**
  String get aboutTagline;

  /// No description provided for @aboutSectionInfo.
  ///
  /// In en, this message translates to:
  /// **'App info'**
  String get aboutSectionInfo;

  /// No description provided for @aboutVersion.
  ///
  /// In en, this message translates to:
  /// **'Version'**
  String get aboutVersion;

  /// No description provided for @aboutBuild.
  ///
  /// In en, this message translates to:
  /// **'Build'**
  String get aboutBuild;

  /// No description provided for @aboutFramework.
  ///
  /// In en, this message translates to:
  /// **'Framework'**
  String get aboutFramework;

  /// No description provided for @aboutSectionCapabilities.
  ///
  /// In en, this message translates to:
  /// **'Capabilities'**
  String get aboutSectionCapabilities;

  /// No description provided for @aboutCapChat.
  ///
  /// In en, this message translates to:
  /// **'AI chat'**
  String get aboutCapChat;

  /// No description provided for @aboutCapImage.
  ///
  /// In en, this message translates to:
  /// **'Image generation'**
  String get aboutCapImage;

  /// No description provided for @aboutCapVideo.
  ///
  /// In en, this message translates to:
  /// **'Video generation'**
  String get aboutCapVideo;

  /// No description provided for @aboutCapWeb.
  ///
  /// In en, this message translates to:
  /// **'Web search'**
  String get aboutCapWeb;

  /// No description provided for @aboutCapMemory.
  ///
  /// In en, this message translates to:
  /// **'Memory system'**
  String get aboutCapMemory;

  /// No description provided for @aboutCapNotes.
  ///
  /// In en, this message translates to:
  /// **'Note management'**
  String get aboutCapNotes;

  /// No description provided for @aboutSectionLicense.
  ///
  /// In en, this message translates to:
  /// **'Open source'**
  String get aboutSectionLicense;

  /// No description provided for @aboutViewLicenses.
  ///
  /// In en, this message translates to:
  /// **'View open-source licenses'**
  String get aboutViewLicenses;

  /// No description provided for @ackTitle.
  ///
  /// In en, this message translates to:
  /// **'Acknowledgements'**
  String get ackTitle;

  /// No description provided for @ackSapiens.
  ///
  /// In en, this message translates to:
  /// **'Sapiens AI is the parent company of Agnes AI. It builds advanced multimodal AI models and infrastructure to power the next generation of intelligent, creative and interactive products.'**
  String get ackSapiens;

  /// No description provided for @ackSlogan.
  ///
  /// In en, this message translates to:
  /// **'World-class AI for everyone.'**
  String get ackSlogan;

  /// No description provided for @ackMission.
  ///
  /// In en, this message translates to:
  /// **'Through Agnes AI we want to lower the barrier to high-quality AI, so developers, creators, startups and enterprises can bring advanced AI into their products and businesses more simply, reliably and affordably.'**
  String get ackMission;

  /// No description provided for @ackBelief.
  ///
  /// In en, this message translates to:
  /// **'We believe world-class AI should not belong to a few large institutions, but be a foundation every developer can use, every product can integrate, and every user can benefit from.'**
  String get ackBelief;

  /// No description provided for @ackAgnesSlogan.
  ///
  /// In en, this message translates to:
  /// **'Agnes AI — world-class AI for everyone.'**
  String get ackAgnesSlogan;

  /// No description provided for @ackMediaCredit.
  ///
  /// In en, this message translates to:
  /// **'The optional image and video generation tools of the original project use models made freely available by Agnes AI (this MIMI AI build does not enable them).'**
  String get ackMediaCredit;

  /// No description provided for @ackThanks.
  ///
  /// In en, this message translates to:
  /// **'Thank you, Sapiens AI, for opening world-class AI to everyone.'**
  String get ackThanks;

  /// No description provided for @speechTitle.
  ///
  /// In en, this message translates to:
  /// **'Speech service'**
  String get speechTitle;

  /// No description provided for @speechSample.
  ///
  /// In en, this message translates to:
  /// **'This is a speech synthesis test to preview the current voice service.'**
  String get speechSample;

  /// No description provided for @speechSaved.
  ///
  /// In en, this message translates to:
  /// **'Speech service settings saved'**
  String get speechSaved;

  /// No description provided for @speechSectionVendor.
  ///
  /// In en, this message translates to:
  /// **'Vendor'**
  String get speechSectionVendor;

  /// No description provided for @speechStop.
  ///
  /// In en, this message translates to:
  /// **'Stop reading'**
  String get speechStop;

  /// No description provided for @speechSaveConfig.
  ///
  /// In en, this message translates to:
  /// **'Save settings'**
  String get speechSaveConfig;

  /// No description provided for @speechPreview.
  ///
  /// In en, this message translates to:
  /// **'Preview'**
  String get speechPreview;

  /// No description provided for @speechModel.
  ///
  /// In en, this message translates to:
  /// **'Model'**
  String get speechModel;

  /// No description provided for @speechModelHint.
  ///
  /// In en, this message translates to:
  /// **'gpt-4o-mini-tts, etc.'**
  String get speechModelHint;

  /// No description provided for @speechVoiceIdHint.
  ///
  /// In en, this message translates to:
  /// **'Leave blank for the vendor default (e.g. alloy)'**
  String get speechVoiceIdHint;

  /// No description provided for @speechReadVoice.
  ///
  /// In en, this message translates to:
  /// **'Reading voice'**
  String get speechReadVoice;

  /// No description provided for @speechDefault.
  ///
  /// In en, this message translates to:
  /// **'Default'**
  String get speechDefault;

  /// No description provided for @speechInstallVoices.
  ///
  /// In en, this message translates to:
  /// **'Install voice packs'**
  String get speechInstallVoices;

  /// No description provided for @speechSystemSettings.
  ///
  /// In en, this message translates to:
  /// **'System settings'**
  String get speechSystemSettings;

  /// No description provided for @speechRate.
  ///
  /// In en, this message translates to:
  /// **'Speech rate'**
  String get speechRate;

  /// No description provided for @speechPitch.
  ///
  /// In en, this message translates to:
  /// **'Pitch'**
  String get speechPitch;

  /// No description provided for @ttsOpenSettingsFailed.
  ///
  /// In en, this message translates to:
  /// **'Unable to open system speech settings. Please go to: System settings → Text-to-speech output'**
  String get ttsOpenSettingsFailed;

  /// No description provided for @ttsCurrent.
  ///
  /// In en, this message translates to:
  /// **'Current selection'**
  String get ttsCurrent;

  /// No description provided for @ttsDefaultVoice.
  ///
  /// In en, this message translates to:
  /// **'Default (follows system)'**
  String get ttsDefaultVoice;

  /// No description provided for @ttsClear.
  ///
  /// In en, this message translates to:
  /// **'Clear'**
  String get ttsClear;

  /// No description provided for @ttsAvailable.
  ///
  /// In en, this message translates to:
  /// **'Available voices'**
  String get ttsAvailable;

  /// No description provided for @ttsNoVoices.
  ///
  /// In en, this message translates to:
  /// **'No TTS voices found. Tap the button below to install a voice pack in system settings.'**
  String get ttsNoVoices;

  /// No description provided for @ttsOpenSystem.
  ///
  /// In en, this message translates to:
  /// **'Open system speech settings'**
  String get ttsOpenSystem;

  /// No description provided for @ttsOpenSystemSub.
  ///
  /// In en, this message translates to:
  /// **'Install / choose more language voice packs in the system'**
  String get ttsOpenSystemSub;

  /// No description provided for @ttsGo.
  ///
  /// In en, this message translates to:
  /// **'Go'**
  String get ttsGo;

  /// No description provided for @ttsTip.
  ///
  /// In en, this message translates to:
  /// **'Tip: Android does not let apps download TTS voice data directly; voice packs are managed by the system \"Text-to-speech output\" (e.g. Google TTS engine). Pick an installed voice here, or use the button above to install more voices in the system.'**
  String get ttsTip;

  /// No description provided for @ttsChineseBadge.
  ///
  /// In en, this message translates to:
  /// **'Chinese'**
  String get ttsChineseBadge;

  /// No description provided for @mediaTitle.
  ///
  /// In en, this message translates to:
  /// **'Media'**
  String get mediaTitle;

  /// No description provided for @mediaEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No images or videos yet'**
  String get mediaEmptyTitle;

  /// No description provided for @mediaEmptySubtitle.
  ///
  /// In en, this message translates to:
  /// **'Ask the assistant in chat to generate some'**
  String get mediaEmptySubtitle;

  /// No description provided for @mediaDeleteConfirm.
  ///
  /// In en, this message translates to:
  /// **'Delete this media file?'**
  String get mediaDeleteConfirm;

  /// No description provided for @mediaFileMissing.
  ///
  /// In en, this message translates to:
  /// **'File does not exist'**
  String get mediaFileMissing;

  /// No description provided for @remindersTitle.
  ///
  /// In en, this message translates to:
  /// **'Scheduled tasks'**
  String get remindersTitle;

  /// No description provided for @remindersEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No scheduled tasks'**
  String get remindersEmptyTitle;

  /// No description provided for @remindersEmptySubtitle.
  ///
  /// In en, this message translates to:
  /// **'Ask the assistant in chat to set a reminder'**
  String get remindersEmptySubtitle;

  /// No description provided for @reminderDone.
  ///
  /// In en, this message translates to:
  /// **'Completed'**
  String get reminderDone;

  /// No description provided for @reminderExpired.
  ///
  /// In en, this message translates to:
  /// **'Expired'**
  String get reminderExpired;

  /// No description provided for @reminderWaiting.
  ///
  /// In en, this message translates to:
  /// **'Waiting'**
  String get reminderWaiting;

  /// No description provided for @reminderCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get reminderCancel;

  /// No description provided for @reminderCancelTitle.
  ///
  /// In en, this message translates to:
  /// **'Cancel reminder'**
  String get reminderCancelTitle;

  /// No description provided for @reminderCancelConfirm.
  ///
  /// In en, this message translates to:
  /// **'Cancel \"{title}\"?'**
  String reminderCancelConfirm(String title);

  /// No description provided for @reminderInMinutes.
  ///
  /// In en, this message translates to:
  /// **'in {count} min'**
  String reminderInMinutes(int count);

  /// No description provided for @reminderInHours.
  ///
  /// In en, this message translates to:
  /// **'in {count} h'**
  String reminderInHours(int count);

  /// No description provided for @imageCacheTitle.
  ///
  /// In en, this message translates to:
  /// **'Image cache'**
  String get imageCacheTitle;

  /// No description provided for @imageCacheClear.
  ///
  /// In en, this message translates to:
  /// **'Clear cache'**
  String get imageCacheClear;

  /// No description provided for @imageCacheClearConfirm.
  ///
  /// In en, this message translates to:
  /// **'Clear the image cache?\nThis deletes the cache of {count} images.'**
  String imageCacheClearConfirm(int count);

  /// No description provided for @imageCacheCleared.
  ///
  /// In en, this message translates to:
  /// **'Cache cleared'**
  String get imageCacheCleared;

  /// No description provided for @imageCacheCount.
  ///
  /// In en, this message translates to:
  /// **'{count} images'**
  String imageCacheCount(int count);

  /// No description provided for @imageCacheAbout.
  ///
  /// In en, this message translates to:
  /// **'About the cache'**
  String get imageCacheAbout;

  /// No description provided for @imageCacheAboutBody.
  ///
  /// In en, this message translates to:
  /// **'The image cache speeds up image loading. After clearing it, images need to be downloaded again.'**
  String get imageCacheAboutBody;

  /// No description provided for @logTitle.
  ///
  /// In en, this message translates to:
  /// **'Run log'**
  String get logTitle;

  /// No description provided for @logExportTooltip.
  ///
  /// In en, this message translates to:
  /// **'Export as Markdown and share'**
  String get logExportTooltip;

  /// No description provided for @logNothingToExport.
  ///
  /// In en, this message translates to:
  /// **'No logs to export'**
  String get logNothingToExport;

  /// No description provided for @logShareTitle.
  ///
  /// In en, this message translates to:
  /// **'{app} run log'**
  String logShareTitle(String app);

  /// No description provided for @logReportReady.
  ///
  /// In en, this message translates to:
  /// **'Markdown report generated; choose how to send it'**
  String get logReportReady;

  /// No description provided for @logCopied.
  ///
  /// In en, this message translates to:
  /// **'Log copied'**
  String get logCopied;

  /// No description provided for @logSize.
  ///
  /// In en, this message translates to:
  /// **'Log size: {size}'**
  String logSize(String size);

  /// No description provided for @logLines.
  ///
  /// In en, this message translates to:
  /// **'{count} lines'**
  String logLines(int count);

  /// No description provided for @logEmpty.
  ///
  /// In en, this message translates to:
  /// **'No logs'**
  String get logEmpty;

  /// No description provided for @skillEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No skills yet'**
  String get skillEmptyTitle;

  /// No description provided for @skillEmptyHint.
  ///
  /// In en, this message translates to:
  /// **'Just tell the AI in chat: \"create a Skill for me\"'**
  String get skillEmptyHint;

  /// No description provided for @skillEnabled.
  ///
  /// In en, this message translates to:
  /// **'Enabled'**
  String get skillEnabled;

  /// No description provided for @skillDescription.
  ///
  /// In en, this message translates to:
  /// **'Description'**
  String get skillDescription;

  /// No description provided for @skillTriggers.
  ///
  /// In en, this message translates to:
  /// **'Trigger keywords'**
  String get skillTriggers;

  /// No description provided for @notesTitle.
  ///
  /// In en, this message translates to:
  /// **'Notes'**
  String get notesTitle;

  /// No description provided for @notesEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No notes yet'**
  String get notesEmptyTitle;

  /// No description provided for @notesEmptySubtitle.
  ///
  /// In en, this message translates to:
  /// **'Tap + at the bottom right to create one, or ask the assistant in chat to take notes'**
  String get notesEmptySubtitle;

  /// No description provided for @notesDeleteTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete note'**
  String get notesDeleteTitle;

  /// No description provided for @notesDeleteConfirm.
  ///
  /// In en, this message translates to:
  /// **'Delete \"{title}\"?'**
  String notesDeleteConfirm(String title);

  /// No description provided for @notesExportFailed.
  ///
  /// In en, this message translates to:
  /// **'Export failed: {error}'**
  String notesExportFailed(String error);

  /// No description provided for @notesCreatedAt.
  ///
  /// In en, this message translates to:
  /// **'{date} {time} created'**
  String notesCreatedAt(String date, String time);

  /// No description provided for @notesEditTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit note'**
  String get notesEditTitle;

  /// No description provided for @notesNewTitle.
  ///
  /// In en, this message translates to:
  /// **'New note'**
  String get notesNewTitle;

  /// No description provided for @notesTitleHint.
  ///
  /// In en, this message translates to:
  /// **'Title'**
  String get notesTitleHint;

  /// No description provided for @notesBodyHint.
  ///
  /// In en, this message translates to:
  /// **'Start writing…\n\nMarkdown is supported'**
  String get notesBodyHint;

  /// No description provided for @notesMarkdownHint.
  ///
  /// In en, this message translates to:
  /// **'Markdown supported'**
  String get notesMarkdownHint;

  /// No description provided for @notesUntitled.
  ///
  /// In en, this message translates to:
  /// **'Untitled'**
  String get notesUntitled;

  /// No description provided for @notesSaved.
  ///
  /// In en, this message translates to:
  /// **'Saved'**
  String get notesSaved;

  /// No description provided for @notesSaveFailed.
  ///
  /// In en, this message translates to:
  /// **'Save failed: {error}'**
  String notesSaveFailed(String error);

  /// No description provided for @notesDiscardTitle.
  ///
  /// In en, this message translates to:
  /// **'Discard changes?'**
  String get notesDiscardTitle;

  /// No description provided for @notesDiscardBody.
  ///
  /// In en, this message translates to:
  /// **'Unsaved changes will be lost'**
  String get notesDiscardBody;

  /// No description provided for @notesDiscard.
  ///
  /// In en, this message translates to:
  /// **'Discard'**
  String get notesDiscard;

  /// No description provided for @timeDaysAgo.
  ///
  /// In en, this message translates to:
  /// **'{count} d ago'**
  String timeDaysAgo(int count);

  /// No description provided for @mcpAddTitle.
  ///
  /// In en, this message translates to:
  /// **'Add MCP server'**
  String get mcpAddTitle;

  /// No description provided for @mcpManualAdd.
  ///
  /// In en, this message translates to:
  /// **'Add manually'**
  String get mcpManualAdd;

  /// No description provided for @mcpCustomInfo.
  ///
  /// In en, this message translates to:
  /// **'Custom server details'**
  String get mcpCustomInfo;

  /// No description provided for @mcpTesting.
  ///
  /// In en, this message translates to:
  /// **'Testing connection…'**
  String get mcpTesting;

  /// No description provided for @mcpConnected.
  ///
  /// In en, this message translates to:
  /// **'Connection successful'**
  String get mcpConnected;

  /// No description provided for @mcpConnectedTo.
  ///
  /// In en, this message translates to:
  /// **'Connected to {name}'**
  String mcpConnectedTo(String name);

  /// No description provided for @mcpToolsFound.
  ///
  /// In en, this message translates to:
  /// **'Found {count} tools:'**
  String mcpToolsFound(int count);

  /// No description provided for @mcpConnectFailed.
  ///
  /// In en, this message translates to:
  /// **'Connection failed'**
  String get mcpConnectFailed;

  /// No description provided for @mcpDeleteTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete server'**
  String get mcpDeleteTitle;

  /// No description provided for @mcpDeleteConfirm.
  ///
  /// In en, this message translates to:
  /// **'Delete \"{name}\"?'**
  String mcpDeleteConfirm(String name);

  /// No description provided for @mcpEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No MCP servers'**
  String get mcpEmptyTitle;

  /// No description provided for @mcpEmptyHint.
  ///
  /// In en, this message translates to:
  /// **'Tap + at the bottom right to add a server'**
  String get mcpEmptyHint;

  /// No description provided for @mcpStatusConnected.
  ///
  /// In en, this message translates to:
  /// **'Connected'**
  String get mcpStatusConnected;

  /// No description provided for @mcpStatusDisconnected.
  ///
  /// In en, this message translates to:
  /// **'Not connected'**
  String get mcpStatusDisconnected;

  /// No description provided for @mcpStatusDisabled.
  ///
  /// In en, this message translates to:
  /// **'Disabled'**
  String get mcpStatusDisabled;

  /// No description provided for @mcpTest.
  ///
  /// In en, this message translates to:
  /// **'Test'**
  String get mcpTest;

  /// No description provided for @mcpFieldName.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get mcpFieldName;

  /// No description provided for @mcpFieldNameHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. GitHub MCP'**
  String get mcpFieldNameHint;

  /// No description provided for @mcpFieldUrl.
  ///
  /// In en, this message translates to:
  /// **'Server URL'**
  String get mcpFieldUrl;

  /// No description provided for @mcpFieldEndpoint.
  ///
  /// In en, this message translates to:
  /// **'Request path (default /)'**
  String get mcpFieldEndpoint;

  /// No description provided for @mcpFieldEndpointHint.
  ///
  /// In en, this message translates to:
  /// **'/ or /mcp'**
  String get mcpFieldEndpointHint;

  /// No description provided for @mcpFieldApiKey.
  ///
  /// In en, this message translates to:
  /// **'API Key (optional)'**
  String get mcpFieldApiKey;

  /// No description provided for @mcpAdd.
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get mcpAdd;

  /// No description provided for @mcpEditTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit MCP server'**
  String get mcpEditTitle;

  /// No description provided for @tabOffice.
  ///
  /// In en, this message translates to:
  /// **'Office'**
  String get tabOffice;

  /// No description provided for @tabTeamTasks.
  ///
  /// In en, this message translates to:
  /// **'Team tasks'**
  String get tabTeamTasks;

  /// No description provided for @tabChat.
  ///
  /// In en, this message translates to:
  /// **'Chat'**
  String get tabChat;

  /// No description provided for @onboardingWelcome.
  ///
  /// In en, this message translates to:
  /// **'Welcome to MIMI AI'**
  String get onboardingWelcome;

  /// No description provided for @onboardingSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Your personal multi-agent assistant. Chat, search, take notes and set reminders.'**
  String get onboardingSubtitle;

  /// No description provided for @onboardingStart.
  ///
  /// In en, this message translates to:
  /// **'Get started'**
  String get onboardingStart;

  /// No description provided for @onboardingLater.
  ///
  /// In en, this message translates to:
  /// **'Set up later'**
  String get onboardingLater;

  /// No description provided for @onboardingBackendTitle.
  ///
  /// In en, this message translates to:
  /// **'Set up AI'**
  String get onboardingBackendTitle;

  /// No description provided for @onboardingBackendHint.
  ///
  /// In en, this message translates to:
  /// **'Choose a provider and enter an API key'**
  String get onboardingBackendHint;

  /// No description provided for @onboardingKeyNotNeeded.
  ///
  /// In en, this message translates to:
  /// **'(not needed)'**
  String get onboardingKeyNotNeeded;

  /// No description provided for @onboardingFinish.
  ///
  /// In en, this message translates to:
  /// **'Finish'**
  String get onboardingFinish;

  /// No description provided for @vendorPickTitle.
  ///
  /// In en, this message translates to:
  /// **'Choose an AI provider'**
  String get vendorPickTitle;

  /// No description provided for @vendorDeleteTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete provider'**
  String get vendorDeleteTitle;

  /// No description provided for @vendorDeleteConfirm.
  ///
  /// In en, this message translates to:
  /// **'Delete \"{name}\"?'**
  String vendorDeleteConfirm(String name);

  /// No description provided for @vendorAddTitle.
  ///
  /// In en, this message translates to:
  /// **'Add API provider'**
  String get vendorAddTitle;

  /// No description provided for @vendorEditTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit API provider'**
  String get vendorEditTitle;

  /// No description provided for @vendorConfigureAgnes.
  ///
  /// In en, this message translates to:
  /// **'Configure Agnes'**
  String get vendorConfigureAgnes;

  /// No description provided for @vendorAgnesDesc.
  ///
  /// In en, this message translates to:
  /// **'Agnes is built in and generates images and video'**
  String get vendorAgnesDesc;

  /// No description provided for @vendorName.
  ///
  /// In en, this message translates to:
  /// **'Provider name'**
  String get vendorName;

  /// No description provided for @vendorNameHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. Gemini, OpenAI'**
  String get vendorNameHint;

  /// No description provided for @vendorBaseUrlOptional.
  ///
  /// In en, this message translates to:
  /// **'Base URL (optional)'**
  String get vendorBaseUrlOptional;

  /// No description provided for @vendorBuiltIn.
  ///
  /// In en, this message translates to:
  /// **'Built in'**
  String get vendorBuiltIn;

  /// No description provided for @vendorModelNotSet.
  ///
  /// In en, this message translates to:
  /// **'No model set'**
  String get vendorModelNotSet;

  /// No description provided for @vendorProtocol.
  ///
  /// In en, this message translates to:
  /// **'API format'**
  String get vendorProtocol;

  /// No description provided for @vendorFormatOpenAI.
  ///
  /// In en, this message translates to:
  /// **'OpenAI format'**
  String get vendorFormatOpenAI;

  /// No description provided for @vendorFormatAnthropic.
  ///
  /// In en, this message translates to:
  /// **'Anthropic format'**
  String get vendorFormatAnthropic;

  /// No description provided for @vendorAddButton.
  ///
  /// In en, this message translates to:
  /// **'Add provider'**
  String get vendorAddButton;

  /// No description provided for @commonAdd.
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get commonAdd;

  /// No description provided for @systemGroupLeft.
  ///
  /// In en, this message translates to:
  /// **'{name} left the group'**
  String systemGroupLeft(String name);

  /// No description provided for @chatLinkImageFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load the image from the link. Sending your message as text only.'**
  String get chatLinkImageFailed;

  /// No description provided for @systemNoNetwork.
  ///
  /// In en, this message translates to:
  /// **'No internet connection. Check it and try again'**
  String get systemNoNetwork;

  /// No description provided for @systemConfigureBackendFirst.
  ///
  /// In en, this message translates to:
  /// **'Set up AI in Settings first'**
  String get systemConfigureBackendFirst;

  /// No description provided for @systemAgentNoBackend.
  ///
  /// In en, this message translates to:
  /// **'{name} has no AI backend available'**
  String systemAgentNoBackend(String name);

  /// No description provided for @stepToolDetail.
  ///
  /// In en, this message translates to:
  /// **'Tool: {name}'**
  String stepToolDetail(String name);

  /// No description provided for @stepSucceeded.
  ///
  /// In en, this message translates to:
  /// **'Succeeded'**
  String get stepSucceeded;

  /// No description provided for @stepTaskDone.
  ///
  /// In en, this message translates to:
  /// **'Task done'**
  String get stepTaskDone;

  /// No description provided for @chatStopped.
  ///
  /// In en, this message translates to:
  /// **'Stopped'**
  String get chatStopped;

  /// No description provided for @stepWaitingInput.
  ///
  /// In en, this message translates to:
  /// **'Waiting for your input'**
  String get stepWaitingInput;

  /// No description provided for @stepWaitingVerify.
  ///
  /// In en, this message translates to:
  /// **'Waiting for verification'**
  String get stepWaitingVerify;

  /// No description provided for @chatThinkingTooLong.
  ///
  /// In en, this message translates to:
  /// **'The model took too long to think and the connection was closed. Please try again.'**
  String get chatThinkingTooLong;

  /// No description provided for @chatNoResponse.
  ///
  /// In en, this message translates to:
  /// **'(no response)'**
  String get chatNoResponse;

  /// No description provided for @mediaPreparing.
  ///
  /// In en, this message translates to:
  /// **'Preparing…'**
  String get mediaPreparing;

  /// No description provided for @mediaTaskDone.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get mediaTaskDone;

  /// No description provided for @mediaTaskFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed'**
  String get mediaTaskFailed;

  /// No description provided for @errNetwork.
  ///
  /// In en, this message translates to:
  /// **'The network connection is unstable. Check it and try again.'**
  String get errNetwork;

  /// No description provided for @errTimeout.
  ///
  /// In en, this message translates to:
  /// **'The request timed out. Please try again shortly.'**
  String get errTimeout;

  /// No description provided for @errAuth.
  ///
  /// In en, this message translates to:
  /// **'Backend authentication failed. Check your API key settings.'**
  String get errAuth;

  /// No description provided for @errRateLimitShort.
  ///
  /// In en, this message translates to:
  /// **'Too many requests. Wait a moment and try again.'**
  String get errRateLimitShort;

  /// No description provided for @errQuota.
  ///
  /// In en, this message translates to:
  /// **'Your account quota is insufficient. Check your plan.'**
  String get errQuota;

  /// No description provided for @errContextLength.
  ///
  /// In en, this message translates to:
  /// **'The content exceeds the model length limit. Try sending it in parts.'**
  String get errContextLength;

  /// No description provided for @errGeneric.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong. Please try again later.'**
  String get errGeneric;

  /// No description provided for @errPageTitle.
  ///
  /// In en, this message translates to:
  /// **'This page ran into an error'**
  String get errPageTitle;

  /// No description provided for @errPageBody.
  ///
  /// In en, this message translates to:
  /// **'Restart the app or go back and try again. The full error was logged and you can export the log.'**
  String get errPageBody;

  /// No description provided for @errExportShareLog.
  ///
  /// In en, this message translates to:
  /// **'Export and share run log'**
  String get errExportShareLog;

  /// No description provided for @errApiKeyInvalid.
  ///
  /// In en, this message translates to:
  /// **'The API key is invalid or expired (401)'**
  String get errApiKeyInvalid;

  /// No description provided for @errForbidden.
  ///
  /// In en, this message translates to:
  /// **'No permission or access denied (403)'**
  String get errForbidden;

  /// No description provided for @errNotFound.
  ///
  /// In en, this message translates to:
  /// **'The API URL or model does not exist (404). Check the URL and model name.'**
  String get errNotFound;

  /// No description provided for @errServerDown.
  ///
  /// In en, this message translates to:
  /// **'The server is temporarily unavailable ({code})'**
  String errServerDown(int code);

  /// No description provided for @errNetTimeout.
  ///
  /// In en, this message translates to:
  /// **'Network timeout. Check your network or Base URL.'**
  String get errNetTimeout;

  /// No description provided for @errCannotConnect.
  ///
  /// In en, this message translates to:
  /// **'Cannot connect to the server. Check your network or API URL.'**
  String get errCannotConnect;

  /// No description provided for @errUnknown.
  ///
  /// In en, this message translates to:
  /// **'Unknown error'**
  String get errUnknown;

  /// No description provided for @errRequestFailedCheckNet.
  ///
  /// In en, this message translates to:
  /// **'Request failed{code}. Check your network connection.'**
  String errRequestFailedCheckNet(String code);

  /// No description provided for @errRequestFailedCode.
  ///
  /// In en, this message translates to:
  /// **'Request failed ({code})'**
  String errRequestFailedCode(String code);

  /// No description provided for @errRequestException.
  ///
  /// In en, this message translates to:
  /// **'Request error: {error}'**
  String errRequestException(String error);

  /// No description provided for @errUnknownWithDetail.
  ///
  /// In en, this message translates to:
  /// **'Unknown error: {error}'**
  String errUnknownWithDetail(String error);

  /// No description provided for @errTruncated.
  ///
  /// In en, this message translates to:
  /// **'The reply was cut off by the length limit. Simplify the question or ask in several parts.'**
  String get errTruncated;

  /// No description provided for @errModelListAnthropic.
  ///
  /// In en, this message translates to:
  /// **'Anthropic does not support listing models'**
  String get errModelListAnthropic;

  /// No description provided for @errModelListUnsupported.
  ///
  /// In en, this message translates to:
  /// **'This provider does not support listing models'**
  String get errModelListUnsupported;

  /// No description provided for @errModelListFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed to fetch models: {error}'**
  String errModelListFailed(String error);

  /// No description provided for @toolBatchRunning.
  ///
  /// In en, this message translates to:
  /// **'Running {count} tools'**
  String toolBatchRunning(int count);

  /// No description provided for @toolBatchProgress.
  ///
  /// In en, this message translates to:
  /// **'Completed {done}/{count}'**
  String toolBatchProgress(int done, int count);

  /// No description provided for @exportChatTitle.
  ///
  /// In en, this message translates to:
  /// **'=== {app} chat transcript ==='**
  String exportChatTitle(String app);

  /// No description provided for @exportSession.
  ///
  /// In en, this message translates to:
  /// **'Session: {title}'**
  String exportSession(String title);

  /// No description provided for @exportTime.
  ///
  /// In en, this message translates to:
  /// **'Time: {time}'**
  String exportTime(String time);

  /// No description provided for @exportRoleUser.
  ///
  /// In en, this message translates to:
  /// **'User'**
  String get exportRoleUser;

  /// No description provided for @exportNotesTitle.
  ///
  /// In en, this message translates to:
  /// **'=== {app} notes export ==='**
  String exportNotesTitle(String app);

  /// No description provided for @exportExportedAt.
  ///
  /// In en, this message translates to:
  /// **'Exported at: {time}'**
  String exportExportedAt(String time);

  /// No description provided for @exportNotesCount.
  ///
  /// In en, this message translates to:
  /// **'{count} notes'**
  String exportNotesCount(int count);

  /// No description provided for @exportCreated.
  ///
  /// In en, this message translates to:
  /// **'Created: {time}'**
  String exportCreated(String time);

  /// No description provided for @exportUpdated.
  ///
  /// In en, this message translates to:
  /// **'Updated: {time}'**
  String exportUpdated(String time);

  /// No description provided for @exportShareTitle.
  ///
  /// In en, this message translates to:
  /// **'{app} export'**
  String exportShareTitle(String app);

  /// No description provided for @foregroundRunning.
  ///
  /// In en, this message translates to:
  /// **'{app} is running'**
  String foregroundRunning(String app);

  /// No description provided for @foregroundMessage.
  ///
  /// In en, this message translates to:
  /// **'Keeping the network connection and notifications alive'**
  String get foregroundMessage;

  /// No description provided for @noteExportCreatedOn.
  ///
  /// In en, this message translates to:
  /// **'Created on {date}'**
  String noteExportCreatedOn(String date);

  /// No description provided for @noteExportFilePrefix.
  ///
  /// In en, this message translates to:
  /// **'note'**
  String get noteExportFilePrefix;

  /// No description provided for @updateServerReturned.
  ///
  /// In en, this message translates to:
  /// **'The server returned {code}'**
  String updateServerReturned(int code);

  /// No description provided for @updateBadFormat.
  ///
  /// In en, this message translates to:
  /// **'Invalid update information format'**
  String get updateBadFormat;

  /// No description provided for @updateNetworkError.
  ///
  /// In en, this message translates to:
  /// **'Network error: {error}'**
  String updateNetworkError(String error);

  /// No description provided for @ttsNoChineseWarning.
  ///
  /// In en, this message translates to:
  /// **'No Chinese voice pack is installed, so Chinese text may not be read correctly. Install one in System settings → Text-to-speech output (e.g. the Google TTS engine).'**
  String get ttsNoChineseWarning;

  /// No description provided for @quickStartTitle.
  ///
  /// In en, this message translates to:
  /// **'Quick start'**
  String get quickStartTitle;

  /// No description provided for @quickStartSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Tap a card to fill the message box, edit it if you like, then press send.'**
  String get quickStartSubtitle;

  /// No description provided for @quickStartTripTitle.
  ///
  /// In en, this message translates to:
  /// **'Trip poster'**
  String get quickStartTripTitle;

  /// No description provided for @quickStartTripDesc.
  ///
  /// In en, this message translates to:
  /// **'Plan a short trip and design a poster'**
  String get quickStartTripDesc;

  /// No description provided for @quickStartTripPrompt.
  ///
  /// In en, this message translates to:
  /// **'Plan a 3-day 2-night trip to Chiang Mai for 2 people with a sample budget of 8,000 THB, relaxed style, and make a poster for the trip.'**
  String get quickStartTripPrompt;

  /// No description provided for @quickStartFortuneTitle.
  ///
  /// In en, this message translates to:
  /// **'Daily fortune card'**
  String get quickStartFortuneTitle;

  /// No description provided for @quickStartFortuneDesc.
  ///
  /// In en, this message translates to:
  /// **'Just for fun, a daily fortune card'**
  String get quickStartFortuneDesc;

  /// No description provided for @quickStartFortunePrompt.
  ///
  /// In en, this message translates to:
  /// **'Make a fun daily fortune card for someone born on a Monday (for entertainment only), with a lucky color and a short motto.'**
  String get quickStartFortunePrompt;

  /// No description provided for @quickStartTcasTitle.
  ///
  /// In en, this message translates to:
  /// **'TCAS portfolio'**
  String get quickStartTcasTitle;

  /// No description provided for @quickStartTcasDesc.
  ///
  /// In en, this message translates to:
  /// **'Outline a portfolio for university admission'**
  String get quickStartTcasDesc;

  /// No description provided for @quickStartTcasPrompt.
  ///
  /// In en, this message translates to:
  /// **'Help me outline a portfolio for a TCAS application. Sample student: Mali, Grade 12, interested in design, with 3 sample poster works. Tell me what to check on the official sources.'**
  String get quickStartTcasPrompt;

  /// No description provided for @quickStartClipTitle.
  ///
  /// In en, this message translates to:
  /// **'Trip recap clip'**
  String get quickStartClipTitle;

  /// No description provided for @quickStartClipDesc.
  ///
  /// In en, this message translates to:
  /// **'A short storyboard for a trip recap video'**
  String get quickStartClipDesc;

  /// No description provided for @quickStartClipPrompt.
  ///
  /// In en, this message translates to:
  /// **'Write a storyboard for a 30-second recap clip of the sample Chiang Mai trip: 5 scenes with captions.'**
  String get quickStartClipPrompt;

  /// No description provided for @aboutSectionCredits.
  ///
  /// In en, this message translates to:
  /// **'Credits'**
  String get aboutSectionCredits;

  /// No description provided for @aboutCreditsDweis.
  ///
  /// In en, this message translates to:
  /// **'MIMI AI is derived from the DWeis project, licensed under the MIT License. Copyright (c) 2026 3d-jq.'**
  String get aboutCreditsDweis;

  /// No description provided for @aboutCreditsTerminal.
  ///
  /// In en, this message translates to:
  /// **'The terminal sandbox module (operit_terminal) is adapted from Operit under LGPL-3.0 and bundles busybox (GPL-2.0), proot (GPL-2.0-or-later) and bash (GPL-3.0-or-later). Source code: https://github.com/3d-jq/personal-agent-app (folder android/operit_terminal).'**
  String get aboutCreditsTerminal;

  /// No description provided for @aboutCreditsLibraries.
  ///
  /// In en, this message translates to:
  /// **'Open-source libraries used by the app are listed under \"View open-source licenses\".'**
  String get aboutCreditsLibraries;

  /// No description provided for @agentsTitle.
  ///
  /// In en, this message translates to:
  /// **'Agents'**
  String get agentsTitle;

  /// No description provided for @navChats.
  ///
  /// In en, this message translates to:
  /// **'Chats'**
  String get navChats;

  /// No description provided for @toolDeepSearchStart.
  ///
  /// In en, this message translates to:
  /// **'Deep search started: {query}'**
  String toolDeepSearchStart(String query);

  /// No description provided for @toolDeepSearchRound.
  ///
  /// In en, this message translates to:
  /// **'Round {round} · searching \"{query}\"'**
  String toolDeepSearchRound(int round, String query);

  /// No description provided for @toolDeepSearchSynthesizing.
  ///
  /// In en, this message translates to:
  /// **'Writing the answer…'**
  String get toolDeepSearchSynthesizing;

  /// No description provided for @toolDeepSearchDone.
  ///
  /// In en, this message translates to:
  /// **'Deep search complete'**
  String get toolDeepSearchDone;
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
