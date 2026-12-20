import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../l10n/app_localizations.dart';
import '../core/agent_colors.dart';
import 'package:personal_agent_app/core/design_tokens.dart';
import 'ai_settings.dart';
import 'common_widgets.dart';
import 'vendor_config.dart';
import 'vendor_presets.dart';

void showBackendPicker(BuildContext context, AISettings s, VoidCallback cb) {
  final nc = AgentColors.of(context);
  showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
    ),
    builder: (ctx) => SingleChildScrollView(
      padding: const EdgeInsets.only(bottom: 24),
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
              AppLocalizations.of(context).vendorPickTitle,
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: nc.textPrimary,
              ),
            ),
          ),
          ...s.vendors.map(
            (v) => _VendorTile(
              vendor: v,
              isSelected: s.selectedVendorId == v.id,
              onSelect: () {
                s.selectVendor(v.id);
                cb();
                Navigator.pop(ctx);
              },
              onEdit: () {
                Navigator.pop(ctx);
                _showEditVendor(context, s, v, cb);
              },
              onDelete: () async {
                Navigator.pop(ctx);
                final ok = await showDialog<bool>(
                  context: context,
                  builder: (c) => AlertDialog(
                    title: Text(AppLocalizations.of(context).vendorDeleteTitle),
                    content: Text(AppLocalizations.of(context).vendorDeleteConfirm(v.name)),
                    actions: [
                      TextButton(
                        onPressed: () => Navigator.pop(c, false),
                        child: Text(AppLocalizations.of(context).commonCancel),
                      ),
                      TextButton(
                        onPressed: () => Navigator.pop(c, true),
                        child: Text(AppLocalizations.of(context).commonDelete),
                      ),
                    ],
                  ),
                );
                if (ok == true) {
                  s.removeVendor(v.id);
                  cb();
                }
              },
            ),
          ),
          const SizedBox(height: 8),
          _AddVendorTile(
            onTap: () {
              HapticFeedback.lightImpact();
              Navigator.pop(ctx);
              _showAddVendor(context, s, cb);
            },
          ),
        ],
      ),
    ),
  );
}

void _showAddVendor(BuildContext context, AISettings s, VoidCallback cb) {
  final nCtrl = TextEditingController(),
      kCtrl = TextEditingController(),
      uCtrl = TextEditingController();
  showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
    ),
    builder: (ctx) => _AddVendorBody(
      nameCtrl: nCtrl,
      keyCtrl: kCtrl,
      urlCtrl: uCtrl,
      settings: s,
      onChanged: cb,
    ),
  );
}

class _AddVendorBody extends StatefulWidget {
  final TextEditingController nameCtrl, keyCtrl, urlCtrl;
  final AISettings settings;
  final VoidCallback onChanged;
  const _AddVendorBody({
    required this.nameCtrl,
    required this.keyCtrl,
    required this.urlCtrl,
    required this.settings,
    required this.onChanged,
  });
  @override
  State<_AddVendorBody> createState() => _AddVendorBodyState();
}

class _AddVendorBodyState extends State<_AddVendorBody> {
  String _protocol = 'openai';

  /// MIMI AI: preset picked from the chips; fills name/URL and gives a model.
  VendorPreset? _preset;

  void _applyPreset(VendorPreset p) {
    setState(() {
      _preset = p;
      _protocol = 'openai';
      widget.nameCtrl.text = p.name;
      widget.urlCtrl.text = p.baseUrl;
    });
  }

