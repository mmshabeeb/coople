// This is a basic Flutter widget test.
//
// To perform an interaction with a widget in your test, use the WidgetTester
// utility in the flutter_test package. For example, you can send tap and scroll
// gestures. You can also use WidgetTester to find child widgets in the widget
// tree, read text, and verify that the values of widget properties are correct.

import 'package:flutter_test/flutter_test.dart';

import 'package:coople_mobile/main.dart';

void main() {
  testWidgets('CoopleApp renders HomeScreen with Bottom Navigation Bar', (WidgetTester tester) async {
    // Build our app and trigger a frame.
    await tester.pumpWidget(const CoopleApp());

    // Verify that Coople Home branding and Meet First motto is visible.
    expect(find.text('🔥 Trending Meets'), findsOneWidget);
    expect(find.text('Filling Fast in Calicut'), findsOneWidget);
    expect(find.text('Explore Meets'), findsOneWidget);
    expect(find.text('Create Meet'), findsOneWidget);
    expect(find.text('Coffee @ HugaMug'), findsAtLeastNWidgets(1));

    // Verify Bottom Navigation Bar is present
    expect(find.text('Meets'), findsOneWidget);
  });
}
