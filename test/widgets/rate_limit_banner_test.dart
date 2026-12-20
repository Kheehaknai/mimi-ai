import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:personal_agent_app/core/agent_colors.dart';
import 'package:personal_agent_app/l10n/app_localizations.dart';
import 'package:personal_agent_app/widgets/rate_limit_banner.dart';

final _l = lookupAppLocalizations(const Locale('th'));

class _Wait {
  final int attempt;
  final int maxAttempts;
  final Duration delay;
  const _Wait(this.attempt, this.maxAttempts, this.delay);
}

Widget _wrap(ValueNotifier<_Wait?> n) => MaterialApp(
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      locale: const Locale('th'),
      theme: ThemeData(extensions: [AgentColors.light()]),
      home: Scaffold(
        body: RateLimitBannerHost<_Wait>(
          listenable: n,
          read: (w) => (
            attempt: w.attempt,
            maxAttempts: w.maxAttempts,
            delay: w.delay,
          ),
        ),
      ),
    );

void main() {
  testWidgets('แถบซ่อนเมื่อ null และแสดงเมื่อมีค่า แล้วหายเมื่อกลับเป็น null', (tester) async {
    final n = ValueNotifier<_Wait?>(null);
    await tester.pumpWidget(_wrap(n));
    expect(find.byType(RateLimitBanner), findsNothing);

    n.value = const _Wait(1, 3, Duration(seconds: 10));
    await tester.pump();
    expect(find.byType(RateLimitBanner), findsOneWidget);
    expect(find.text(_l.rateLimitWaiting(10, 1, 3)), findsOneWidget);

    n.value = null;
    await tester.pump();
    expect(find.byType(RateLimitBanner), findsNothing);
  });

  testWidgets('คิวเว้นจังหวะ (max 0) ใช้ข้อความของตัวเอง ไม่บอกว่าลองใหม่', (tester) async {
    final n = ValueNotifier<_Wait?>(const _Wait(0, 0, Duration(seconds: 7)));
    await tester.pumpWidget(_wrap(n));
    expect(find.text(_l.rateLimitQueued(7)), findsOneWidget);
  });

  testWidgets('นับถอยหลังทีละวินาทีและหยุดที่ 0', (tester) async {
    final n = ValueNotifier<_Wait?>(const _Wait(2, 5, Duration(seconds: 3)));
    await tester.pumpWidget(_wrap(n));
    expect(find.text(_l.rateLimitWaiting(3, 2, 5)), findsOneWidget);

    await tester.pump(const Duration(seconds: 1));
    expect(find.text(_l.rateLimitWaiting(2, 2, 5)), findsOneWidget);

    await tester.pump(const Duration(seconds: 3));
    expect(find.text(_l.rateLimitWaiting(0, 2, 5)), findsOneWidget);
  });
}
