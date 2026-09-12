// Widget tests for the Legal Metrology Compliance Scanner.
//
// These tests verify that the app boots correctly and that the role
// selection screen is the first thing users see.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:legal_metrology_compliance_scanner/main.dart';

void main() {
  testWidgets('App boots to Role Selection screen', (WidgetTester tester) async {
    // Build the app and trigger a frame.
    await tester.pumpWidget(const LmcsApp());
    await tester.pumpAndSettle();

    // Role Selection screen must show the two role buttons.
    expect(find.text('Continue as'), findsOneWidget);
    expect(find.text('Consumer'), findsOneWidget);
    expect(find.text('Inspector'), findsOneWidget);
  });

  testWidgets('Tapping Consumer opens Consumer home screen',
      (WidgetTester tester) async {
    await tester.pumpWidget(const LmcsApp());
    await tester.pumpAndSettle();

    // Tap the Consumer button.
    await tester.tap(find.text('Consumer'));
    await tester.pumpAndSettle();

    // The Consumer home screen must now be visible.
    expect(find.text('Check a packaged product'), findsOneWidget);
    expect(find.text('Scan Product'), findsOneWidget);
  });

  testWidgets('Tapping Inspector opens Inspector home screen',
      (WidgetTester tester) async {
    await tester.pumpWidget(const LmcsApp());
    await tester.pumpAndSettle();

    // Tap the Inspector button.
    await tester.tap(find.text('Inspector'));
    await tester.pumpAndSettle();

    // The Inspector home screen must now be visible.
    expect(find.text('Field Inspection Dashboard'), findsOneWidget);
    expect(find.text('New Inspection'), findsOneWidget);
  });
}