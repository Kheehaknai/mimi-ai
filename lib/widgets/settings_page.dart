import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../core/agent_colors.dart';
import '../core/design_tokens.dart';
import '../core/app_router.dart';
import '../core/app_config.dart';
import '../core/service_locator.dart';
import '../l10n/locale_controller.dart';
import '../services/log_service.dart';
import '../services/theme_service.dart';
import '../services/update_service.dart';
import 'common_widgets.dart';
import '../services/tts_service_config.dart';
import '../services/tts_provider.dart';
import '../l10n/app_localizations.dart';

class SettingsPage extends StatefulWidget {
  const SettingsPage({super.key});
  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  @override
  void initState() {
    super.initState();
    getIt<ThemeService>().addListener(_rebuild);
  }

  @override
  void dispose() {
    getIt<ThemeService>().removeListener(_rebuild);
    super.dispose();
  }

  void _rebuild() => setState(() {});

  /// 当前语音服务厂商的中文/品牌名（设置入口 trailing 展示）。
  String _speechLabel(TtsProviderType t) => switch (t) {
        TtsProviderType.system => currentL10n().speechSystem,
        TtsProviderType.openai => 'OpenAI',
        TtsProviderType.minimax => 'MiniMax',
        TtsProviderType.siliconflow => 'SiliconFlow',
        TtsProviderType.doubao => 'Doubao',
      };

  Future<void> _checkUpdate(BuildContext context, AgentColors nc) async {
    _showLoadingDialog(context, nc, currentL10n().updateChecking);

    final current = AppConfig.version;
    UpdateInfo? info;
    try {
      info = await UpdateService.checkUpdate(current);
    } on UpdateException catch (e) {
      if (context.mounted) Navigator.pop(context);
      if (context.mounted) {
        _showResult(
          context,
          nc,
          currentL10n().updateCheckFailed,
          e.reason.isEmpty ? currentL10n().updateRetryLater : e.reason,
        );
      }
      return;
    }

    if (context.mounted) Navigator.pop(context);

    if (info == null) {
      if (context.mounted) {
        _showResult(context, nc, currentL10n().updateUpToDate, currentL10n().updateCurrentVersion(current));
      }
      return;
    }

    if (context.mounted) {
      _showUpdateDialog(context, nc, info);
    }
  }

