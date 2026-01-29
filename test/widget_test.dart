import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smart_scan_invoice/src/app.dart';

void main() {
  testWidgets('Initial state displays a circular progress indicator', (WidgetTester tester) async {
    // Build our app and trigger a frame.
    await tester.pumpWidget(const MyApp());

    // Verify that a circular progress indicator is shown.
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
  });
}
