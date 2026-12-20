import 'package:flutter/material.dart';
import '../l10n/locale_controller.dart';
import 'package:flutter/services.dart';
import '../core/agent_colors.dart';
import '../core/design_tokens.dart';
import '../core/app_config.dart';
import 'common_widgets.dart';

class AboutView extends StatelessWidget {
  const AboutView({super.key});

  @override
  Widget build(BuildContext context) {
    final nc = AgentColors.of(context);

    return Scaffold(
      backgroundColor: nc.background,
      appBar: AppTopBar(
        leading: IconButton(
          icon: Icon(Icons.arrow_back_ios_new, color: nc.textPrimary, size: 22),
          onPressed: () => Navigator.pop(context),
          tooltip: currentL10n().commonBack,
        ),
        title: currentL10n().aboutTitle,
      ),
      body: ListView(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        children: [
          const SizedBox(height: 32),
          Center(
            child: Image.asset(
              'assets/branding/mimi_logo.png',
              width: 112,
              height: 112,
              filterQuality: FilterQuality.none,
              errorBuilder: (_, __, ___) =>
                  Icon(Icons.smart_toy_outlined, size: 64, color: nc.success),
            ),
          ),
          const SizedBox(height: 12),
          Center(
            child: Text(
              AppConfig.appName,
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.w700,
                color: nc.textPrimary,
              ),
            ),
          ),
          const SizedBox(height: 4),
          Center(
            child: Text(
              currentL10n().aboutTagline,
              style: TextStyle(fontSize: 15, color: nc.textSecondary),
            ),
          ),
          const SizedBox(height: 40),
          SectionHeader(title: currentL10n().aboutSectionInfo, nc: nc),
          _RoundedCard(
            nc: nc,
            children: [
              _InfoRow(label: currentL10n().aboutVersion, value: AppConfig.version, nc: nc),
              _InfoRow(label: currentL10n().aboutBuild, value: '2024.01', nc: nc),
              _InfoRow(label: currentL10n().aboutFramework, value: 'Flutter', nc: nc),
            ],
          ),
          const SizedBox(height: SpaceToken.xl),
          SectionHeader(title: currentL10n().aboutSectionCapabilities, nc: nc),
          _RoundedCard(
            nc: nc,
            children: [
              _CapabilityItem(
                icon: Icons.chat_bubble_outline,
                label: currentL10n().aboutCapChat,
                nc: nc,
              ),
              _CapabilityItem(
                icon: Icons.image,
                label: currentL10n().aboutCapImage,
                nc: nc,
              ),
              _CapabilityItem(
                icon: Icons.videocam,
                label: currentL10n().aboutCapVideo,
                nc: nc,
              ),
              _CapabilityItem(icon: Icons.public, label: currentL10n().aboutCapWeb, nc: nc),
              _CapabilityItem(
                icon: Icons.bookmark_border,
                label: currentL10n().aboutCapMemory,
                nc: nc,
              ),
              _CapabilityItem(icon: Icons.note, label: currentL10n().aboutCapNotes, nc: nc),
            ],
          ),
          const SizedBox(height: SpaceToken.xl),
          SectionHeader(title: currentL10n().aboutSectionLicense, nc: nc),
          _RoundedCard(
            nc: nc,
            children: [
              _SettingItem(
                icon: Icons.description,
                label: currentL10n().aboutViewLicenses,
                onTap: () {
                  HapticFeedback.lightImpact();
                  showLicensePage(
                    context: context,
                    applicationName: AppConfig.appName,
                    applicationVersion: AppConfig.version,
                  );
                },
              ),
            ],
          ),
          const SizedBox(height: SpaceToken.xl),
          SectionHeader(title: currentL10n().aboutSectionCredits, nc: nc),
          _RoundedCard(
            nc: nc,
            children: [
              for (final t in [
                currentL10n().aboutCreditsDweis,
                currentL10n().aboutCreditsTerminal,
                currentL10n().aboutCreditsLibraries,
              ])
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 12,
                  ),
                  child: SelectableText(
                    t,
                    style: TextStyle(
                      fontSize: 13.5,
                      height: 1.5,
                      color: nc.textSecondary,
                    ),
                  ),
                ),
            ],
          ),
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
          const Spacer(),
          Text(value, style: TextStyle(fontSize: 15, color: nc.textPrimary)),
        ],
      ),
    );
  }
}

class _CapabilityItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final AgentColors nc;
  const _CapabilityItem({
    required this.icon,
    required this.label,
    required this.nc,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(
        children: [
          Icon(icon, size: 20, color: nc.textSecondary),
          const SizedBox(width: 14),
          Text(label, style: TextStyle(fontSize: 15, color: nc.textPrimary)),
        ],
      ),
    );
  }
}

class _SettingItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback? onTap;
  const _SettingItem({required this.icon, required this.label, this.onTap});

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
