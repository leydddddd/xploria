import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:xplorias/screen/coding_screen.dart';

void main() {
  testWidgets('CodingScreen shows title and action buttons', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(home: CodingScreen(enableWebView: false)),
    );

    // Title
    expect(find.text('Programming'), findsOneWidget);

    // Action buttons: Save, Run, Upload (by tooltip)
    expect(find.byTooltip('Save'), findsOneWidget);
    expect(find.byTooltip('Run'), findsOneWidget);
    expect(find.byTooltip('Upload'), findsOneWidget);
  });
}
