import 'dart:async';

import 'package:flutter/foundation.dart' show ValueListenable;
import 'package:flutter/material.dart';

import '../core/agent_colors.dart';
import '../core/design_tokens.dart';
import '../l10n/app_localizations.dart';

/// ข้อมูลที่แถบต้องใช้ (แยกจากชนิดของเลน A เพื่อไม่ผูก import)
typedef RateLimitInfo = ({int attempt, int maxAttempts, Duration delay});

/// ฟังค่าจาก notifier (เช่น `AiHttpClient.rateLimitWait`) แล้วแสดงแถบเมื่อไม่เป็น null
/// ใช้เหนือช่องพิมพ์ทั้งใน Chat และ Group chat
class RateLimitBannerHost<T> extends StatelessWidget {
  final ValueListenable<T?> listenable;
  final RateLimitInfo Function(T value) read;

  const RateLimitBannerHost({
    super.key,
    required this.listenable,
    required this.read,
  });

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<T?>(
      valueListenable: listenable,
      builder: (context, value, _) {
        if (value == null) return const SizedBox.shrink();
        final info = read(value);
        return RateLimitBanner(
          // key เปลี่ยนเมื่อเริ่มรอบใหม่ เพื่อเริ่มนับถอยหลังใหม่
          key: ValueKey('${info.attempt}/${info.maxAttempts}/${info.delay.inMilliseconds}'),
          attempt: info.attempt,
          maxAttempts: info.maxAttempts,
          delay: info.delay,
        );
      },
    );
  }
}

/// แถบ "กำลังรอโควตา ลองใหม่ใน N วินาที" — นับถอยหลังฝั่ง UI จาก [delay]
class RateLimitBanner extends StatefulWidget {
  final int attempt;
  final int maxAttempts;
  final Duration delay;

  const RateLimitBanner({
    super.key,
    required this.attempt,
    required this.maxAttempts,
    required this.delay,
  });

  @override
  State<RateLimitBanner> createState() => _RateLimitBannerState();
}

class _RateLimitBannerState extends State<RateLimitBanner> {
  Timer? _timer;
  late int _remainingSeconds = (widget.delay.inMilliseconds / 1000).ceil();

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted) return;
      setState(() {
        if (_remainingSeconds > 0) _remainingSeconds--;
      });
      if (_remainingSeconds == 0) _timer?.cancel();
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final nc = AgentColors.of(context);
    final l = AppLocalizations.of(context);
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.fromLTRB(
        SpaceToken.md, 0, SpaceToken.md, SpaceToken.xs,
      ),
      padding: const EdgeInsets.symmetric(
        horizontal: SpaceToken.md, vertical: SpaceToken.sm,
      ),
      decoration: BoxDecoration(
        color: nc.primarySurface,
        borderRadius: BorderRadius.circular(RadiusToken.sm),
      ),
      child: Row(
        children: [
          SizedBox(
            width: 14,
            height: 14,
            child: CircularProgressIndicator(strokeWidth: 2, color: nc.primary),
          ),
          const SizedBox(width: SpaceToken.sm),
          Expanded(
            child: Text(
              // maxAttempts 0 = คิวเว้นจังหวะของแอปเอง ไม่ใช่การลองใหม่หลัง 429
              widget.maxAttempts == 0
                  ? l.rateLimitQueued(_remainingSeconds)
                  : l.rateLimitWaiting(
                      _remainingSeconds,
                      widget.attempt,
                      widget.maxAttempts,
                    ),
              style: TextStyle(fontSize: 13, color: nc.textSecondary),
            ),
          ),
        ],
      ),
    );
  }
}
