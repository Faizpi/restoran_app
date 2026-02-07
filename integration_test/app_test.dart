import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:restaurant_app/main.dart' as app;

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  group('App Integration Tests', () {
    testWidgets('app should launch and display main page', (tester) async {
      app.main();
      await tester.pumpAndSettle(const Duration(seconds: 3));

      // Verify bottom navigation bar is visible
      expect(find.byType(BottomNavigationBar), findsOneWidget);

      // Verify home tab is selected by default
      expect(find.text('Home'), findsOneWidget);
      expect(find.text('Favorites'), findsOneWidget);
      expect(find.text('Settings'), findsOneWidget);
    });

    testWidgets('should navigate between tabs', (tester) async {
      app.main();
      await tester.pumpAndSettle(const Duration(seconds: 3));

      // Navigate to Favorites tab
      await tester.tap(find.text('Favorites'));
      await tester.pumpAndSettle();

      // Verify Favorites page is displayed
      expect(find.text('Favorites'), findsWidgets);

      // Navigate to Settings tab
      await tester.tap(find.text('Settings'));
      await tester.pumpAndSettle();

      // Verify Settings page is displayed
      expect(find.text('Settings'), findsWidgets);
      expect(find.text('Appearance'), findsOneWidget);
      expect(find.text('Dark Mode'), findsOneWidget);

      // Navigate back to Home tab
      await tester.tap(find.text('Home'));
      await tester.pumpAndSettle();

      // Verify Home page is displayed
      expect(find.text('Restaurant'), findsOneWidget);
    });

    testWidgets('should toggle dark mode in settings', (tester) async {
      app.main();
      await tester.pumpAndSettle(const Duration(seconds: 3));

      // Navigate to Settings tab
      await tester.tap(find.text('Settings'));
      await tester.pumpAndSettle();

      // Find the dark mode switch
      final darkModeSwitch = find.byType(Switch).first;
      expect(darkModeSwitch, findsOneWidget);

      // Toggle dark mode on
      await tester.tap(darkModeSwitch);
      await tester.pumpAndSettle();

      // Verify switch state changed
      final switchWidget = tester.widget<Switch>(darkModeSwitch);
      expect(switchWidget.value, isTrue);

      // Toggle dark mode off
      await tester.tap(darkModeSwitch);
      await tester.pumpAndSettle();

      // Verify switch state changed back
      final switchWidgetAfter = tester.widget<Switch>(darkModeSwitch);
      expect(switchWidgetAfter.value, isFalse);
    });

    testWidgets('favorites page should show empty state initially', (
      tester,
    ) async {
      app.main();
      await tester.pumpAndSettle(const Duration(seconds: 3));

      // Navigate to Favorites tab
      await tester.tap(find.text('Favorites'));
      await tester.pumpAndSettle();

      // Verify empty state is shown
      expect(find.text('No Favorites Yet'), findsOneWidget);
      expect(
        find.text(
          'Start adding restaurants to your favorites by tapping the heart icon',
        ),
        findsOneWidget,
      );
    });
  });
}
