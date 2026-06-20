import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:tareyton/main.dart';

void main() {
  testWidgets('Tip calculation test', (WidgetTester tester) async {
    // Build our app and trigger a frame.
    await tester.pumpWidget(const TipCalculatorApp());

    // Verify initial state
    expect(find.text('Net Amount (Pre-tax)'), findsOneWidget);
    expect(find.text('Tax Amount'), findsOneWidget);

    // Enter net amount
    await tester.enterText(find.byType(TextField).at(0), '100');
    // Enter tax amount
    await tester.enterText(find.byType(TextField).at(1), '10');

    // Tap 15% button
    await tester.tap(find.text('15%'));
    await tester.pump();

    // Verify tip calculation (100 * 0.15 = 15.00)
    expect(find.text('\$15.00'), findsOneWidget);
    // Verify total calculation (100 + 10 + 15 = 125.00)
    expect(find.text('\$125.00'), findsOneWidget);
    // Verify checksum (100 + 10 = 110.00)
    expect(find.text('\$110.00'), findsOneWidget);

    // Tap 20% button
    await tester.tap(find.text('20%'));
    await tester.pump();

    // Verify updated tip (100 * 0.20 = 20.00)
    expect(find.text('\$20.00'), findsOneWidget);
    // Verify updated total (100 + 10 + 20 = 130.00)
    expect(find.text('\$130.00'), findsOneWidget);
    // Verify checksum still shows (100 + 10 = 110.00)
    expect(find.text('\$110.00'), findsOneWidget);
  });
}
