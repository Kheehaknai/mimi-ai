import 'package:flutter/material.dart';
import '../l10n/locale_controller.dart';
import 'package:flutter/services.dart';
import '../core/agent_colors.dart';
import 'package:personal_agent_app/core/design_tokens.dart';
import 'common_widgets.dart';
import '../models/reminder.dart';
import '../core/service_locator.dart';
import '../services/reminder_storage.dart';
import '../tools/reminder_tool.dart';
import 'state_placeholder.dart';

class RemindersView extends StatefulWidget {
  const RemindersView({super.key});
  @override
  State<RemindersView> createState() => _RemindersViewState();
}

class _RemindersViewState extends State<RemindersView> {
  final _storage = getIt<ReminderStorage>();
  List<Reminder> _reminders = [];
  bool _loaded = false;

  @override
  void initState() {
    super.initState();
    _storage.addListener(_onStorageChanged);
    _load();
  }

  @override
  void dispose() {
    _storage.removeListener(_onStorageChanged);
    super.dispose();
  }

  void _onStorageChanged() {
    if (!mounted) return;
    _load();
  }

  Future<void> _load() async {
    _reminders = await _storage.loadAll();
    if (!mounted) return;
    setState(() => _loaded = true);
  }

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
        title: currentL10n().remindersTitle,
      ),
      body: !_loaded
          ? StatePlaceholder.loading()
          : _reminders.isEmpty
          ? StatePlaceholder.empty(
              icon: Icons.alarm,
              title: currentL10n().remindersEmptyTitle,
              subtitle: currentL10n().remindersEmptySubtitle,
            )
          : ListView.builder(
              physics: const BouncingScrollPhysics(),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              itemCount: _reminders.length,
              itemBuilder: (_, i) => _reminderCard(_reminders[i], nc),
            ),
    );
  }

  Widget _reminderCard(Reminder r, AgentColors nc) {
    final now = DateTime.now();
    final isPast = r.scheduledTime.isBefore(now);
    final statusColor = r.isCompleted
        ? nc.textSecondary.withValues(alpha: 0.4)
        : isPast
        ? nc.textSecondary.withValues(alpha: 0.4)
        : nc.success;
    final statusText = r.isCompleted
        ? currentL10n().reminderDone
        : isPast
        ? currentL10n().reminderExpired
        : currentL10n().reminderWaiting;

    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: ElevatedCard(
        nc: nc,
        padding: const EdgeInsets.all(16),
        child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  r.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: nc.textPrimary,
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(
                  color: statusColor.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(RadiusToken.sm),
                ),
                child: Text(
                  statusText,
                  style: TextStyle(
                    fontSize: 11,
                    color: statusColor,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ],
          ),
          if (r.message.isNotEmpty) ...[
            const SizedBox(height: 6),
            Text(
              r.message,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 13,
                color: nc.textSecondary,
                height: 1.5,
              ),
            ),
          ],
          const SizedBox(height: 8),
          Row(
            children: [
              Icon(
                Icons.access_time,
                size: 14,
                color: nc.textSecondary.withValues(alpha: 0.5),
              ),
              const SizedBox(width: 4),
              Text(
                _formatTime(r.scheduledTime),
                style: TextStyle(
                  fontSize: 11,
                  color: nc.textSecondary.withValues(alpha: 0.5),
                ),
              ),
              const Spacer(),
              if (!r.isCompleted && !isPast)
                GestureDetector(
                  onTap: () {
                    HapticFeedback.lightImpact();
                    _cancelReminder(r);
                  },
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: nc.error.withValues(alpha: 0.08),
                      borderRadius: BorderRadius.circular(RadiusToken.sm),
                    ),
                    child: Text(
                      currentL10n().reminderCancel,
                      style: TextStyle(
                        fontSize: 12,
                        color: nc.error,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ],
      ),
      ),
    );
  }

  void _cancelReminder(Reminder r) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(currentL10n().reminderCancelTitle),
        content: Text(currentL10n().reminderCancelConfirm(r.title)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(currentL10n().commonBack),
          ),
          TextButton(
            onPressed: () async {
              Navigator.pop(ctx);
              await ReminderTool.cancelReminder(r.id);
              _load();
            },
            child: Text(currentL10n().reminderCancelTitle, style: TextStyle(color: AgentColors.of(ctx).error)),
          ),
        ],
      ),
    );
  }

  String _formatTime(DateTime dt) {
    final now = DateTime.now();
    final diff = dt.difference(now);
    if (diff.isNegative) return currentL10n().reminderExpired;
    if (diff.inMinutes < 60) return currentL10n().reminderInMinutes(diff.inMinutes);
    if (diff.inHours < 24) return currentL10n().reminderInHours(diff.inHours);
    return '${dt.month}/${dt.day} ${dt.hour}:${dt.minute.toString().padLeft(2, '0')}';
  }
}