  void _showResult(
    BuildContext context,
    AgentColors nc,
    String title,
    String msg,
  ) {
    showDialog(
      context: context,
      builder: (c) => AlertDialog(
        backgroundColor: nc.bgSubtle,
        title: Text(title, style: TextStyle(color: nc.textPrimary)),
        content: Text(msg, style: TextStyle(color: nc.textSecondary)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(c),
            child: Text(currentL10n().commonOk),
          ),
        ],
      ),
    );
  }

  void _showLoadingDialog(
    BuildContext context,
    AgentColors nc,
    String message,
  ) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (c) => AlertDialog(
        backgroundColor: nc.bgSubtle,
        content: Row(
          children: [
            SizedBox(
              width: 20,
              height: 20,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                valueColor: AlwaysStoppedAnimation(nc.textSecondary),
              ),
            ),
            const SizedBox(width: SpaceToken.lg),
            Text(
              message,
              style: TextStyle(color: nc.textPrimary, fontSize: FontToken.small),
            ),
          ],
        ),
      ),
    );
  }

  void _showUpdateDialog(
    BuildContext context,
    AgentColors nc,
    UpdateInfo info,
  ) {
    showDialog(
      context: context,
      builder: (c) => AlertDialog(
        backgroundColor: nc.bgSubtle,
        title: Row(
          children: [
            Icon(Icons.cloud_upload, color: nc.success, size: 24),
            const SizedBox(width: SpaceToken.sm),
            Text(
              currentL10n().updateNewVersion(info.version),
              style: TextStyle(color: nc.textPrimary, fontSize: FontToken.title),
            ),
          ],
        ),
        content: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                currentL10n().updateCurrentVersionLine(AppConfig.displayVersion),
                style: TextStyle(color: nc.textSecondary, fontSize: FontToken.small),
              ),
              if (info.notes.isNotEmpty) ...[
                const SizedBox(height: SpaceToken.md),
                Text(
                  info.notes,
                  style: TextStyle(color: nc.textPrimary, fontSize: FontToken.small),
                ),
              ],
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(c),
            child: Text(currentL10n().updateLater),
          ),
          if (info.apkUrl != null)
            TextButton(
              onPressed: () {
                Navigator.pop(c);
                _downloadAndInstall(context, nc, info.apkUrl!);
              },
              child: Text(currentL10n().updateNow, style: TextStyle(color: nc.success)),
            )
          else
            TextButton(
              onPressed: () => Navigator.pop(c),
              child: Text(currentL10n().updateNoPackage, style: TextStyle(color: nc.textSecondary)),
            ),
        ],
      ),
    );
  }

  Future<void> _downloadAndInstall(
    BuildContext context,
    AgentColors nc,
    String apkUrl,
  ) async {
    String? downloadPath;
    String downloadFailReason = currentL10n().updateCheckNetwork;

    // 下载进度（0.0 ~ 1.0）
    final progressNotifier = ValueNotifier<double?>(null); // null = 不确定模式

    if (context.mounted) {
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (c) => ValueListenableBuilder<double?>(
          valueListenable: progressNotifier,
          builder: (context, progress, _) {
            final done = progress != null && progress >= 1.0;
            return AlertDialog(
              backgroundColor: nc.bgSubtle,
              title: Text(
                done ? currentL10n().updateDownloadDone : currentL10n().updateDownloading,
                style: TextStyle(color: nc.textPrimary, fontSize: FontToken.title),
              ),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  LinearProgressIndicator(
                    value: done ? 1 : progress,
                    backgroundColor: nc.divider,
                    valueColor: AlwaysStoppedAnimation<Color>(nc.success),
                  ),
                  const SizedBox(height: SpaceToken.md),
                  Text(
                    done
                        ? currentL10n().updatePreparingInstall
                        : progress != null
                            ? '${(progress * 100).toStringAsFixed(0)}%'
                            : currentL10n().updateConnecting,
                    style: TextStyle(color: nc.textSecondary, fontSize: FontToken.small),
                  ),
                ],
              ),
            );
          },
        ),
      );
    }

    try {
      downloadPath = await UpdateService.downloadApk(
        apkUrl,
        onProgress: (received, total) {
          progressNotifier.value = total > 0 ? received / total : null;
        },
      );
    } on UpdateException catch (e) {
      downloadFailReason = e.reason.isEmpty ? currentL10n().updateCheckNetwork : e.reason;
    }

    progressNotifier.value = 1.0;
    progressNotifier.dispose();

    if (context.mounted) Navigator.pop(context);

    if (downloadPath == null) {
      if (context.mounted) {
        _showResult(context, nc, currentL10n().updateDownloadFailed, downloadFailReason);
      }
      return;
    }

    final apkPath = downloadPath; // 此处已确认非空，用于类型提升

    if (context.mounted) {
      _showLoadingDialog(context, nc, currentL10n().updateInstalling);
    }

    final success = await UpdateService.installApk(apkPath);

    if (context.mounted) Navigator.pop(context);

    if (!success && context.mounted) {
      _showResult(context, nc, currentL10n().updateInstallFailed, currentL10n().updateInstallManually);
    }
  }

  @override
  Widget build(BuildContext context) {
    final nc = AgentColors.of(context);

    return Scaffold(
      backgroundColor: nc.bgSubtle,
      appBar: AppTopBar(
        title: AppLocalizations.of(context).settingsTitle,
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: nc.textPrimary),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: ListView(
        physics: const ClampingScrollPhysics(),
        padding: const EdgeInsets.symmetric(horizontal: SpaceToken.lg),
        children: [
          const SizedBox(height: SpaceToken.sm),
          SectionHeader(title: AppLocalizations.of(context).settingsSectionApp, nc: nc),
          ElevatedCard(
            nc: nc,
            child: Column(
              children: [
                _SettingItem(
                  icon: Icons.wb_sunny,
                  label: AppLocalizations.of(context).settingsTheme,
                  trailing: switch (getIt<ThemeService>().mode) {
                    ThemeMode.dark => AppLocalizations.of(context).themeDark,
                    ThemeMode.system => AppLocalizations.of(context).themeSystem,
                    ThemeMode.light => AppLocalizations.of(context).themeLight,
                  },
                  onTap: () {
                    HapticFeedback.lightImpact();
                    final ts = getIt<ThemeService>();
                    final next = ts.mode == ThemeMode.light
                        ? ThemeMode.dark
                        : ts.mode == ThemeMode.dark
                            ? ThemeMode.system
                            : ThemeMode.light;
                    ts.setMode(next);
                  },
                ),
                Divider(
                  height: 0.5,
                  thickness: 0.5,
                  color: nc.divider,
                  indent: SpaceToken.lg + 20 + SpaceToken.md,
                  endIndent: 0,
                ),
                _BubbleColorItem(nc: nc),
                Divider(
                  height: 0.5,
                  thickness: 0.5,
                  color: nc.divider,
                  indent: SpaceToken.lg + 20 + SpaceToken.md,
                  endIndent: 0,
                ),
                _SettingItem(
                  icon: Icons.language,
                  label: AppLocalizations.of(context).settingsLanguage,
                  trailing: switch (LocaleController.instance.language) {
                    AppLanguage.thai => AppLocalizations.of(context).languageThai,
                    AppLanguage.english => AppLocalizations.of(context).languageEnglish,
                    AppLanguage.system => AppLocalizations.of(context).languageSystem,
                  },
                  onTap: () {
                    HapticFeedback.lightImpact();
                    _showLanguagePicker(context, nc);
                  },
                ),
                Divider(
                  height: 0.5,
                  thickness: 0.5,
                  color: nc.divider,
                  indent: SpaceToken.lg + 20 + SpaceToken.md,
                  endIndent: 0,
                ),
                _SettingItem(
                  icon: Icons.layers,
                  label: AppLocalizations.of(context).settingsModel,
                  trailing: AppLocalizations.of(context).settingsManage,
                  onTap: () {
                    HapticFeedback.lightImpact();
                    AppRouter.toModelSettings(context);
                  },
                ),
                Divider(
                  height: 0.5,
                  thickness: 0.5,
                  color: nc.divider,
                  indent: SpaceToken.lg + 20 + SpaceToken.md,
                  endIndent: 0,
                ),
                _SettingItem(
                  icon: Icons.delete,
                  label: AppLocalizations.of(context).settingsImageCache,
                  onTap: () {
                    HapticFeedback.lightImpact();
                    AppRouter.toImageCache(context);
                  },
                ),
              ],
            ),
          ),
          const SizedBox(height: SpaceToken.xl),
          SectionHeader(title: AppLocalizations.of(context).settingsSectionSpeech, nc: nc),
          ElevatedCard(
            nc: nc,
            child: _SettingItem(
              icon: Icons.record_voice_over,
              label: AppLocalizations.of(context).settingsSpeechService,
              trailing: _speechLabel(TtsServiceConfig.instance.type),
              onTap: () {
                HapticFeedback.lightImpact();
                AppRouter.toSpeechServices(context);
              },
            ),
          ),
          const SizedBox(height: SpaceToken.xl),
          SectionHeader(title: AppLocalizations.of(context).settingsSectionDebug, nc: nc),
          ElevatedCard(
            nc: nc,
            child: SwitchListTile(
              title: Text(AppLocalizations.of(context).settingsEnableLog, style: TextStyle(fontSize: FontToken.body, color: nc.textPrimary)),
              subtitle: Text(
                AppLocalizations.of(context).settingsEnableLogSubtitle,
                style: TextStyle(fontSize: FontToken.small, color: nc.textSecondary),
              ),
              value: log.enabled,
              onChanged: (v) async {
                HapticFeedback.lightImpact();
                await log.setEnabled(v);
                setState(() {});
              },
              activeThumbColor: nc.primary,
            ),
          ),
          const SizedBox(height: SpaceToken.xl),
          SectionHeader(title: AppLocalizations.of(context).settingsSectionAbout, nc: nc),
          ElevatedCard(
            nc: nc,
            child: Column(
              children: [
                _SettingItem(
                  icon: Icons.system_update,
                  label: AppLocalizations.of(context).settingsCheckUpdate,
                  trailing: AppConfig.displayVersion,
                  onTap: () => _checkUpdate(context, nc),
                ),
                Divider(
                  height: 0.5,
                  thickness: 0.5,
                  color: nc.divider,
                  indent: SpaceToken.lg + 20 + SpaceToken.md,
                  endIndent: 0,
                ),
                _SettingItem(
                  icon: Icons.article,
                  label: AppLocalizations.of(context).settingsRunLog,
                  trailing: log.enabled ? AppLocalizations.of(context).settingsOn : AppLocalizations.of(context).settingsOff,
                  onTap: () {
                    HapticFeedback.lightImpact();
                    AppRouter.toLog(context);
                  },
                ),
                Divider(
                  height: 0.5,
                  thickness: 0.5,
                  color: nc.divider,
                  indent: SpaceToken.lg + 20 + SpaceToken.md,
                  endIndent: 0,
                ),
                _SettingItem(
                  icon: Icons.analytics,
                  label: AppLocalizations.of(context).settingsTokenUsage,
                  trailing: AppLocalizations.of(context).settingsTokenUsageSubtitle,
                  onTap: () {
                    HapticFeedback.lightImpact();
                    AppRouter.toTokenUsage(context);
                  },
                ),
                Divider(
                  height: 0.5,
                  thickness: 0.5,
                  color: nc.divider,
                  indent: SpaceToken.lg + 20 + SpaceToken.md,
                  endIndent: 0,
                ),
                _SettingItem(
                  icon: Icons.info_outline,
                  label: AppLocalizations.of(context).settingsAbout,
                  onTap: () {
                    HapticFeedback.lightImpact();
                    AppRouter.toAbout(context);
                  },
                ),
                Divider(
                  height: 0.5,
                  thickness: 0.5,
                  color: nc.divider,
                  indent: SpaceToken.lg + 20 + SpaceToken.md,
                  endIndent: 0,
                ),
                _SettingItem(
                  icon: Icons.favorite,
                  label: AppLocalizations.of(context).settingsAcknowledgements,
                  onTap: () {
                    HapticFeedback.lightImpact();
                    AppRouter.toAcknowledgement(context);
                  },
                ),
              ],
            ),
          ),
          const SizedBox(height: SpaceToken.x3),
        ],
      ),
    );
  }
}

