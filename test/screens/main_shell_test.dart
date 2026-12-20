import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:personal_agent_app/core/agent_colors.dart';
import 'package:personal_agent_app/core/service_locator.dart';
import 'package:personal_agent_app/office/office_screen.dart';
import 'package:personal_agent_app/office/task_monitor/task_monitor_screen.dart';
import 'package:personal_agent_app/screens/chat_screen.dart';
import 'package:personal_agent_app/widgets/ai_settings_sheet.dart';
import 'package:personal_agent_app/l10n/app_localizations.dart';
import 'package:personal_agent_app/screens/main_shell.dart';

final _th = lookupAppLocalizations(const Locale('th'));
final _en = lookupAppLocalizations(const Locale('en'));

Widget _wrap({
  Locale locale = const Locale('th'),
  MainTab initialTab = kDefaultMainTab,
  List<String>? built,
}) =>
    MaterialApp(
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      locale: locale,
      theme: ThemeData(extensions: [AgentColors.light()]),
      home: MainShell(
        initialTab: initialTab,
        officeBuilder: (_) {
          built?.add('office');
          return const Text('OFFICE_BODY');
        },
        teamTasksBuilder: (_) {
          built?.add('tasks');
          return const Text('TASKS_BODY');
        },
        chatBuilder: (_) {
          built?.add('chat');
          return const Text('CHAT_BODY');
        },
      ),
    );

void main() {
  testWidgets('แสดง 3 แท็บด้านล่างเป็นภาษาไทย และเริ่มที่แท็บออฟฟิศ', (tester) async {
    await tester.pumpWidget(_wrap());
    expect(find.text(_th.tabOffice), findsOneWidget);
    expect(find.text(_th.tabTeamTasks), findsOneWidget);
    expect(find.text(_th.tabChat), findsOneWidget);
    expect(kDefaultMainTab, MainTab.office);
    expect(find.text('OFFICE_BODY'), findsOneWidget);
    expect(find.text('CHAT_BODY'), findsNothing);
  });

  testWidgets('ป้ายแท็บเปลี่ยนตามภาษา (English)', (tester) async {
    await tester.pumpWidget(_wrap(locale: const Locale('en')));
    expect(find.text(_en.tabOffice), findsOneWidget);
    expect(find.text(_en.tabTeamTasks), findsOneWidget);
    expect(find.text(_en.tabChat), findsOneWidget);
    expect(_th.tabOffice == _en.tabOffice, isFalse);
  });

  testWidgets('สลับแท็บได้ สร้างเนื้อหาแบบ lazy และเริ่มที่ออฟฟิศ', (tester) async {
    final built = <String>[];
    await tester.pumpWidget(_wrap(built: built));
    expect(built, ['office']);
    expect(find.text('OFFICE_BODY'), findsOneWidget);
    expect(find.text('CHAT_BODY'), findsNothing); // IndexedStack ซ่อนแท็บอื่น (offstage)

    await tester.tap(find.byKey(const ValueKey('tab_teamTasks')));
    await tester.pump();
    expect(find.text('TASKS_BODY'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('tab_chat')));
    await tester.pump();
    expect(find.text('CHAT_BODY'), findsOneWidget);
    // ทุกแท็บถูกสร้างครั้งเดียวต่อการเข้าชมครั้งแรก (ตัว builder ถูกเรียกซ้ำตอน rebuild ได้
    // แต่ไม่เกิน 1 รายการต่อแท็บที่ยังไม่เคยเปิด)
    expect(built.toSet(), {'chat', 'office', 'tasks'});
  });

  testWidgets('เริ่มที่แท็บแชทได้ด้วย initialTab', (tester) async {
    await tester.pumpWidget(_wrap(initialTab: MainTab.chat));
    expect(find.text('CHAT_BODY'), findsOneWidget);
    expect(find.text('OFFICE_BODY'), findsNothing);
  });

  testWidgets('ใช้หน้าจอจริง: แท็บแชทเป็น ChatScreen เดิม และสลับไป Task Monitor ได้',
      (tester) async {
    await configureDependencies();
    addTearDown(() async => await resetDependencies());
    getIt<AISettings>().selectedVendorId = 'Agnes-2.0-Flash';

    await tester.pumpWidget(MaterialApp(
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      locale: const Locale('th'),
      theme: ThemeData(extensions: [AgentColors.light()]),
      home: const MainShell(),
    ));
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.byType(OfficeScreen), findsOneWidget);
    expect(find.byType(ChatScreen), findsNothing);

    await tester.tap(find.byKey(const ValueKey('tab_chat')));
    await tester.pump(const Duration(milliseconds: 600));
    expect(find.byType(ChatScreen), findsOneWidget);
    expect(find.byType(TaskMonitorScreen), findsNothing);

    await tester.tap(find.byKey(const ValueKey('tab_teamTasks')));
    await tester.pump(const Duration(milliseconds: 600));
    expect(find.byType(TaskMonitorScreen), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('tab_office')));
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.byType(OfficeScreen), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('tab_chat')));
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.byType(TextField), findsWidgets);
  });
}