  VendorPreset? get _matchingPreset {
    final p = _preset;
    if (p == null) return null;
    return widget.nameCtrl.text.trim() == p.name ? p : null;
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(
        left: 20,
        right: 20,
        top: 20,
        bottom: MediaQuery.of(context).viewInsets.bottom + 20,
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              AppLocalizations.of(context).vendorAddTitle,
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: kVendorPresets
                  .map(
                    (p) => ChoiceChip(
                      label: Text(p.name),
                      selected: _preset?.name == p.name,
                      onSelected: (_) => _applyPreset(p),
                    ),
                  )
                  .toList(),
            ),
            if (_preset?.freeTierDataNotice == true) ...[
              const SizedBox(height: 8),
              Text(
                AppLocalizations.of(context).privacyFreeTierNotice,
                style: const TextStyle(fontSize: 12),
              ),
            ],
            const SizedBox(height: 16),
            TextField(
              controller: widget.nameCtrl,
              decoration: InputDecoration(
                labelText: AppLocalizations.of(context).vendorName,
                hintText: AppLocalizations.of(context).vendorNameHint,
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: widget.keyCtrl,
              // MIMI AI: hide the key so it never shows in screenshots/demo clips.
              obscureText: true,
              decoration: const InputDecoration(
                labelText: 'API Key',
                hintText: 'sk-...',
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: widget.urlCtrl,
              decoration: InputDecoration(
                labelText: AppLocalizations.of(context).vendorBaseUrlOptional,
                hintText: 'https://api.openai.com/v1',
              ),
            ),
            const SizedBox(height: 12),
            _ProtocolSelector(
              value: _protocol,
              onChanged: (p) => setState(() => _protocol = p),
            ),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: () {
                final preset = _matchingPreset;
                final n = widget.nameCtrl.text.trim();
                var k = cleanApiKey(widget.keyCtrl.text);
                if (k.isEmpty && preset != null && !preset.needsKey) {
                  k = VendorPreset.placeholderKey;
                }
                if (n.isEmpty || k.isEmpty) return;
                final u = widget.urlCtrl.text.trim().isNotEmpty
                    ? widget.urlCtrl.text.trim()
                    : 'https://api.deepseek.com/v1';
                widget.settings.addVendor(
                  VendorConfig(
                    id: DateTime.now().millisecondsSinceEpoch.toString(),
                    name: n,
                    apiKey: k,
                    baseUrl: u,
                    model: preset?.model ?? '',
                    protocol: _protocol,
                  ),
                );
                widget.onChanged();
                Navigator.of(context).pop();
              },
              child: Text(AppLocalizations.of(context).commonAdd),
            ),
          ],
        ),
      ),
    );
  }
}

void _showEditVendor(
  BuildContext context,
  AISettings s,
  VendorConfig v,
  VoidCallback cb,
) {
  final nCtrl = TextEditingController(text: v.name),
      kCtrl = TextEditingController(text: v.apiKey),
      uCtrl = TextEditingController(text: v.baseUrl);
  showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
    ),
    builder: (ctx) => _EditVendorBody(
      vendor: v,
      nameCtrl: nCtrl,
      keyCtrl: kCtrl,
      urlCtrl: uCtrl,
      settings: s,
      onChanged: cb,
    ),
  );
}

class _EditVendorBody extends StatefulWidget {
  final VendorConfig vendor;
  final TextEditingController nameCtrl, keyCtrl, urlCtrl;
  final AISettings settings;
  final VoidCallback onChanged;
  const _EditVendorBody({
    required this.vendor,
    required this.nameCtrl,
    required this.keyCtrl,
    required this.urlCtrl,
    required this.settings,
    required this.onChanged,
  });
  @override
  State<_EditVendorBody> createState() => _EditVendorBodyState();
}

class _EditVendorBodyState extends State<_EditVendorBody> {
  String _protocol = 'openai';
  @override
  void initState() {
    super.initState();
    _protocol = widget.vendor.protocol;
  }

  @override
  Widget build(BuildContext context) {
    final nc = AgentColors.of(context);
    final isBuiltIn = widget.vendor.isBuiltIn;
    return Padding(
      padding: EdgeInsets.only(
        left: 20,
        right: 20,
        top: 20,
        bottom: MediaQuery.of(context).viewInsets.bottom + 20,
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              isBuiltIn ? AppLocalizations.of(context).vendorConfigureAgnes : AppLocalizations.of(context).vendorEditTitle,
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w600,
                color: nc.textPrimary,
              ),
            ),
            const SizedBox(height: 16),
            if (isBuiltIn)
              Text(
                AppLocalizations.of(context).vendorAgnesDesc,
                style: TextStyle(fontSize: 13, color: nc.textSecondary),
              ),
            const SizedBox(height: 12),
            if (!isBuiltIn) ...[
              TextField(
                controller: widget.nameCtrl,
                decoration: InputDecoration(
                  labelText: AppLocalizations.of(context).vendorName,
                  labelStyle: TextStyle(color: nc.textSecondary),
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: widget.urlCtrl,
                decoration: InputDecoration(
                  labelText: AppLocalizations.of(context).vendorBaseUrlOptional,
                  labelStyle: TextStyle(color: nc.textSecondary),
                ),
              ),
              const SizedBox(height: 12),
              _ProtocolSelector(
                value: _protocol,
                onChanged: (p) => setState(() => _protocol = p),
              ),
              const SizedBox(height: 12),
            ],
            TextField(
              controller: widget.keyCtrl,
              obscureText: true,
              decoration: InputDecoration(
                labelText: isBuiltIn ? 'Agnes API Key' : 'API Key',
                labelStyle: TextStyle(color: nc.textSecondary),
              ),
            ),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: () {
                final k = cleanApiKey(widget.keyCtrl.text);
                if (k.isEmpty) return;
                final n = isBuiltIn
                    ? widget.vendor.name
                    : widget.nameCtrl.text.trim();
                final u = isBuiltIn
                    ? widget.vendor.baseUrl
                    : (widget.urlCtrl.text.trim().isNotEmpty
                          ? widget.urlCtrl.text.trim()
                          : widget.vendor.baseUrl);
                widget.settings.updateVendor(
                  widget.vendor.copyWith(
                    name: n,
                    apiKey: k,
                    baseUrl: u,
                    protocol: _protocol,
                  ),
                );
                widget.onChanged();
                Navigator.of(context).pop();
              },
              child: Text(AppLocalizations.of(context).commonSave),
            ),
          ],
        ),
      ),
    );
  }
}

