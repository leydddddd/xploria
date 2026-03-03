import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:xplorias/function/download_helper.dart';

void main() {
  testWidgets('DownloadHelper shows snackbar for empty code', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Builder(
            builder: (context) {
              return Center(
                child: ElevatedButton(
                  onPressed: () async {
                    await DownloadHelper.downloadPythonCode(context, '');
                  },
                  child: const Text('Run'),
                ),
              );
            },
          ),
        ),
      ),
    );

    // Tap the button to trigger download with empty code
    await tester.tap(find.byType(ElevatedButton));
    await tester.pump();

    // Expect snackbar with message
    expect(find.text('No code to save'), findsOneWidget);
  });
}
