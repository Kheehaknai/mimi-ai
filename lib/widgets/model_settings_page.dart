import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../core/agent_colors.dart';
import '../core/design_tokens.dart';
import '../core/service_locator.dart';
import '../l10n/locale_controller.dart';
import '../widgets/common_widgets.dart';
import 'ai_settings_sheet.dart';
import '../l10n/app_localizations.dart';

class ModelSettingsView extends StatefulWidget {
  const ModelSettingsView({super.key});
  @override
  State<ModelSettingsView> createState() => _ModelSettingsViewState();
}

class _ModelSettingsViewState extends State<ModelSettingsView> {
  final _aiSettings = getIt<AISettings>();

  static const _thinkingOptions = [
    ('low', 'low'),
    ('medium', 'medium'),
    ('high', 'high'),
  ];

  static const _contextWindowOptions = [
    (32000, '32K'),
    (64000, '64K'),
    (128000, '128K'),
    (256000, '256K'),
    (512000, '512K'),
    (1000000, '1M'),
  ];

  String _thinkingLabel(String v) {
    final l = currentL10n();
    return switch (v) {
      'low' => l.thinkingLow,
      'high' => l.thinkingHigh,
      _ => l.thinkingMedium,
    };
  }

  String _contextWindowLabel(int v) {
    return _contextWindowOptions
        .firstWhere((o) => o.$1 == v, orElse: () => (256000, '256K'))
        .$2;
  }

