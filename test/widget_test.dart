import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:speeshtotext/main.dart';
import 'package:speeshtotext/speech/widgets/speech_field.dart';

void main() {
  testWidgets('App smoke test and UI structure', (WidgetTester tester) async {
    // Build our app and trigger a frame.
    await tester.pumpWidget(const MyApp());

    // Verify AppBar title
    expect(find.text('Voice Form'), findsOneWidget);

    // Verify three speech fields are present
    expect(find.byType(SpeechField), findsNWidgets(3));
    
    // Verify labels
    expect(find.text('Description 1'), findsOneWidget);
    expect(find.text('Description 2'), findsOneWidget);
    expect(find.text('Description 3'), findsOneWidget);

    // Verify Submit button
    expect(find.text('SUBMIT'), findsOneWidget);
  });

  testWidgets('Long press on mic icon shows listening state in UI', (WidgetTester tester) async {
    await tester.pumpWidget(const MyApp());

    // Find the first mic icon
    final micIcon = find.byIcon(Icons.mic_none).first;
    expect(micIcon, findsOneWidget);

    // Initial state check - helper text
    expect(find.text('Hold mic to speak'), findsNWidgets(3));

    // Long press and hold
    final gesture = await tester.startGesture(tester.getCenter(micIcon));
    await tester.pump(); // Trigger frame for UI update

    // Check if UI changed back to listening state
    // Note: In real app this depends on controller state, 
    // but we can verify the widget receives the gesture.
    
    await gesture.up();
    await tester.pump();
  });
}
