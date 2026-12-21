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
  String get officeTaskMonitorTitle => 'Task Monitor';

  @override
  String get officeTitle => 'Office';

  @override
  String get officeMockBadge => 'MOCK';

  @override
  String get officeMockBanner =>
      'MOCK — sample data, not real tasks (the team has no tasks yet)';

  @override
  String get officeAgentsHeader => 'Team status';

  @override
  String get officeTasksHeader => 'Tasks';

  @override
  String get officeNoTasks => 'No tasks yet';

  @override
  String get officeStatusUnknown => 'Unknown';

  @override
  String get officeStarted => 'Started';

  @override
  String get officeFinished => 'Finished';

  @override
  String get officeDuration => 'Took';

  @override
  String get officeResult => 'Result';

  @override
  String get officeError => 'Error';

  @override
  String get officeRunning => 'running';

  @override
  String get officeRequests => 'AI requests';

  @override
  String get officeVerdictPass => 'QA passed';

  @override
  String get officeVerdictFail => 'QA failed';

  @override
  String officeRework(int count) {
    return 'Sent back — rework #$count';
  }

  @override
  String get officeAttempt => 'Attempt';

  @override
  String get officeCurrentTask => 'Current task';

  @override
  String get officeLastTask => 'Last task';

  @override
  String get officeNothingYet => 'No task yet';

  @override
  String get officeAgentIdle => 'Idle';

  @override
  String get officeAgentThinking => 'Thinking';

  @override
  String get officeAgentReplied => 'Replied';

  @override
  String get officeAgentError => 'Error';

  @override
  String get officeAgentTimeout => 'Timed out';

  @override
  String get officeAgentCancelled => 'Cancelled';

  @override
  String get officeTaskQueued => 'Queued';

  @override
  String get officeTaskRunning => 'Running';

  @override
  String get officeTaskDone => 'Done';

  @override
  String get officeTaskError => 'Error';

  @override
  String get officeTaskTimeout => 'Timed out';

  @override
  String get officeTaskCancelled => 'Cancelled';

  @override
  String get officeZoomIn => 'Zoom in';

  @override
  String get officeZoomOut => 'Zoom out';

  @override
  String get officeZoomFit => 'Fit to screen';

  @override
  String get officeGroupFront => 'Front office';

  @override
  String get officeGroupManagement => 'Management';

  @override
  String get officeGroupAdvisor => 'Advisors';

  @override
  String get officeGroupProduction => 'Production';

  @override
  String get officeGroupQuality => 'Quality';

  @override
  String officeDurationSeconds(int s) {
    return '${s}s';
  }

  @override
  String officeDurationMinutes(int m, int s) {
    return '${m}m ${s}s';
  }

  @override
  String get officeCommandTeam => 'Command the team';

  @override
  String get settingsLanguage => 'Language';

  @override
  String get officeFlairChat1 => 'Out of coffee again';

  @override
  String get officeFlairChat2 => 'This meeting could be a message';

  @override
  String get officeFlairChat3 => 'The bug looks cute today';

  @override
  String get officeFlairChat4 => 'Is it Friday yet?';

  @override
  String get officeFlairChat5 => 'Who hit refresh again?';

  @override
  String get officeFlairChat6 => 'Done… I think';

  @override
  String officeTipWorking(String name, String task) {
    return '$name: working on $task';
  }

  @override
  String officeTipStatus(String name, String status) {
    return '$name: $status';
  }

  @override
  String officeTipIdle(String name, String doing) {
    return '$name: idle · $doing';
  }

  @override
  String officeTipSample(String text) {
    return 'Sample · $text';
  }

  @override
  String get officeDoSitting => 'resting at the desk';

  @override
  String get officeDoWalking => 'walking around';

  @override
  String get officeDoSofa => 'resting on the sofa';

  @override
  String get officeDoStool => 'sitting on a pouf';

  @override
  String get officeDoCafeOrder => 'ordering coffee';

  @override
  String get officeDoCafeTable => 'sipping coffee';

  @override
  String get officeDoChat => 'chatting';

  @override
  String get officeDoCarrying => 'carrying a task over';

  @override
  String get officeWaitingTeam => 'Waiting for the team';

  @override
  String officeTipWaiting(String name) {
    return '$name: waiting for the team';
  }

  @override
  String officeTipWaitingRework(String name, int round) {
    return '$name: waiting for the team · sent back #$round';
  }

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
  String rateLimitQueued(int seconds) {
    return 'Pacing requests to stay within the per-minute limit, sending in ${seconds}s';
  }

  @override
  String rateLimitFailed(int max) {
    return 'Too many requests (429). Retried $max times without success; please wait a minute and try again.';
  }

  @override
  String get rateLimitDaily =>
      'Daily quota for this model is used up (429). Try again tomorrow or switch model/vendor in Settings.';

  @override
  String get commonCancel => 'Cancel';

  @override
  String get commonDelete => 'Delete';

  @override
  String get commonRetry => 'Retry';

  @override
  String get commonSave => 'Save';

  @override
  String get commonBack => 'Back';

  @override
  String get stateErrorTitle => 'Something went wrong';

  @override
  String get chatMenuMore => 'More';

  @override
  String get chatMenuBrowser => 'Browser';

  @override
  String get chatMenuTerminal => 'Terminal sandbox';

  @override
  String get chatMenuNewChat => 'New chat';

  @override
  String get chatMenuSessionInfo => 'Session info';

  @override
  String get chatLoadingConversation => 'Loading conversation…';

  @override
  String get chatLoadOlder => 'Load earlier messages';

  @override
  String get chatLoadNewer => 'Load latest messages';

  @override
  String get chatInputCompressing => 'Compressing context…';

  @override
  String get chatInputReplyToContinue => 'Reply to continue…';

  @override
  String get chatInputAddCaption => 'Add a description (optional)';

  @override
  String chatInputMessageTo(String appName) {
    return 'Message $appName';
  }

  @override
  String get chatAiDisclaimer =>
      'AI can make mistakes. Please double-check important information.';

  @override
  String get chatAttachmentImageHint => 'Image · tap + to change';

  @override
  String get chatAttachmentDocHint => 'Document · tap + to change';

  @override
  String get drawerAgnesCredit =>
      'Image and video generation powered by Agnes-AI';

  @override
  String get drawerNotes => 'Notes';

  @override
  String get drawerMedia => 'Media';

  @override
  String get drawerAgentGroup => 'Agent Group';

  @override
  String get drawerRecent => 'Recent';

  @override
  String get drawerNoConversations => 'No conversations yet';

  @override
  String get drawerNewChat => 'New chat';

  @override
  String get drawerDeleteTitle => 'Delete conversation';

  @override
  String drawerDeleteConfirm(String title) {
    return 'Delete \"$title\"?';
  }

  @override
  String get groupLoadEarlier => 'View earlier messages';

  @override
  String groupLoadEarlierCount(int count) {
    return 'View earlier messages ($count)';
  }

  @override
  String get groupEmptyHint =>
      'Send a message and the system will dispatch agents to reply.\nYou can also @name an agent to join the discussion.';

  @override
  String get groupInputNoMembers => 'Add agents to the group first';

  @override
  String get groupInputHint => 'Say something, @name to summon an agent';

  @override
  String get groupInputFooter =>
      'Just send a message; agents are dispatched automatically';

  @override
  String groupParticipants(int count) {
    return '$count participating';
  }

  @override
  String groupRoundBadge(int round) {
    return 'Round $round';
  }

  @override
  String get groupMentionTitle => 'Choose an agent to @';

  @override
  String get toolWeather => 'Weather';

  @override
  String get toolSearxng => 'SearXNG search';

  @override
  String get toolTavily => 'Tavily search';

  @override
  String get toolWebFetch => 'Fetch web page';

  @override
  String get toolToolSearch => 'Discover tools';

  @override
  String get toolDeferExecute => 'Run deferred tool';

  @override
  String get toolGenerateImage => 'Generate image';

  @override
  String get toolGenerateVideo => 'Generate video';

  @override
  String get toolNone => 'No tools available';

  @override
  String chatUnreadMessages(int count) {
    return '$count new messages';
  }

  @override
  String get agentChatNeedConfig =>
      'Please configure an AI backend in Settings first';

  @override
  String get agentChatTimeout => '[Connection timed out, please retry]';

  @override
  String agentChatStart(String name) {
    return 'Start chatting with $name~';
  }

  @override
  String get agentEditNameRequired => 'Please enter an agent name';

  @override
  String get agentEditTitleNew => 'New agent';

  @override
  String get agentEditTitleEdit => 'Edit agent';

  @override
  String get agentEditName => 'Name';

  @override
  String get agentEditNameHint => 'e.g. Product manager';

  @override
  String get agentEditRole => 'Role description';

  @override
  String get agentEditRoleHint => 'One line about what it is good at';

  @override
  String get agentEditPromptSubtitle =>
      'Define the agent\'s role, style and behavior rules';

  @override
  String get agentEditPromptHint => '<role>\nYou are...\n</role>';

  @override
  String get agentEditBackend => 'AI backend';

  @override
  String get agentEditFollowGlobal => 'Follow global default';

  @override
  String get agentEditModel => 'Model';

  @override
  String get agentEditModelHint => 'e.g. gpt-4o, claude-3-opus';

  @override
  String get agentEditTools => 'Available tools';

  @override
  String get agentEditToolsSubtitle => 'Choose the tools this agent may use';

  @override
  String get contactEmptyTitle => 'No agents yet';

  @override
  String get contactEmptySubtitle =>
      'Tap + at the top right to create your first agent';

  @override
  String get contactGroupsHeader => 'Groups';

  @override
  String contactDeleteGroupConfirm(String name) {
    return 'Delete \"$name\"?';
  }

  @override
  String get contactDeleteAgentTitle => 'Delete agent';

  @override
  String contactDeleteAgentConfirm(String name) {
    return 'Delete \"$name\"?';
  }

  @override
  String get contactDeleteGroupTitle => 'Delete group';

  @override
  String get contactNewAgent => 'New agent';

  @override
  String get commonEdit => 'Edit';

  @override
  String groupMemberCount(int count) {
    return '$count members';
  }

  @override
  String get groupEditNameRequired => 'Please enter a group name';

  @override
  String get groupEditTitleNew => 'New group';

  @override
  String get groupEditTitleEdit => 'Edit group';

  @override
  String get groupEditName => 'Group name';

  @override
  String get groupEditDesc => 'Description (optional)';

  @override
  String get groupEditPickAgents => 'Choose agents';

  @override
  String get groupEditNoAgents =>
      'The agent library is empty. Create one first';

  @override
  String get messagesTitle => 'Messages';

  @override
  String get messagesEmptyTitle => 'No messages yet';

  @override
  String get messagesEmptySubtitle =>
      'Tap + at the top right to create a group chat, or open the Agent page to start chatting';

  @override
  String messagesYouPrefix(String text) {
    return 'You: $text';
  }

  @override
  String get messagesDeleteGroup => 'Delete group';

  @override
  String get messagesDeleteHistory => 'Delete chat history';

  @override
  String messagesDeleteGroupConfirm(String name) {
    return 'Delete \"$name\"?';
  }

  @override
  String messagesDeleteHistoryConfirm(String name) {
    return 'Delete your chat history with \"$name\"?';
  }

  @override
  String get messagesCreateGroup => 'Create group chat';

  @override
  String get timeJustNow => 'Just now';

  @override
  String timeMinutesAgo(int count) {
    return '$count min ago';
  }

  @override
  String timeHoursAgo(int count) {
    return '$count h ago';
  }

  @override
  String weekdayShort(String day) {
    String _temp0 = intl.Intl.selectLogic(day, {
      'mon': 'Mon',
      'tue': 'Tue',
      'wed': 'Wed',
      'thu': 'Thu',
      'fri': 'Fri',
      'sat': 'Sat',
      'other': 'Sun',
    });
    return '$_temp0';
  }

  @override
  String get toolLabel00 => 'Get location';

  @override
  String get toolLabel01 => 'SearXNG search';

  @override
  String get toolLabel02 => 'Tavily search';

  @override
  String get toolLabel03 => 'Deep search';

  @override
  String get toolLabel04 => 'Fetch web page';

  @override
  String get toolLabel05 => 'Set reminder';

  @override
  String get toolLabel06 => 'Generate image';

  @override
  String get toolLabel07 => 'Generate video';

  @override
  String get toolLabel08 => 'Save note';

  @override
  String get toolLabel09 => 'View notes';

  @override
  String get toolLabel10 => 'Read note';

  @override
  String get toolLabel11 => 'Update note';

  @override
  String get toolLabel12 => 'Delete note';

  @override
  String get toolLabel13 => 'Rich note';

  @override
  String get toolLabel14 => 'View calendar';

  @override
  String get toolLabel15 => 'Add calendar event';

  @override
  String get toolLabel16 => 'Delete calendar event';

  @override
  String get toolLabel17 => 'AI daily digest';

  @override
  String get toolLabel18 => 'List directory';

  @override
  String get toolLabel19 => 'Read file';

  @override
  String get toolLabel20 => 'Write file';

  @override
  String get toolLabel21 => 'Create directory';

  @override
  String get toolLabel22 => 'Delete file';

  @override
  String get toolLabel23 => 'Walk directory';

  @override
  String get toolLabel24 => 'View skills';

  @override
  String get toolLabel25 => 'Read skill';

  @override
  String get toolLabel26 => 'Read steps';

  @override
  String get toolLabel27 => 'Create skill';

  @override
  String get toolLabel28 => 'Match skill';

  @override
  String get toolLabel29 => 'Task plan · create';

  @override
  String get toolLabel30 => 'Task plan · update';

  @override
  String get toolLabel31 => 'Task plan · advance';

  @override
  String get toolLabel32 => 'Task plan · view';

  @override
  String get toolLabel33 => 'Task plan · verify';

  @override
  String get toolLabel34 => 'Task plan · clear';

  @override
  String get toolLabel35 => 'Discover tools';

  @override
  String get toolLabel36 => 'Run deferred tool';

  @override
  String get toolLabel37 => 'Get time';

  @override
  String get toolLabel38 => 'Ask the user';

  @override
  String get toolLabel39 => 'Browser navigate';

  @override
  String get toolLabel40 => 'Page snapshot';

  @override
  String get toolLabel41 => 'Click element';

  @override
  String get toolLabel42 => 'Type text';

  @override
  String get toolLabel43 => 'Fill form';

  @override
  String get toolLabel44 => 'Run script';

  @override
  String get toolLabel45 => 'Browser back';

  @override
  String get toolLabel46 => 'Close browser';

  @override
  String get toolLabel47 => 'Browser screenshot';

  @override
  String get toolLabel48 => 'Read page text';

  @override
  String get toolLabel49 => 'Extract article';

  @override
  String get toolLabel50 => 'Page info';

  @override
  String get toolLabel51 => 'Find elements';

  @override
  String get toolLabel52 => 'Scroll page';

  @override
  String get toolLabel53 => 'Wait for load';

  @override
  String get toolLabel54 => 'Search';

  @override
  String get toolLabel55 => 'Set user agent';

  @override
  String get toolLabel56 => 'Set viewport';

  @override
  String get toolLabel57 => 'Read cookies';

  @override
  String get toolLabel58 => 'Set cookies';

  @override
  String get toolLabel59 => 'Hover element';

  @override
  String get toolLabel60 => 'DOM outline';

  @override
  String get toolLabel61 => 'Scroll and collect';

  @override
  String get toolLabel62 => 'Check weather';

  @override
  String get toolLabelCtxRead => 'Context doc · read';

  @override
  String get toolLabelCtxWrite => 'Context doc · write';

  @override
  String get toolLabelDelegate => 'Delegate task';

  @override
  String toolLabelDelegateTo(String agent) {
    return 'Delegate task to \"$agent\"';
  }

  @override
  String get docLabelKnowledge => 'Knowledge base';

  @override
  String get settingsTitle => 'Settings';

  @override
  String get settingsSectionApp => 'Application';

  @override
  String get settingsTheme => 'Theme';

  @override
  String get themeLight => 'Light';

  @override
  String get themeDark => 'Dark';

  @override
  String get themeSystem => 'Follow system';

  @override
  String get settingsModel => 'Model';

  @override
  String get settingsManage => 'Manage';

  @override
  String get settingsImageCache => 'Image cache';

  @override
  String get settingsSectionSpeech => 'Speech service';

  @override
  String get settingsSpeechService => 'Speech service';

  @override
  String get speechSystem => 'System';

  @override
  String get settingsSectionDebug => 'Debug';

  @override
  String get settingsEnableLog => 'Enable logging';

  @override
  String get settingsEnableLogSubtitle => 'Record run logs for troubleshooting';

  @override
  String get settingsSectionAbout => 'About';

  @override
  String get settingsCheckUpdate => 'Check for updates';

  @override
  String get settingsRunLog => 'Run log';

  @override
  String get settingsOn => 'On';

  @override
  String get settingsOff => 'Off';

  @override
  String get settingsTokenUsage => 'Token usage';

  @override
  String get settingsTokenUsageSubtitle => 'Cost by vendor/model';

  @override
  String get settingsAbout => 'About';

  @override
  String get settingsAcknowledgements => 'Acknowledgements';

  @override
  String get settingsBubbleColor => 'Chat bubble color';

  @override
  String get bubbleDefault => 'Default';

  @override
  String get bubbleGraphite => 'Graphite';

  @override
  String get bubbleIndigo => 'Indigo';

  @override
  String get bubbleTeal => 'Teal';

  @override
  String get bubbleGreen => 'Green';

  @override
  String get bubbleOrange => 'Orange';

  @override
  String get bubblePink => 'Pink';

  @override
  String get bubblePurple => 'Purple';

  @override
  String get updateChecking => 'Checking for updates…';

  @override
  String get updateCheckFailed => 'Update check failed';

  @override
  String get updateRetryLater => 'Please try again later';

  @override
  String get updateUpToDate => 'You are up to date';

  @override
  String updateCurrentVersion(String version) {
    return 'Current v$version';
  }

  @override
  String get commonOk => 'OK';

  @override
  String updateNewVersion(String version) {
    return 'New version v$version available';
  }

  @override
  String updateCurrentVersionLine(String version) {
    return 'Current version: $version';
  }

  @override
  String get updateLater => 'Later';

  @override
  String get updateNow => 'Update now';

  @override
  String get updateNoPackage => 'No installer available';

  @override
  String get updateCheckNetwork => 'Please check your network and try again';

  @override
  String get updateDownloadDone => 'Download complete';

  @override
  String get updateDownloading => 'Downloading update…';

  @override
  String get updatePreparingInstall => 'Preparing to install…';

  @override
  String get updateConnecting => 'Connecting…';

  @override
  String get updateDownloadFailed => 'Download failed';

  @override
  String get updateInstalling => 'Installing…';

  @override
  String get updateInstallFailed => 'Install failed';

  @override
  String get updateInstallManually =>
      'Please install manually or check permission settings';

  @override
  String get modelTitle => 'Model';

  @override
  String get modelSectionChat => 'Chat settings';

  @override
  String get modelVendor => 'AI vendor';

  @override
  String get modelNotConfigured => 'Not configured';

  @override
  String get modelChatModel => 'Chat model';

  @override
  String get modelNotSet => 'Not set';

  @override
  String get modelThinkingEffort => 'Thinking effort';

  @override
  String get modelThinkingHint =>
      'Controls reasoning depth; only applies to models that support reasoning';

  @override
  String get thinkingLow => 'Low';

  @override
  String get thinkingMedium => 'Medium';

  @override
  String get thinkingHigh => 'High';

  @override
  String get thinkingLowDesc => 'Fast responses, good for simple tasks';

  @override
  String get thinkingMediumDesc => 'Balanced speed and depth (recommended)';

  @override
  String get thinkingHighDesc => 'Deep thinking, good for complex reasoning';

  @override
  String get modelContextWindow => 'Context window';

  @override
  String get modelContextWindowHint =>
      'Sets the model context window size. Context is compressed automatically at about 80% usage (small windows reserve output space and compress earlier).';

  @override
  String get modelCustom => 'Custom';

  @override
  String get modelCustomTokensHint => 'Enter a custom token count';

  @override
  String get modelCustomContextTitle => 'Custom context window';

  @override
  String get modelEnterTokens => 'Enter token count';

  @override
  String get modelSectionVendorInfo => 'Vendor info';

  @override
  String get modelVendorName => 'Name';

  @override
  String get bubbleCopied => 'Copied';

  @override
  String get bubbleCopy => 'Copy';

  @override
  String get bubbleSpeak => 'Read aloud';

  @override
  String get bubbleRegenerate => 'Regenerate';

  @override
  String bubbleSpeakFailed(String error) {
    return 'Read aloud failed: $error';
  }

  @override
  String get bubbleUnknownError => 'Unknown error';

  @override
  String get bubbleImageLoadFailed => 'Image failed to load';

  @override
  String get bubbleDocAttachment => 'Document attachment';

  @override
  String get bubbleThinking => 'Thinking';

  @override
  String bubbleStepFailed(String label) {
    return '$label (failed)';
  }

  @override
  String get bubbleThinkingAndTools => 'Thinking and tool calls';

  @override
  String get mediaPlayerOpenFailed => 'Unable to open the system player';

  @override
  String get mediaVideo => 'Video';

  @override
  String get mediaLoadFailed => 'Failed to load';

  @override
  String get mediaLoading => 'Loading…';

  @override
  String get mediaCopiedToClipboard => 'Copied to clipboard';

  @override
  String get mediaSavedToGallery => 'Saved to gallery';

  @override
  String mediaSaveFailed(String error) {
    return 'Save failed: $error';
  }

  @override
  String get mediaTapToPlay => 'Tap to play with the system player';

  @override
  String mediaPlayFailed(String error) {
    return 'Unable to play: $error';
  }

  @override
  String get mediaOpenWithPlayer => 'Open with player';

  @override
  String get modelPickerTitle => 'Choose model';

  @override
  String get modelPickerAuto => 'Auto select';

  @override
  String get modelPickerManual => 'Enter manually';

  @override
  String get modelPickerSwitchManual => 'Switch to manual entry';

  @override
  String get modelPickerNoModels => 'No available models found';

  @override
  String get modelPickerEnterName => 'Enter model name';

  @override
  String get modelPickerNameHint => 'e.g. gpt-4o, claude-3-5-sonnet';

  @override
  String get modelPickerUse => 'Use';

  @override
  String get sessionInfoNearThreshold =>
      'Near the compression threshold; auto-compress soon';

  @override
  String get sessionInfoHigh => 'Usage is high; watch context length';

  @override
  String get sessionInfoNormal => 'Usage is normal';

  @override
  String get sessionInfoTitle => 'Session info';

  @override
  String get sessionInfoContextUsage => 'Context window usage';

  @override
  String sessionInfoApprox(String used, String total) {
    return 'About $used / $total';
  }

  @override
  String sessionInfoEstimateNote(int percent) {
    return 'Values are estimates (not real tokenization); context is compressed automatically at about $percent% usage';
  }

  @override
  String get scratchTitle => 'AI scratchpad';

  @override
  String get attachAdd => 'Add attachment';

  @override
  String get attachImage => 'Image';

  @override
  String get attachDocument => 'Document';

  @override
  String attachPickFailed(String error) {
    return 'Failed to pick file: $error';
  }

  @override
  String get taskPlanDone => 'Done';

  @override
  String get taskPlanPendingVerify => 'Pending verification';

  @override
  String get ctxDocSoul => 'AI persona';

  @override
  String get ctxDocUser => 'User profile';

  @override
  String get ctxDocAgent => 'Task experience';

  @override
  String get ctxDocMemory => 'Long-term memory';

  @override
  String get ctxDocKnowledge => 'Knowledge base';

  @override
  String get ctxDocSoulDesc => 'The AI\'s persona and style';

  @override
  String get ctxDocUserDesc => 'Your info and preferences';

  @override
  String get ctxDocAgentDesc => 'Task experience and tips';

  @override
  String get ctxDocMemoryDesc => 'Long-term memory across scenarios';

  @override
  String get ctxDocKnowledgeDesc => 'Reference knowledge base';

  @override
  String get scratchReadFailed => 'Failed to read';

  @override
  String get scratchEmptyFile => '(empty file)';

  @override
  String get scratchEmptyTitle => 'The scratchpad is empty';

  @override
  String get scratchEmptySubtitle =>
      'Intermediate results from complex AI tasks are written here';

  @override
  String get terminalTitle => 'Terminal sandbox';

  @override
  String get terminalClear => 'Clear';

  @override
  String get terminalClose => 'Close terminal';

  @override
  String get terminalHint =>
      'Type commands in the sandbox, or let the AI run them with the terminal_run tool';

  @override
  String terminalStreamError(String error) {
    return 'Terminal output stream error: $error';
  }

  @override
  String terminalNotReady(String diag) {
    return 'Terminal environment is not ready (bash did not start). $diag';
  }

  @override
  String terminalDiag(String diag) {
    return '\nDiagnostics: $diag';
  }

  @override
  String get browserBack => 'Back';

  @override
  String get browserUrlHint => 'Enter a URL or search term';

  @override
  String get browserClose => 'Close browser';

  @override
  String get browserAndroidOnly => 'The browser is only supported on Android';

  @override
  String get browserHint =>
      'Browse directly, or let the AI drive it with browser_* tools';

  @override
  String get browserSnapshot => 'Snapshot';

  @override
  String browserElements(int count) {
    return 'Page elements ($count)';
  }

  @override
  String get browserCollapse => 'Collapse';

  @override
  String get browserNoElements =>
      'No visible interactive elements on this page';

  @override
  String get browserNoText => '(no text)';

  @override
  String get searchTypeChat => 'Chat';

  @override
  String get searchTypeNote => 'Note';

  @override
  String searchMessageCount(int count) {
    return '$count messages';
  }

  @override
  String get searchHint => 'Search chats, notes…';

  @override
  String get searchEmptyTitle => 'Type a keyword to search';

  @override
  String get searchEmptySubtitle => 'Search chats and notes';

  @override
  String get searchNoResults => 'No results found';

  @override
  String get searchSearching => 'Searching…';

  @override
  String get tokenTitle => 'Token usage';

  @override
  String get tokenModelDetails => 'Model details';

  @override
  String get tokenTapToEdit => 'Tap a card to edit pricing';

  @override
  String get tokenClearAllTitle => 'Clear all stats';

  @override
  String get tokenClearAllBody =>
      'Clears token and cost stats for all vendors/models (pricing is kept).';

  @override
  String get tokenClear => 'Clear';

  @override
  String get tokenClearModelTitle => 'Clear this model';

  @override
  String tokenClearModelBody(String model) {
    return 'Clears token and cost stats for \"$model\" (pricing is kept).';
  }

  @override
  String tokenEditPricing(String model) {
    return 'Edit pricing · $model';
  }

  @override
  String get tokenBillingMode => 'Billing mode';

  @override
  String get tokenPerToken => 'Per token';

  @override
  String get tokenPerRequest => 'Per request';

  @override
  String get tokenPriceInCny => 'Prices use a currency unit of your choice';

  @override
  String get tokenInputPrice => 'Input price (per 1M)';

  @override
  String get tokenCachedInputPrice => 'Cached input price (per 1M)';

  @override
  String get tokenOutputPrice => 'Output price (per 1M)';

  @override
  String get tokenRequestPrice => 'Price per request';

  @override
  String get tokenSummary => 'Summary';

  @override
  String get tokenTotal => 'Total tokens';

  @override
  String get tokenRequests => 'Requests';

  @override
  String get tokenTotalCost => 'Total cost';

  @override
  String get tokenInput => 'Input tokens';

  @override
  String get tokenOutput => 'Output tokens';

  @override
  String get tokenCacheHit => 'Cache-hit tokens';

  @override
  String get tokenCacheHitRate => 'Cache hit rate';

  @override
  String get tokenDistribution => 'Model usage distribution';

  @override
  String get tokenCellRequests => 'Req';

  @override
  String get tokenCellInput => 'In';

  @override
  String get tokenCellOutput => 'Out';

  @override
  String get tokenCellCache => 'Cache';

  @override
  String get tokenCellCost => 'Cost';

  @override
  String get tokenEmptyTitle => 'No token stats yet';

  @override
  String get tokenEmptySubtitle =>
      'Stats accumulate by vendor + model after you chat';

  @override
  String get tokenCompression => 'Compression history';

  @override
  String get aboutTitle => 'About';

  @override
  String get aboutTagline => 'Your Personal Multi-Agent Assistant';

  @override
  String get aboutSectionInfo => 'App info';

  @override
  String get aboutVersion => 'Version';

  @override
  String get aboutBuild => 'Build';

  @override
  String get aboutFramework => 'Framework';

  @override
  String get aboutSectionCapabilities => 'Capabilities';

  @override
  String get aboutCapChat => 'AI chat';

  @override
  String get aboutCapImage => 'Image generation';

  @override
  String get aboutCapVideo => 'Video generation';

  @override
  String get aboutCapWeb => 'Web search';

  @override
  String get aboutCapMemory => 'Memory system';

  @override
  String get aboutCapNotes => 'Note management';

  @override
  String get aboutSectionLicense => 'Open source';

  @override
  String get aboutViewLicenses => 'View open-source licenses';

  @override
  String get ackTitle => 'Acknowledgements';

  @override
  String get ackSapiens =>
      'Sapiens AI is the parent company of Agnes AI. It builds advanced multimodal AI models and infrastructure to power the next generation of intelligent, creative and interactive products.';

  @override
  String get ackSlogan => 'World-class AI for everyone.';

  @override
  String get ackMission =>
      'Through Agnes AI we want to lower the barrier to high-quality AI, so developers, creators, startups and enterprises can bring advanced AI into their products and businesses more simply, reliably and affordably.';

  @override
  String get ackBelief =>
      'We believe world-class AI should not belong to a few large institutions, but be a foundation every developer can use, every product can integrate, and every user can benefit from.';

  @override
  String get ackAgnesSlogan => 'Agnes AI — world-class AI for everyone.';

  @override
  String get ackMediaCredit =>
      'The optional image and video generation tools of the original project use models made freely available by Agnes AI (this MIMI AI build does not enable them).';

  @override
  String get ackThanks =>
      'Thank you, Sapiens AI, for opening world-class AI to everyone.';

  @override
  String get speechTitle => 'Speech service';

  @override
  String get speechSample =>
      'This is a speech synthesis test to preview the current voice service.';

  @override
  String get speechSaved => 'Speech service settings saved';

  @override
  String get speechSectionVendor => 'Vendor';

  @override
  String get speechStop => 'Stop reading';

  @override
  String get speechSaveConfig => 'Save settings';

  @override
  String get speechPreview => 'Preview';

  @override
  String get speechModel => 'Model';

  @override
  String get speechModelHint => 'gpt-4o-mini-tts, etc.';

  @override
  String get speechVoiceIdHint =>
      'Leave blank for the vendor default (e.g. alloy)';

  @override
  String get speechReadVoice => 'Reading voice';

  @override
  String get speechDefault => 'Default';

  @override
  String get speechInstallVoices => 'Install voice packs';

  @override
  String get speechSystemSettings => 'System settings';

  @override
  String get speechRate => 'Speech rate';

  @override
  String get speechPitch => 'Pitch';

  @override
  String get ttsOpenSettingsFailed =>
      'Unable to open system speech settings. Please go to: System settings → Text-to-speech output';

  @override
  String get ttsCurrent => 'Current selection';

  @override
  String get ttsDefaultVoice => 'Default (follows system)';

  @override
  String get ttsClear => 'Clear';

  @override
  String get ttsAvailable => 'Available voices';

  @override
  String get ttsNoVoices =>
      'No TTS voices found. Tap the button below to install a voice pack in system settings.';

  @override
  String get ttsOpenSystem => 'Open system speech settings';

  @override
  String get ttsOpenSystemSub =>
      'Install / choose more language voice packs in the system';

  @override
  String get ttsGo => 'Go';

  @override
  String get ttsTip =>
      'Tip: Android does not let apps download TTS voice data directly; voice packs are managed by the system \"Text-to-speech output\" (e.g. Google TTS engine). Pick an installed voice here, or use the button above to install more voices in the system.';

  @override
  String get ttsChineseBadge => 'Chinese';

  @override
  String get mediaTitle => 'Media';

  @override
  String get mediaEmptyTitle => 'No images or videos yet';

  @override
  String get mediaEmptySubtitle => 'Ask the assistant in chat to generate some';

  @override
  String get mediaDeleteConfirm => 'Delete this media file?';

  @override
  String get mediaFileMissing => 'File does not exist';

  @override
  String get remindersTitle => 'Scheduled tasks';

  @override
  String get remindersEmptyTitle => 'No scheduled tasks';

  @override
  String get remindersEmptySubtitle =>
      'Ask the assistant in chat to set a reminder';

  @override
  String get reminderDone => 'Completed';

  @override
  String get reminderExpired => 'Expired';

  @override
  String get reminderWaiting => 'Waiting';

  @override
  String get reminderCancel => 'Cancel';

  @override
  String get reminderCancelTitle => 'Cancel reminder';

  @override
  String reminderCancelConfirm(String title) {
    return 'Cancel \"$title\"?';
  }

  @override
  String reminderInMinutes(int count) {
    return 'in $count min';
  }

  @override
  String reminderInHours(int count) {
    return 'in $count h';
  }

  @override
  String get imageCacheTitle => 'Image cache';

  @override
  String get imageCacheClear => 'Clear cache';

  @override
  String imageCacheClearConfirm(int count) {
    return 'Clear the image cache?\nThis deletes the cache of $count images.';
  }

  @override
  String get imageCacheCleared => 'Cache cleared';

  @override
  String imageCacheCount(int count) {
    return '$count images';
  }

  @override
  String get imageCacheAbout => 'About the cache';

  @override
  String get imageCacheAboutBody =>
      'The image cache speeds up image loading. After clearing it, images need to be downloaded again.';

  @override
  String get logTitle => 'Run log';

  @override
  String get logExportTooltip => 'Export as Markdown and share';

  @override
  String get logNothingToExport => 'No logs to export';

  @override
  String logShareTitle(String app) {
    return '$app run log';
  }

  @override
  String get logReportReady =>
      'Markdown report generated; choose how to send it';

  @override
  String get logCopied => 'Log copied';

  @override
  String logSize(String size) {
    return 'Log size: $size';
  }

  @override
  String logLines(int count) {
    return '$count lines';
  }

  @override
  String get logEmpty => 'No logs';

  @override
  String get skillEmptyTitle => 'No skills yet';

  @override
  String get skillEmptyHint =>
      'Just tell the AI in chat: \"create a Skill for me\"';

  @override
  String get skillEnabled => 'Enabled';

  @override
  String get skillDescription => 'Description';

  @override
  String get skillTriggers => 'Trigger keywords';

  @override
  String get notesTitle => 'Notes';

  @override
  String get notesEmptyTitle => 'No notes yet';

  @override
  String get notesEmptySubtitle =>
      'Tap + at the bottom right to create one, or ask the assistant in chat to take notes';

  @override
  String get notesDeleteTitle => 'Delete note';

  @override
  String notesDeleteConfirm(String title) {
    return 'Delete \"$title\"?';
  }

  @override
  String notesExportFailed(String error) {
    return 'Export failed: $error';
  }

  @override
  String notesCreatedAt(String date, String time) {
    return '$date $time created';
  }

  @override
  String get notesEditTitle => 'Edit note';

  @override
  String get notesNewTitle => 'New note';

  @override
  String get notesTitleHint => 'Title';

  @override
  String get notesBodyHint => 'Start writing…\n\nMarkdown is supported';

  @override
  String get notesMarkdownHint => 'Markdown supported';

  @override
  String get notesUntitled => 'Untitled';

  @override
  String get notesSaved => 'Saved';

  @override
  String notesSaveFailed(String error) {
    return 'Save failed: $error';
  }

  @override
  String get notesDiscardTitle => 'Discard changes?';

  @override
  String get notesDiscardBody => 'Unsaved changes will be lost';

  @override
  String get notesDiscard => 'Discard';

  @override
  String timeDaysAgo(int count) {
    return '$count d ago';
  }

  @override
  String get mcpAddTitle => 'Add MCP server';

  @override
  String get mcpManualAdd => 'Add manually';

  @override
  String get mcpCustomInfo => 'Custom server details';

  @override
  String get mcpTesting => 'Testing connection…';

  @override
  String get mcpConnected => 'Connection successful';

  @override
  String mcpConnectedTo(String name) {
    return 'Connected to $name';
  }

  @override
  String mcpToolsFound(int count) {
    return 'Found $count tools:';
  }

  @override
  String get mcpConnectFailed => 'Connection failed';

  @override
  String get mcpDeleteTitle => 'Delete server';

  @override
  String mcpDeleteConfirm(String name) {
    return 'Delete \"$name\"?';
  }

  @override
  String get mcpEmptyTitle => 'No MCP servers';

  @override
  String get mcpEmptyHint => 'Tap + at the bottom right to add a server';

  @override
  String get mcpStatusConnected => 'Connected';

  @override
  String get mcpStatusDisconnected => 'Not connected';

  @override
  String get mcpStatusDisabled => 'Disabled';

  @override
  String get mcpTest => 'Test';

  @override
  String get mcpFieldName => 'Name';

  @override
  String get mcpFieldNameHint => 'e.g. GitHub MCP';

  @override
  String get mcpFieldUrl => 'Server URL';

  @override
  String get mcpFieldEndpoint => 'Request path (default /)';

  @override
  String get mcpFieldEndpointHint => '/ or /mcp';

  @override
  String get mcpFieldApiKey => 'API Key (optional)';

  @override
  String get mcpAdd => 'Add';

  @override
  String get mcpEditTitle => 'Edit MCP server';

  @override
  String get tabOffice => 'Office';

  @override
  String get tabTeamTasks => 'Team tasks';

  @override
  String get tabChat => 'Chat';

  @override
  String get onboardingWelcome => 'Welcome to MIMI AI';

  @override
  String get onboardingSubtitle =>
      'Your personal multi-agent assistant. Chat, search, take notes and set reminders.';

  @override
  String get onboardingStart => 'Get started';

  @override
  String get onboardingLater => 'Set up later';

  @override
  String get onboardingBackendTitle => 'Set up AI';

  @override
  String get onboardingBackendHint => 'Choose a provider and enter an API key';

  @override
  String get onboardingKeyNotNeeded => '(not needed)';

  @override
  String get onboardingFinish => 'Finish';

  @override
  String get vendorPickTitle => 'Choose an AI provider';

  @override
  String get vendorDeleteTitle => 'Delete provider';

  @override
  String vendorDeleteConfirm(String name) {
    return 'Delete \"$name\"?';
  }

  @override
  String get vendorAddTitle => 'Add API provider';

  @override
  String get vendorEditTitle => 'Edit API provider';

  @override
  String get vendorConfigureAgnes => 'Configure Agnes';

  @override
  String get vendorAgnesDesc =>
      'Agnes is built in and generates images and video';

  @override
  String get vendorName => 'Provider name';

  @override
  String get vendorNameHint => 'e.g. Gemini, OpenAI';

  @override
  String get vendorBaseUrlOptional => 'Base URL (optional)';

  @override
  String get vendorBuiltIn => 'Built in';

  @override
  String get vendorModelNotSet => 'No model set';

  @override
  String get vendorProtocol => 'API format';

  @override
  String get vendorFormatOpenAI => 'OpenAI format';

  @override
  String get vendorFormatAnthropic => 'Anthropic format';

  @override
  String get vendorAddButton => 'Add provider';

  @override
  String get commonAdd => 'Add';

  @override
  String systemGroupLeft(String name) {
    return '$name left the group';
  }

  @override
  String get chatLinkImageFailed =>
      'Couldn\'t load the image from the link. Sending your message as text only.';

  @override
  String get systemNoNetwork =>
      'No internet connection. Check it and try again';

  @override
  String get systemConfigureBackendFirst => 'Set up AI in Settings first';

  @override
  String systemAgentNoBackend(String name) {
    return '$name has no AI backend available';
  }

  @override
  String stepToolDetail(String name) {
    return 'Tool: $name';
  }

  @override
  String get stepSucceeded => 'Succeeded';

  @override
  String get stepTaskDone => 'Task done';

  @override
  String get chatStopped => 'Stopped';

  @override
  String get stepWaitingInput => 'Waiting for your input';

  @override
  String get stepWaitingVerify => 'Waiting for verification';

  @override
  String get chatThinkingTooLong =>
      'The model took too long to think and the connection was closed. Please try again.';

  @override
  String get chatNoResponse => '(no response)';

  @override
  String get mediaPreparing => 'Preparing…';

  @override
  String get mediaTaskDone => 'Done';

  @override
  String get mediaTaskFailed => 'Failed';

  @override
  String get errNetwork =>
      'The network connection is unstable. Check it and try again.';

  @override
  String get errTimeout => 'The request timed out. Please try again shortly.';

  @override
  String get errAuth =>
      'Backend authentication failed. Check your API key settings.';

  @override
  String get errRateLimitShort =>
      'Too many requests. Wait a moment and try again.';

  @override
  String get errQuota => 'Your account quota is insufficient. Check your plan.';

  @override
  String get errContextLength =>
      'The content exceeds the model length limit. Try sending it in parts.';

  @override
  String get errGeneric => 'Something went wrong. Please try again later.';

  @override
  String get errPageTitle => 'This page ran into an error';

  @override
  String get errPageBody =>
      'Restart the app or go back and try again. The full error was logged and you can export the log.';

  @override
  String get errExportShareLog => 'Export and share run log';

  @override
  String get errApiKeyInvalid => 'The API key is invalid or expired (401)';

  @override
  String get errForbidden => 'No permission or access denied (403)';

  @override
  String get errNotFound =>
      'The API URL or model does not exist (404). Check the URL and model name.';

  @override
  String errServerDown(int code) {
    return 'The server is temporarily unavailable ($code)';
  }

  @override
  String get errNetTimeout =>
      'Network timeout. Check your network or Base URL.';

  @override
  String get errCannotConnect =>
      'Cannot connect to the server. Check your network or API URL.';

  @override
  String get errUnknown => 'Unknown error';

  @override
  String errRequestFailedCheckNet(String code) {
    return 'Request failed$code. Check your network connection.';
  }

  @override
  String errRequestFailedCode(String code) {
    return 'Request failed ($code)';
  }

  @override
  String errRequestException(String error) {
    return 'Request error: $error';
  }

  @override
  String errUnknownWithDetail(String error) {
    return 'Unknown error: $error';
  }

  @override
  String get errTruncated =>
      'The reply was cut off by the length limit. Simplify the question or ask in several parts.';

  @override
  String get errModelListAnthropic =>
      'Anthropic does not support listing models';

  @override
  String get errModelListUnsupported =>
      'This provider does not support listing models';

  @override
  String errModelListFailed(String error) {
    return 'Failed to fetch models: $error';
  }

  @override
  String toolBatchRunning(int count) {
    return 'Running $count tools';
  }

  @override
  String toolBatchProgress(int done, int count) {
    return 'Completed $done/$count';
  }

  @override
  String exportChatTitle(String app) {
    return '=== $app chat transcript ===';
  }

  @override
  String exportSession(String title) {
    return 'Session: $title';
  }

  @override
  String exportTime(String time) {
    return 'Time: $time';
  }

  @override
  String get exportRoleUser => 'User';

  @override
  String exportNotesTitle(String app) {
    return '=== $app notes export ===';
  }

  @override
  String exportExportedAt(String time) {
    return 'Exported at: $time';
  }

  @override
  String exportNotesCount(int count) {
    return '$count notes';
  }

  @override
  String exportCreated(String time) {
    return 'Created: $time';
  }

  @override
  String exportUpdated(String time) {
    return 'Updated: $time';
  }

  @override
  String exportShareTitle(String app) {
    return '$app export';
  }

  @override
  String foregroundRunning(String app) {
    return '$app is running';
  }

  @override
  String get foregroundMessage =>
      'Keeping the network connection and notifications alive';

  @override
  String noteExportCreatedOn(String date) {
    return 'Created on $date';
  }

  @override
  String get noteExportFilePrefix => 'note';

  @override
  String updateServerReturned(int code) {
    return 'The server returned $code';
  }

  @override
  String get updateBadFormat => 'Invalid update information format';

  @override
  String updateNetworkError(String error) {
    return 'Network error: $error';
  }

  @override
  String get ttsNoChineseWarning =>
      'No Chinese voice pack is installed, so Chinese text may not be read correctly. Install one in System settings → Text-to-speech output (e.g. the Google TTS engine).';

  @override
  String get quickStartTitle => 'Quick start';

  @override
  String get quickStartSubtitle =>
      'Tap a card to fill the message box, edit it if you like, then press send.';

  @override
  String get quickStartTripTitle => 'Trip poster';

  @override
  String get quickStartTripDesc => 'Plan a short trip and design a poster';

  @override
  String get quickStartTripPrompt =>
      'Plan a 3-day 2-night trip to Chiang Mai for 2 people with a sample budget of 8,000 THB, relaxed style, and make a poster for the trip.';

  @override
  String get quickStartFortuneTitle => 'Daily fortune card';

  @override
  String get quickStartFortuneDesc => 'Just for fun, a daily fortune card';

  @override
  String get quickStartFortunePrompt =>
      'Make a fun daily fortune card for someone born on a Monday (for entertainment only), with a lucky color and a short motto.';

  @override
  String get quickStartTcasTitle => 'TCAS portfolio';

  @override
  String get quickStartTcasDesc =>
      'Outline a portfolio for university admission';

  @override
  String get quickStartTcasPrompt =>
      'Help me outline a portfolio for a TCAS application. Sample student: Mali, Grade 12, interested in design, with 3 sample poster works. Tell me what to check on the official sources.';

  @override
  String get quickStartClipTitle => 'Trip recap clip';

  @override
  String get quickStartClipDesc => 'A short storyboard for a trip recap video';

  @override
  String get quickStartClipPrompt =>
      'Write a storyboard for a 30-second recap clip of the sample Chiang Mai trip: 5 scenes with captions.';

  @override
  String get aboutSectionCredits => 'Credits';

  @override
  String get aboutCreditsDweis =>
      'MIMI AI is derived from the DWeis project, licensed under the MIT License. Copyright (c) 2026 3d-jq.';

  @override
  String get aboutCreditsTerminal =>
      'The terminal sandbox module (operit_terminal) is adapted from Operit under LGPL-3.0 and bundles busybox (GPL-2.0), proot (GPL-2.0-or-later) and bash (GPL-3.0-or-later). Source code: https://github.com/3d-jq/personal-agent-app (folder android/operit_terminal).';

  @override
  String get aboutCreditsLibraries =>
      'Open-source libraries used by the app are listed under \"View open-source licenses\".';

  @override
  String get agentsTitle => 'Agents';

  @override
  String get navChats => 'Chats';

  @override
  String toolDeepSearchStart(String query) {
    return 'Deep search started: $query';
  }

  @override
  String toolDeepSearchRound(int round, String query) {
    return 'Round $round · searching \"$query\"';
  }

  @override
  String get toolDeepSearchSynthesizing => 'Writing the answer…';

  @override
  String get toolDeepSearchDone => 'Deep search complete';
}
