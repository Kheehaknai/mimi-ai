import 'package:flutter/material.dart';
import '../l10n/locale_controller.dart';
import '../core/agent_colors.dart';
import 'package:personal_agent_app/core/design_tokens.dart';
import 'common_widgets.dart';

class AcknowledgementView extends StatelessWidget {
  const AcknowledgementView({super.key});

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
        title: currentL10n().ackTitle,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ── Sapiens AI / Agnes AI ──
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: nc.surface,
                borderRadius: BorderRadius.circular(RadiusToken.md),
              ),
              child: Column(
                children: [
                  Text(
                    'Agnes AI',
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.w700,
                      color: nc.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'by Sapiens AI',
                    style: TextStyle(fontSize: 15, color: nc.textSecondary),
                  ),
                  const SizedBox(height: 20),
                  Text(
                    currentL10n().ackSapiens,
                    style: TextStyle(
                      fontSize: 15,
                      color: nc.textPrimary,
                      height: 1.7,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: nc.primarySurface,
                      borderRadius: BorderRadius.circular(RadiusToken.md),
                    ),
                    child: Column(
                      children: [
                        Text(
                          currentL10n().ackSlogan,
                          style: TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.w600,
                            color: nc.textPrimary,
                            fontStyle: FontStyle.italic,
                          ),
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 12),
                        Text(
                          currentL10n().ackMission,
                          style: TextStyle(
                            fontSize: 15,
                            color: nc.textSecondary,
                            height: 1.7,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          currentL10n().ackBelief,
                          style: TextStyle(
                            fontSize: 15,
                            color: nc.textSecondary,
                            height: 1.7,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          currentL10n().ackAgnesSlogan,
                          style: TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.w600,
                            color: nc.textPrimary,
                            fontStyle: FontStyle.italic,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
            // ── Thanks note ──
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: nc.surface,
                borderRadius: BorderRadius.circular(RadiusToken.md),
              ),
              child: Column(
                children: [
                  Icon(
                    Icons.favorite,
                    size: 28,
                    color: nc.error.withValues(alpha: 0.7),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    currentL10n().ackMediaCredit,
                    style: TextStyle(
                      fontSize: 15,
                      color: nc.textPrimary,
                      height: 1.7,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    currentL10n().ackThanks,
                    style: TextStyle(fontSize: 15, color: nc.textSecondary),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
