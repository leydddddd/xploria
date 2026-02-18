// This is a basic Flutter widget test.
//
// To perform an interaction with a widget in your test, use the WidgetTester
// utility in the flutter_test package. For example, you can send tap and scroll
// gestures. You can also use WidgetTester to find child widgets in the widget
// tree, read text, and verify that the values of widget properties are correct.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:xplorias/main.dart';

void main() {
  testWidgets('App starts correctly', (WidgetTester tester) async {
    // Build our app and trigger a frame.
    await tester.pumpWidget(const XploriaApp());

    // Verify that the home screen is displayed
    expect(find.text('Xploria - Visual Programming'), findsOneWidget);
    expect(find.text('Visual Programming Editor'), findsOneWidget);
    expect(find.text('Open Editor'), findsOneWidget);
  });
}
