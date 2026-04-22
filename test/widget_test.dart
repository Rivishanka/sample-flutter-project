// This is a basic Flutter widget test.
//
// To perform an interaction with a widget in your test, use the WidgetTester
// utility in the flutter_test package. For example, you can send tap and scroll
// gestures. You can also use WidgetTester to find child widgets in the widget
// tree, read text, and verify that the values of widget properties are correct.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:sample_flutter_project/main.dart';

void main() {
  testWidgets('App boots (shows Firebase gate)', (WidgetTester tester) async {
    await tester.pumpWidget(const MyApp());

    // In a test environment, Firebase is typically not configured.
    // We just verify the app doesn't crash and shows either loading
    // or the setup message.
    await tester.pump(const Duration(milliseconds: 100));
    expect(
      find.byType(CircularProgressIndicator).evaluate().isNotEmpty ||
          find.textContaining('Firebase setup required').evaluate().isNotEmpty,
      isTrue,
    );
  });
}
