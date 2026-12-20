import 'package:flutter_test/flutter_test.dart';
import 'package:personal_agent_app/app.dart';
import 'package:flutter/material.dart';
import 'package:personal_agent_app/core/service_locator.dart';
import 'package:personal_agent_app/office/office_screen.dart';
import 'package:personal_agent_app/screens/chat_screen.dart';
import 'package:personal_agent_app/widgets/ai_settings_sheet.dart';

void main() {
  tearDown(() async => await resetDependencies());

  testWidgets('App loads successfully', (WidgetTester tester) async {
    await configureDependencies();
    // 预选一个厂商，避免 App 初始化时触发保存文件（测试环境无 path_provider）
    getIt<AISettings>().selectedVendorId = 'Agnes-2.0-Flash';

    await tester.pumpWidget(const App());
    await tester.pump(const Duration(milliseconds: 500));

    // Default home tab is the Office (kDefaultMainTab).
    expect(find.byType(OfficeScreen), findsOneWidget);
    expect(find.byType(ChatScreen), findsNothing);

    // The chat tab is still reachable.
    await tester.tap(find.byKey(const ValueKey('tab_chat')));
    await tester.pump(const Duration(milliseconds: 600));
    expect(find.byType(ChatScreen), findsOneWidget);
    expect(find.byType(TextField), findsWidgets);
  });
}
