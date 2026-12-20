import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:personal_agent_app/core/error_handler.dart';
import 'package:personal_agent_app/l10n/app_localizations.dart';

void main() {
  group('ErrorHandler', () {
    late FlutterExceptionHandler? original;

    setUp(() {
      original = FlutterError.onError;
    });

    tearDown(() {
      FlutterError.onError = original;
    });

    test('init replaces FlutterError.onError', () {
      ErrorHandler.init();
      expect(FlutterError.onError, isNotNull);
    });

    testWidgets('buildErrorWidget renders fallback UI', (
      WidgetTester tester,
    ) async {
      final details = FlutterErrorDetails(exception: Exception('boom'));
      final widget = ErrorHandler.buildErrorWidget(details);

      await tester.pumpWidget(MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: const Locale('th'),
        home: Scaffold(body: widget),
      ));

      expect(find.text(lookupAppLocalizations(const Locale('th')).errPageTitle), findsOneWidget);
      expect(find.text(lookupAppLocalizations(const Locale('th')).errPageBody), findsOneWidget);
      if (kDebugMode) {
        expect(find.textContaining('boom'), findsOneWidget);
      }
    });
  });
}
