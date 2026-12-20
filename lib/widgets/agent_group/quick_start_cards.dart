import 'package:flutter/material.dart';

import '../../core/agent_colors.dart';
import '../../core/design_tokens.dart';
import '../../l10n/app_localizations.dart';

/// Quick-start cards for the studio group chat. Tapping a card only hands the
/// sample text to [onPick]; the caller must NOT send it automatically.
class QuickStartCards extends StatelessWidget {
  const QuickStartCards({super.key, required this.onPick});

  final ValueChanged<String> onPick;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final nc = AgentColors.of(context);
    final items = [
      (Icons.map_outlined, l.quickStartTripTitle, l.quickStartTripDesc,
          l.quickStartTripPrompt, const Key('quickStartTrip')),
      (Icons.auto_awesome_outlined, l.quickStartFortuneTitle,
          l.quickStartFortuneDesc, l.quickStartFortunePrompt,
          const Key('quickStartFortune')),
      (Icons.school_outlined, l.quickStartTcasTitle, l.quickStartTcasDesc,
          l.quickStartTcasPrompt, const Key('quickStartTcas')),
      (Icons.movie_creation_outlined, l.quickStartClipTitle,
          l.quickStartClipDesc, l.quickStartClipPrompt,
          const Key('quickStartClip')),
    ];
    return SingleChildScrollView(
      padding: const EdgeInsets.all(SpaceToken.lg),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            l.quickStartTitle,
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w700,
              color: nc.textPrimary,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            l.quickStartSubtitle,
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 13, color: nc.textSecondary),
          ),
          const SizedBox(height: SpaceToken.lg),
          for (final it in items)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Material(
                color: nc.surface,
                borderRadius: BorderRadius.circular(14),
                child: InkWell(
                  key: it.$5,
                  borderRadius: BorderRadius.circular(14),
                  onTap: () => onPick(it.$4),
                  child: Padding(
                    padding: const EdgeInsets.all(14),
                    child: Row(
                      children: [
                        Icon(it.$1, color: nc.primary, size: 28),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                it.$2,
                                style: TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w600,
                                  color: nc.textPrimary,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                it.$3,
                                style: TextStyle(
                                  fontSize: 12.5,
                                  color: nc.textSecondary,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
