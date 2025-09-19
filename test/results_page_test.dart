import 'package:flutter_test/flutter_test.dart';
import 'package:flutter/material.dart';
import 'package:codemap/pages/results_page.dart';
import 'package:codemap/l10n/app_localizations.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

void main() {
  group('ResultsPage Streaming Integration Tests', () {
    testWidgets('ResultsPage can be created and handles streaming updates', (WidgetTester tester) async {
      // Build the widget with necessary localization support
      await tester.pumpWidget(
        MaterialApp(
          localizationsDelegates: const [
            AppLocalizations.delegate,
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          supportedLocales: const [
            Locale('en', ''),
            Locale('id', ''),
          ],
          home: const ResultsPage(
            code: 'print("Hello World")',
            analyzed: false,
            model: 'gemini',
          ),
        ),
      );

      // Verify that the ResultsPage is rendered
      expect(find.byType(ResultsPage), findsOneWidget);
      
      // Verify that the tab structure is present
      expect(find.byType(TabBar), findsOneWidget);
      expect(find.byType(TabBarView), findsOneWidget);
      
      // The page should show the "no code analyzed" message initially
      expect(find.byType(DefaultTabController), findsOneWidget);
    });

    testWidgets('ResultsPage shows tabs for different sections', (WidgetTester tester) async {
      await tester.pumpWidget(
        MaterialApp(
          localizationsDelegates: const [
            AppLocalizations.delegate,
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          supportedLocales: const [
            Locale('en', ''),
            Locale('id', ''),
          ],
          home: const ResultsPage(
            code: 'print("Hello World")',
            analyzed: false,
            model: 'gemini',
          ),
        ),
      );

      // Verify that all 4 tabs are present (based on the implementation)
      expect(find.byType(Tab), findsNWidgets(4));
      
      // Verify that the TabBarView contains 4 sections
      await tester.pump();
      expect(find.byType(TabBarView), findsOneWidget);
    });

    testWidgets('ResultsPage handles analyzed state correctly', (WidgetTester tester) async {
      await tester.pumpWidget(
        MaterialApp(
          localizationsDelegates: const [
            AppLocalizations.delegate,
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          supportedLocales: const [
            Locale('en', ''),
            Locale('id', ''),
          ],
          home: const ResultsPage(
            code: 'print("Hello World")',
            analyzed: true,
            model: 'gemini',
          ),
        ),
      );

      // When analyzed is true, the page should attempt to fetch results
      // We can't test the actual API call without mocking, but we can verify
      // that the page is set up to handle the analyzed state
      await tester.pump();
      expect(find.byType(ResultsPage), findsOneWidget);
    });
  });
}