  void _showThinkingPicker() {
    final nc = AgentColors.of(context);
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (ctx) => Padding(
        padding: const EdgeInsets.only(bottom: 32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              margin: const EdgeInsets.only(top: 8),
              width: 36,
              height: 4,
              decoration: BoxDecoration(
                color: nc.divider,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 16),
              child: Text(
                AppLocalizations.of(ctx).modelThinkingEffort,
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: nc.textPrimary,
                ),
              ),
            ),
            Text(
              AppLocalizations.of(ctx).modelThinkingHint,
              style: TextStyle(fontSize: 13, color: nc.textSecondary),
            ),
            const SizedBox(height: 12),
            ..._thinkingOptions.map(
              (o) => ListTile(
                title: Text(
                  _thinkingLabel(o.$1),
                  style: TextStyle(fontSize: 15, color: nc.textPrimary),
                ),
                subtitle: Text(
                  o.$1 == 'low'
                      ? AppLocalizations.of(ctx).thinkingLowDesc
                      : o.$1 == 'medium'
                      ? AppLocalizations.of(ctx).thinkingMediumDesc
                        : AppLocalizations.of(ctx).thinkingHighDesc,
                  style: TextStyle(fontSize: 12, color: nc.textSecondary),
                ),
                trailing: _aiSettings.thinkingEffort == o.$1
                    ? Icon(Icons.check, color: nc.success)
                    : null,
                onTap: () {
                  setState(() => _aiSettings.thinkingEffort = o.$1);
                  _aiSettings.save();
                  Navigator.pop(ctx);
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showContextWindowPicker() {
    final nc = AgentColors.of(context);
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (ctx) => DraggableScrollableSheet(
        initialChildSize: 0.6,
        minChildSize: 0.3,
        maxChildSize: 0.8,
        expand: false,
        builder: (ctx, scrollController) => Padding(
          padding: const EdgeInsets.only(bottom: 32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                margin: const EdgeInsets.only(top: 8),
                width: 36,
                height: 4,
                decoration: BoxDecoration(
                  color: nc.divider,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 16),
                child: Text(
                  AppLocalizations.of(ctx).modelContextWindow,
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: nc.textPrimary,
                  ),
                ),
              ),
              Text(
                AppLocalizations.of(ctx).modelContextWindowHint,
                style: TextStyle(fontSize: 13, color: nc.textSecondary),
              ),
              const SizedBox(height: 12),
              Expanded(
                child: ListView(
                  controller: scrollController,
                  children: [
                    ..._contextWindowOptions.map(
                      (o) => ListTile(
                        title: Text(
                          o.$2,
                          style: TextStyle(fontSize: 15, color: nc.textPrimary),
                        ),
                        subtitle: Text(
                          '${o.$1} tokens',
                          style: TextStyle(fontSize: 12, color: nc.textSecondary),
                        ),
                        trailing: _aiSettings.contextWindowSize == o.$1
                            ? Icon(Icons.check, color: nc.success)
                            : null,
                        onTap: () {
                          setState(() => _aiSettings.contextWindowSize = o.$1);
                          _aiSettings.save();
                          Navigator.pop(ctx);
                        },
                      ),
                    ),
                    // 自定义输入
                    ListTile(
                      title: Text(
                        AppLocalizations.of(ctx).modelCustom,
                        style: TextStyle(fontSize: 15, color: nc.textPrimary),
                      ),
                      subtitle: Text(
                        AppLocalizations.of(ctx).modelCustomTokensHint,
                        style: TextStyle(fontSize: 12, color: nc.textSecondary),
                      ),
                      onTap: () {
                        Navigator.pop(ctx);
                        _showCustomContextWindowDialog();
                      },
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showCustomContextWindowDialog() {
    final nc = AgentColors.of(context);
    final controller = TextEditingController(
      text: _aiSettings.contextWindowSize.toString(),
    );
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: nc.surface,
        title: Text(
          AppLocalizations.of(ctx).modelCustomContextTitle,
          style: TextStyle(fontSize: 16, color: nc.textPrimary),
        ),
        content: TextField(
          controller: controller,
          keyboardType: TextInputType.number,
          decoration: InputDecoration(
            hintText: AppLocalizations.of(ctx).modelEnterTokens,
            hintStyle: TextStyle(color: nc.textSecondary),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(RadiusToken.sm),
            ),
          ),
          style: TextStyle(color: nc.textPrimary),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(AppLocalizations.of(ctx).commonCancel, style: TextStyle(color: nc.textSecondary)),
          ),
          TextButton(
            onPressed: () {
              final value = int.tryParse(controller.text);
              if (value != null && value > 0) {
                setState(() => _aiSettings.contextWindowSize = value);
                _aiSettings.save();
              }
              Navigator.pop(ctx);
            },
            child: Text(AppLocalizations.of(ctx).commonOk, style: TextStyle(color: nc.primary)),
          ),
        ],
      ),
    );
  }

  @override
  void initState() {
    super.initState();
    _aiSettings.load().then((_) => setState(() {}));
  }

  @override
  Widget build(BuildContext context) {
    final nc = AgentColors.of(context);
    final vendor = _aiSettings.selectedVendor;

    return Scaffold(
      backgroundColor: nc.background,
      appBar: AppTopBar(
        leading: IconButton(
          icon: Icon(Icons.arrow_back_ios_new, color: nc.textPrimary, size: 22),
          onPressed: () => Navigator.pop(context),
          tooltip: AppLocalizations.of(context).commonBack,
        ),
        title: AppLocalizations.of(context).modelTitle,
      ),
      body: ListView(
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.symmetric(horizontal: 16),
        children: [
          const SizedBox(height: 8),
          SectionHeader(title: AppLocalizations.of(context).modelSectionChat, nc: nc),
          _RoundedCard(
            nc: nc,
            children: [
              _SettingItem(
                icon: Icons.check_circle_outline,
                label: AppLocalizations.of(context).modelVendor,
                trailing: vendor?.name ?? AppLocalizations.of(context).modelNotConfigured,
                onTap: () {
                  HapticFeedback.lightImpact();
                  showBackendPicker(
                    context,
                    _aiSettings,
                    () => setState(() {}),
                  );
                },
              ),
              _SettingItem(
                icon: Icons.smart_toy_outlined,
                label: AppLocalizations.of(context).modelChatModel,
                trailing: vendor?.model.isNotEmpty == true
                    ? vendor!.model
                    : AppLocalizations.of(context).modelNotSet,
                onTap: () {
                  HapticFeedback.lightImpact();
                  if (vendor != null) {
                    showModelPicker(
                      context,
                      _aiSettings,
                      () => setState(() {}),
                    );
                  }
                },
              ),
              _SettingItem(
                icon: Icons.psychology,
                label: AppLocalizations.of(context).modelThinkingEffort,
                trailing: _thinkingLabel(_aiSettings.thinkingEffort),
                onTap: () {
                  HapticFeedback.lightImpact();
                  _showThinkingPicker();
                },
              ),
              _SettingItem(
                icon: Icons.apps,
                label: AppLocalizations.of(context).modelContextWindow,
                trailing: _contextWindowLabel(_aiSettings.contextWindowSize),
                onTap: () {
                  HapticFeedback.lightImpact();
                  _showContextWindowPicker();
                },
              ),
            ],
          ),
          const SizedBox(height: SpaceToken.xl),
          if (vendor != null) ...[
            SectionHeader(title: AppLocalizations.of(context).modelSectionVendorInfo, nc: nc),
            _RoundedCard(
              nc: nc,
              children: [
                _InfoRow(label: AppLocalizations.of(context).modelVendorName, value: vendor.name, nc: nc),
                _InfoRow(label: 'Base URL', value: vendor.baseUrl, nc: nc),
                _InfoRow(
                  label: 'API Key',
                  value:
                      // Never show key characters: screenshots leak them.
                      '•••••••• (${vendor.apiKey.length})',
                  nc: nc,
                ),
              ],
            ),
          ],
          const SizedBox(height: 40),
        ],
      ),
    );
  }
}

class _RoundedCard extends StatelessWidget {
  final AgentColors nc;
  final List<Widget> children;
  const _RoundedCard({required this.nc, required this.children});

  @override
  Widget build(BuildContext context) {
    return ElevatedCard(nc: nc, child: Column(children: children));
  }
}

class _SettingItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final String? trailing;
  final VoidCallback? onTap;
  const _SettingItem({
    required this.icon,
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
          padding: const EdgeInsets.symmetric(horizontal: SpaceToken.lg, vertical: SpaceToken.md),
          child: Row(
            children: [
              Icon(icon, size: 20, color: nc.textSecondary),
              const SizedBox(width: 14),
              Expanded(
                child: Text(
                  label,
                  style: TextStyle(
                    fontSize: 15,
                    color: nc.textPrimary,
                    fontWeight: FontWeight.w400,
                  ),
                ),
              ),
              if (trailing != null)
                Text(
                  trailing!,
                  style: TextStyle(fontSize: 15, color: nc.textSecondary),
                ),
              const SizedBox(width: 4),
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

class _InfoRow extends StatelessWidget {
  final String label;
  final String value;
  final AgentColors nc;
  const _InfoRow({required this.label, required this.value, required this.nc});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(
        children: [
          Text(label, style: TextStyle(fontSize: 15, color: nc.textSecondary)),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              value,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(fontSize: 15, color: nc.textPrimary),
            ),
          ),
        ],
      ),
    );
  }
}
