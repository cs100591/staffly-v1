// This is a basic Flutter widget test.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:staffly_v1/app.dart';

void main() {
  testWidgets('Staffly app smoke test', (WidgetTester tester) async {
    // Build our app and trigger a frame.
    await tester.pumpWidget(const StafflyApp());

    // Verify that our app title is displayed.
    expect(find.text('Staffly V1'), findsOneWidget);
    expect(find.text('Coming Soon'), findsOneWidget);
  });
}