class _SettingItem extends StatelessWidget {
  final IconData? icon;
  final String label;
  final String? trailing;
  final VoidCallback? onTap;
  const _SettingItem({
    this.icon,
    required this.label,
    this.trailing,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final nc = AgentColors.of(context);
    return Material(
      color: Colors.transparent,
      child: PressableScale(
        onTap: onTap ?? () {},
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: SpaceToken.lg,
            vertical: SpaceToken.lg,
          ),
          child: Row(
            children: [
              if (icon != null) ...[
                Icon(icon, size: 20, color: nc.textSecondary),
                const SizedBox(width: SpaceToken.md),
              ],
              Expanded(
                child: Text(
                  label,
                  style: TextStyle(
                    fontSize: FontToken.body,
                    color: nc.textPrimary,
                    fontWeight: WeightToken.medium,
                  ),
                ),
              ),
              if (trailing != null)
                ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 140),
                  child: Text(
                    trailing!,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    textAlign: TextAlign.end,
                    style: TextStyle(fontSize: FontToken.body, color: nc.textSecondary),
                  ),
                ),
              const SizedBox(width: SpaceToken.xs),
              Icon(
                Icons.chevron_right,
                size: 18,
                color: nc.textDisabled,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ── 聊天气泡颜色 ──

const _bubbleColorOptions = <_ColorOption>[
  _ColorOption('default', null),
  _ColorOption('graphite', Color(0xFF8E8E93)),
  _ColorOption('indigo', Color(0xFF5856D6)),
  _ColorOption('teal', Color(0xFF5AC8FA)),
  _ColorOption('green', Color(0xFF34C759)),
  _ColorOption('orange', Color(0xFFFF9500)),
  _ColorOption('pink', Color(0xFFFF2D55)),
  _ColorOption('purple', Color(0xFFAF52DE)),
];

class _ColorOption {
  final String label;
  final Color? color;
  const _ColorOption(this.label, this.color);
}

class _BubbleColorItem extends StatelessWidget {
  final AgentColors nc;
  const _BubbleColorItem({required this.nc});

  static Widget _circle(Color color) => Container(
        width: 24,
        height: 24,
        decoration: BoxDecoration(color: color, shape: BoxShape.circle),
      );

  @override
  Widget build(BuildContext context) {
    final ts = getIt<ThemeService>();
    final current = ts.userBubbleColor ?? nc.primary;
    final label = ts.userBubbleColor == null ? AppLocalizations.of(context).bubbleDefault : '';
    return Material(
      color: Colors.transparent,
      child: PressableScale(
        onTap: () => _showBubbleColorPicker(context, nc, ts),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
          child: Row(
            children: [
              Icon(Icons.palette, size: 20, color: nc.textSecondary),
              const SizedBox(width: 14),
              Expanded(
                child: Text(
                  AppLocalizations.of(context).settingsBubbleColor,
                  style: TextStyle(fontSize: 15, color: nc.textPrimary),
                ),
              ),
              if (label.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 100),
                    child: Text(
                      label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(fontSize: 13, color: nc.textSecondary),
                    ),
                  ),
                ),
              _circle(current),
              const SizedBox(width: 8),
              Icon(
                Icons.chevron_right,
                size: 18,
                color: nc.textSecondary.withValues(alpha: 0.5),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

String _bubbleColorLabel(AppLocalizations l, String id) => switch (id) {
      'default' => l.bubbleDefault,
      'graphite' => l.bubbleGraphite,
      'indigo' => l.bubbleIndigo,
      'teal' => l.bubbleTeal,
      'green' => l.bubbleGreen,
      'orange' => l.bubbleOrange,
      'pink' => l.bubblePink,
      _ => l.bubblePurple,
    };

void _showLanguagePicker(BuildContext context, AgentColors nc) {
  final l = AppLocalizations.of(context);
  final controller = LocaleController.instance;
  showDialog(
    context: context,
    builder: (ctx) => SimpleDialog(
      backgroundColor: nc.bgSubtle,
      title: Text(
        l.settingsLanguage,
        style: TextStyle(fontSize: FontToken.title, color: nc.textPrimary),
      ),
      children: [
        for (final (lang, name) in [
          (AppLanguage.thai, l.languageThai),
          (AppLanguage.english, l.languageEnglish),
          (AppLanguage.system, l.languageSystem),
        ])
          SimpleDialogOption(
            onPressed: () {
              controller.setLanguage(lang);
              Navigator.pop(ctx);
            },
            child: Row(
              children: [
                Expanded(
                  child: Text(name, style: TextStyle(color: nc.textPrimary)),
                ),
                if (controller.language == lang)
                  Icon(Icons.check, size: 18, color: nc.primary),
              ],
            ),
          ),
      ],
    ),
  );
}

void _showBubbleColorPicker(BuildContext context, AgentColors nc, ThemeService ts) {
  final selected = ts.userBubbleColor;
  showDialog(
    context: context,
    builder: (ctx) => AlertDialog(
      title: Text(
        AppLocalizations.of(ctx).settingsBubbleColor,
        style: TextStyle(fontSize: FontToken.title, color: nc.textPrimary),
      ),
      content: Wrap(
        spacing: 12,
        runSpacing: 14,
        children: [
          for (final o in _bubbleColorOptions)
            GestureDetector(
              onTap: () {
                ts.setUserBubbleColor(o.color);
                Navigator.pop(ctx);
              },
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 48,
                    height: 48,
                    decoration: BoxDecoration(
                      color: o.color ?? nc.primary,
                      shape: BoxShape.circle,
                    ),
                    child: selected == o.color
                        ? const Icon(Icons.check, color: Colors.white, size: 22)
                        : null,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    _bubbleColorLabel(AppLocalizations.of(ctx), o.label),
                    style: TextStyle(
                      fontSize: 11,
                      color: nc.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    ),
  );
}
