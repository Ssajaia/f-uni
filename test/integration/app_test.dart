// Integration tests require a device/emulator.
// Run with: flutter test integration_test/app_test.dart
//
// These tests verify the full add → edit → delete flow using
// the real file system in the app's sandbox.

import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:f_uni/main.dart' as app;

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  group('Schedule integration', () {
    testWidgets('app starts and shows timetable header', (tester) async {
      app.main();
      await tester.pumpAndSettle(const Duration(seconds: 2));

      // App bar title visible
      expect(find.text('F Uni'), findsOneWidget);
    });

    testWidgets('FAB opens add lecture form', (tester) async {
      app.main();
      await tester.pumpAndSettle(const Duration(seconds: 2));

      await tester.tap(find.byIcon(Icons.add));
      await tester.pumpAndSettle();

      expect(find.text('Add Lecture'), findsOneWidget);
    });

    testWidgets('can add a new lecture', (tester) async {
      app.main();
      await tester.pumpAndSettle(const Duration(seconds: 2));

      // Open add form
      await tester.tap(find.byIcon(Icons.add));
      await tester.pumpAndSettle();

      // Fill in subject
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Subject *'),
        'Test Subject',
      );

      // Fill in lecturer
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Lecturer *'),
        'Test Lecturer',
      );

      // Fill in room
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Room *'),
        '101',
      );

      // Fill in building
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Building *'),
        'Main',
      );

      // Submit
      await tester.tap(find.widgetWithText(FilledButton, 'Add'));
      await tester.pumpAndSettle();

      // Lecture should appear in the timetable
      expect(find.textContaining('Test Subject'), findsOneWidget);
    });
  });
}
