// Smoke test for the PHIA Farmer Survey application.
//
// Boots the root [PhiaApp] widget inside a MaterialApp-less harness and
// verifies the widget tree builds without throwing. It does not exercise
// Firebase or network flows (those run only on real devices).

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:phia_farmer_survey/app.dart';

void main() {
  testWidgets('PhiaApp builds without throwing', (WidgetTester tester) async {
    // Build our app and trigger a frame.
    await tester.pumpWidget(const PhiaApp());

    // The splash screen should render its branding text.
    expect(find.text('PHIA Foundation'), findsWidgets);
  });
}