class _VendorTile extends StatelessWidget {
  final VendorConfig vendor;
  final bool isSelected;
  final VoidCallback onSelect, onEdit, onDelete;
  const _VendorTile({
    required this.vendor,
    required this.isSelected,
    required this.onSelect,
    required this.onEdit,
    required this.onDelete,
  });
  @override
  Widget build(BuildContext context) {
    final nc = AgentColors.of(context);
    return ListTile(
      leading: Icon(
        isSelected ? Icons.check_circle_outline : Icons.circle_outlined,
        color: isSelected ? nc.success : nc.textSecondary,
        size: 22,
      ),
      title: Row(
        children: [
          Flexible(
            child: Text(
              vendor.name,
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w500,
                color: nc.textPrimary,
              ),
            ),
          ),
          if (vendor.isBuiltIn) ...[
            const SizedBox(width: 6),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
              decoration: BoxDecoration(
                color: nc.success.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(RadiusToken.sm),
              ),
              child: Text(
                AppLocalizations.of(context).vendorBuiltIn,
                style: TextStyle(
                  fontSize: 10,
                  color: nc.success,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ],
      ),
      subtitle: Text(
        vendor.isBuiltIn
            ? (vendor.model.isNotEmpty ? vendor.model : AppLocalizations.of(context).vendorModelNotSet)
            : '${vendor.model.isNotEmpty ? vendor.model : AppLocalizations.of(context).vendorModelNotSet} · ${vendor.protocol == 'anthropic' ? AppLocalizations.of(context).vendorFormatAnthropic : AppLocalizations.of(context).vendorFormatOpenAI}',
        style: TextStyle(fontSize: 12, color: nc.textSecondary),
      ),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          IconButton(
            icon: Icon(Icons.edit, size: 18, color: nc.textSecondary),
            onPressed: () {
              HapticFeedback.lightImpact();
              onEdit();
            },
          ),
          if (!vendor.isBuiltIn)
            IconButton(
              icon: Icon(Icons.delete, size: 18, color: nc.error),
              onPressed: () {
                HapticFeedback.lightImpact();
                onDelete();
              },
            ),
        ],
      ),
      onTap: () {
        HapticFeedback.lightImpact();
        onSelect();
      },
    );
  }
}

class _AddVendorTile extends StatelessWidget {
  final VoidCallback onTap;
  const _AddVendorTile({required this.onTap});
  @override
  Widget build(BuildContext context) {
    final nc = AgentColors.of(context);
    return ListTile(
      leading: Icon(
        Icons.add_circle_outline,
        color: nc.textSecondary,
        size: 22,
      ),
      title: Text(
        AppLocalizations.of(context).vendorAddButton,
        style: TextStyle(fontSize: 15, color: nc.textSecondary),
      ),
      onTap: onTap,
    );
  }
}

/// OpenAI / Anthropic 接口协议分段选择器 —— 复用共享 [SegmentedControl]
class _ProtocolSelector extends StatelessWidget {
  final String value;
  final ValueChanged<String> onChanged;
  const _ProtocolSelector({required this.value, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    return SegmentedControl<String>(
      title: AppLocalizations.of(context).vendorProtocol,
      value: value,
      onChanged: onChanged,
      options: [
        (value: 'openai', label: AppLocalizations.of(context).vendorFormatOpenAI),
        (value: 'anthropic', label: AppLocalizations.of(context).vendorFormatAnthropic),
      ],
    );
  }
}
