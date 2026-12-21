import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../l10n/app_localizations.dart';
import '../core/agent_colors.dart';
import 'package:personal_agent_app/core/design_tokens.dart';
import '../core/service_locator.dart';
import '../widgets/ai_settings_sheet.dart';
import 'vendor_presets.dart';

class OnboardingPage extends StatefulWidget {
  final VoidCallback onComplete;
  const OnboardingPage({super.key, required this.onComplete});

  @override
  State<OnboardingPage> createState() => _OnboardingPageState();
}

class _OnboardingPageState extends State<OnboardingPage> {
  final _nameCtrl = TextEditingController();
  final _keyCtrl = TextEditingController();
  final _urlCtrl = TextEditingController();
  // MIMI AI: free providers first (Gemini, then local Ollama).
  String _selectedPreset = kVendorPresets.first.name;
  int _step = 0;

  VendorPreset get _preset => vendorPresetByName(_selectedPreset)!;

  bool get _canComplete => !_preset.needsKey || _keyCtrl.text.trim().isNotEmpty;

  @override
  void initState() {
    super.initState();
    _keyCtrl.addListener(_onKeyChanged);
    _applyPreset(_selectedPreset);
  }

  void _onKeyChanged() => setState(() {});

  void _applyPreset(String name) {
    final p = vendorPresetByName(name)!;
    _selectedPreset = name;
    _nameCtrl.text = p.name;
    _urlCtrl.text = p.baseUrl;
    _keyCtrl.clear();
    setState(() {});
  }

  void _complete() {
    if (!_canComplete) return;
    final preset = _preset;
    final typed = _keyCtrl.text.trim();
    final k = typed.isNotEmpty ? typed : VendorPreset.placeholderKey;
    final settings = getIt<AISettings>();
    settings.addVendor(
      VendorConfig(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        name: preset.name,
        apiKey: k,
        baseUrl: _urlCtrl.text.trim().isNotEmpty
            ? _urlCtrl.text.trim()
            : preset.baseUrl,
        model: preset.model,
      ),
    );
    settings.selectVendor(settings.vendors.last.id);
    widget.onComplete();
  }

  @override
  Widget build(BuildContext context) {
    final nc = AgentColors.of(context);
    final size = MediaQuery.of(context).size;

    return Scaffold(
      backgroundColor: nc.background,
      body: SafeArea(
        child: _step == 0 ? _buildWelcome(nc, size) : _buildConfig(nc),
      ),
    );
  }

  Widget _buildWelcome(AgentColors nc, Size size) {
    // Scrollable so large text / small screens never overflow; the Spacers
    // still push the buttons to the bottom when there is room.
    return LayoutBuilder(
      builder: (context, constraints) => SingleChildScrollView(
        child: ConstrainedBox(
          constraints: BoxConstraints(minHeight: constraints.maxHeight),
          child: IntrinsicHeight(child: _welcomeBody(nc)),
        ),
      ),
    );
  }

  Widget _welcomeBody(AgentColors nc) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 32),
      child: Column(
        children: [
          const Spacer(flex: 2),
          Container(
            width: 88,
            height: 88,
            decoration: BoxDecoration(
              color: nc.success.withValues(alpha: 0.1),
              shape: BoxShape.circle,
            ),
            child: Icon(Icons.smart_toy_outlined, size: 44, color: nc.success),
          ),
          const SizedBox(height: 24),
          Text(
            AppLocalizations.of(context).onboardingWelcome,
            style: TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.bold,
              color: nc.textPrimary,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            AppLocalizations.of(context).onboardingSubtitle,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 15,
              color: nc.textSecondary,
              height: 1.5,
            ),
          ),
          const Spacer(flex: 3),
          ElevatedButton(
            onPressed: () {
              HapticFeedback.lightImpact();
              setState(() => _step = 1);
            },
            style: ElevatedButton.styleFrom(
              minimumSize: const Size(double.infinity, 52),
            ),
            child: Text(
              AppLocalizations.of(context).onboardingStart,
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
            ),
          ),
          const SizedBox(height: 16),
          TextButton(
            onPressed: () {
              HapticFeedback.lightImpact();
              widget.onComplete();
            },
            child: Text(
              AppLocalizations.of(context).onboardingLater,
              style: TextStyle(fontSize: 15, color: nc.textSecondary),
            ),
          ),
          SizedBox(height: MediaQuery.of(context).padding.bottom + 16),
        ],
      ),
    );
  }

  Widget _buildConfig(AgentColors nc) {
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          IconButton(
            onPressed: () => setState(() => _step = 0),
            icon: Icon(Icons.chevron_left, size: 20, color: nc.textPrimary),
          ),
          const SizedBox(height: 8),
          Text(
            AppLocalizations.of(context).onboardingBackendTitle,
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
              color: nc.textPrimary,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            AppLocalizations.of(context).onboardingBackendHint,
            style: TextStyle(fontSize: 15, color: nc.textSecondary),
          ),
          const SizedBox(height: 24),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: kVendorPresets.map((p) {
              final sel = _selectedPreset == p.name;
              return GestureDetector(
                onTap: () {
                  HapticFeedback.lightImpact();
                  _applyPreset(p.name);
                },
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 10,
                  ),
                  decoration: BoxDecoration(
                    color: sel
                        ? nc.success.withValues(alpha: 0.12)
                        : nc.surface,
                    borderRadius: BorderRadius.circular(RadiusToken.md),
                    border: Border.all(
                      color: sel ? nc.success : nc.divider,
                      width: 1.2,
                    ),
                  ),
                  child: Text(
                    p.name,
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: sel ? FontWeight.w600 : FontWeight.w400,
                      color: sel ? nc.success : nc.textPrimary,
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
          const SizedBox(height: 24),
          TextField(
            controller: _keyCtrl,
            obscureText: true,
            decoration: InputDecoration(
              labelText: _preset.needsKey ? 'API Key *' : 'API Key',
              hintText: _preset.needsKey ? 'sk-...' : AppLocalizations.of(context).onboardingKeyNotNeeded,
              labelStyle: TextStyle(color: nc.textSecondary),
            ),
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _urlCtrl,
            decoration: InputDecoration(
              labelText: 'Base URL',
              labelStyle: TextStyle(color: nc.textSecondary),
            ),
          ),
          if (_preset.freeTierDataNotice) ...[
            const SizedBox(height: 16),
            Text(
              AppLocalizations.of(context).privacyFreeTierNotice,
              style: TextStyle(
                fontSize: 13,
                color: nc.textSecondary,
                height: 1.4,
              ),
            ),
          ],
          const SizedBox(height: 32),
          ElevatedButton(
            onPressed: _canComplete ? _complete : null,
            style: ElevatedButton.styleFrom(
              minimumSize: const Size(double.infinity, 52),
            ),
            child: Text(
              AppLocalizations.of(context).onboardingFinish,
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _keyCtrl.removeListener(_onKeyChanged);
    _keyCtrl.dispose();
    _urlCtrl.dispose();
    super.dispose();
  }
}
